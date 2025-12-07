import asyncio
import contextlib
from contextlib import asynccontextmanager
from datetime import datetime
from typing import Optional

from fastapi import Depends, FastAPI, HTTPException, status
from sqlmodel import select
from sqlmodel.ext.asyncio.session import AsyncSession

from .auth import create_token, get_current_user, hash_password, verify_password
from .config import settings
from .db import engine, get_session, init_db
from .models import HistoryEntry, PlantState, User
from .mqtt_client import MqttPublisher
from .schemas import (
    HistoryItem,
    HistoryResponse,
    LoginRequest,
    PlantStateResponse,
    RegisterRequest,
    TokenResponse,
)

publisher = MqttPublisher()
decay_task: Optional[asyncio.Task] = None


async def ensure_state(session: AsyncSession) -> PlantState:
    state = await session.get(PlantState, 1)
    if not state:
        state = PlantState()
        session.add(state)
        await session.commit()
        await session.refresh(state)
    return state


async def decay_loop() -> None:
    async with AsyncSession(engine) as session:
        while True:
            await asyncio.sleep(settings.decay_interval_seconds)
            state = await ensure_state(session)
            # Reload from DB to avoid using stale state when other sessions update it.
            await session.refresh(state)
            previous_humidity = state.humidity
            previous_temp = state.temperature
            state.humidity = max(
                settings.min_humidity, previous_humidity - settings.decay_humidity_step
            )
            state.temperature = round(
                max(5.0, previous_temp - settings.decay_temperature_step), 2
            )
            state.updated_at = datetime.utcnow()
            session.add(
                HistoryEntry(
                    event="decay",
                    details=(
                        f"Поступове висихання: волога {previous_humidity:.1f}% → "
                        f"{state.humidity:.1f}%, t° {previous_temp:.1f}°C → "
                        f"{state.temperature:.1f}°C"
                    ),
                )
            )

            auto_actions = []
            if state.humidity < settings.maintain_min_humidity:
                before = state.humidity
                state.humidity = settings.maintain_min_humidity
                auto_actions.append(
                    f"Автополив: {before:.1f}% → {state.humidity:.1f}%"
                )
            if state.temperature < settings.maintain_min_temperature:
                before_t = state.temperature
                state.temperature = settings.maintain_min_temperature
                auto_actions.append(
                    f"Автопідігрів: {before_t:.1f}°C → {state.temperature:.1f}°C"
                )
            if auto_actions:
                session.add(
                    HistoryEntry(
                        event="auto_maintain",
                        details="; ".join(auto_actions),
                    )
                )

            await session.commit()
            await session.refresh(state)
            publisher.publish_state(state)


@asynccontextmanager
async def lifespan(app: FastAPI):
    global decay_task
    await init_db()
    async with AsyncSession(engine) as session:
        await ensure_state(session)
    publisher.connect()
    decay_task = asyncio.create_task(decay_loop())
    try:
        yield
    finally:
        if decay_task:
            decay_task.cancel()
            with contextlib.suppress(asyncio.CancelledError):
                await decay_task


app = FastAPI(title="Smart Planter API", lifespan=lifespan)


@app.post("/auth/register", response_model=TokenResponse, status_code=201)
async def register(
    payload: RegisterRequest, session: AsyncSession = Depends(get_session)
) -> TokenResponse:
    existing = await session.exec(select(User).where(User.email == payload.email))
    if existing.first():
        raise HTTPException(status_code=400, detail="User already exists")
    user = User(
        email=payload.email, name=payload.name, password_hash=hash_password(payload.password)
    )
    session.add(user)
    await session.commit()
    await session.refresh(user)
    token = await create_token(user.id, session)
    return TokenResponse(token=token, user_name=user.name, email=user.email)


@app.post("/auth/login", response_model=TokenResponse)
async def login(
    payload: LoginRequest, session: AsyncSession = Depends(get_session)
) -> TokenResponse:
    result = await session.exec(select(User).where(User.email == payload.email))
    user = result.first()
    if not user or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials"
        )
    token = await create_token(user.id, session)
    return TokenResponse(token=token, user_name=user.name, email=user.email)


@app.get("/profile")
async def profile(user: User = Depends(get_current_user)) -> dict:
    return {"email": user.email, "name": user.name, "created_at": user.created_at}


@app.get("/state", response_model=PlantStateResponse)
async def get_state(session: AsyncSession = Depends(get_session)) -> PlantStateResponse:
    state = await ensure_state(session)
    return PlantStateResponse(
        humidity=state.humidity,
        temperature=state.temperature,
        updated_at=state.updated_at,
    )


@app.post("/water", response_model=PlantStateResponse)
async def water(
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
) -> PlantStateResponse:
    state = await ensure_state(session)
    increment = settings.manual_water_step
    before = state.humidity
    state.humidity = min(settings.max_humidity, before + increment)
    state.updated_at = datetime.utcnow()
    session.add(
        HistoryEntry(
            event="manual_water",
            details=(
                f"{user.email} підлив(+{increment:.1f}%) — "
                f"{before:.1f}% → {state.humidity:.1f}%"
            ),
        )
    )
    await session.commit()
    await session.refresh(state)
    publisher.publish_state(state)
    return PlantStateResponse(
        humidity=state.humidity,
        temperature=state.temperature,
        updated_at=state.updated_at,
    )


@app.post("/heat", response_model=PlantStateResponse)
async def heat(
    user: User = Depends(get_current_user),
    session: AsyncSession = Depends(get_session),
) -> PlantStateResponse:
    state = await ensure_state(session)
    increment = settings.manual_heat_step
    before = state.temperature
    state.temperature = min(
        settings.max_temperature, round(before + increment, 2)
    )
    state.updated_at = datetime.utcnow()
    session.add(
        HistoryEntry(
            event="manual_heat",
            details=(
                f"{user.email} підігрів(+{increment:.1f}°C) — "
                f"{before:.1f}°C → {state.temperature:.1f}°C"
            ),
        )
    )
    await session.commit()
    await session.refresh(state)
    publisher.publish_state(state)
    return PlantStateResponse(
        humidity=state.humidity,
        temperature=state.temperature,
        updated_at=state.updated_at,
    )


@app.get("/history", response_model=HistoryResponse)
async def history(
    limit: int = 20,
    session: AsyncSession = Depends(get_session),
) -> HistoryResponse:
    query = (
        select(HistoryEntry)
        .order_by(HistoryEntry.created_at.desc())
        .limit(max(1, min(limit, 100)))
    )
    result = await session.exec(query)
    items = result.all()
    return HistoryResponse(
        items=[
            HistoryItem(
                id=item.id,
                event=item.event,
                details=item.details,
                created_at=item.created_at,
            )
            for item in items
        ]
    )
