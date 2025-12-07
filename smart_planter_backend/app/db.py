from sqlalchemy.ext.asyncio import create_async_engine
from sqlmodel import SQLModel
from sqlmodel.ext.asyncio.session import AsyncSession
from typing import AsyncGenerator

from .config import settings


engine = create_async_engine(settings.db_url, echo=False, future=True)


async def init_db() -> None:
    async with engine.begin() as conn:
        await conn.run_sync(SQLModel.metadata.create_all)


async def get_session() -> AsyncGenerator[AsyncSession, None]:
    # Keep objects usable after commit to avoid async refresh on attribute access.
    async with AsyncSession(engine, expire_on_commit=False) as session:
        yield session
