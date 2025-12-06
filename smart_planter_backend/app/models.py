from datetime import datetime
from typing import Optional

from sqlmodel import Field, SQLModel


class User(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    email: str = Field(index=True, unique=True, nullable=False)
    name: str
    password_hash: str
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Token(SQLModel, table=True):
    token: str = Field(primary_key=True, index=True)
    user_id: int = Field(foreign_key="user.id")
    created_at: datetime = Field(default_factory=datetime.utcnow)


class PlantState(SQLModel, table=True):
    id: int = Field(default=1, primary_key=True)
    humidity: float = Field(default=70.0)
    temperature: float = Field(default=22.0)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class HistoryEntry(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    event: str
    details: str
    created_at: datetime = Field(default_factory=datetime.utcnow)
