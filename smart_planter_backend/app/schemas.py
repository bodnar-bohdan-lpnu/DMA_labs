from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, EmailStr, Field


class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=6)
    name: str = Field(min_length=2, max_length=50)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    token: str
    user_name: str
    email: EmailStr


class PlantStateResponse(BaseModel):
    humidity: float
    temperature: float
    updated_at: datetime

class HistoryItem(BaseModel):
    id: int
    event: str
    details: str
    created_at: datetime


class HistoryResponse(BaseModel):
    items: List[HistoryItem]
