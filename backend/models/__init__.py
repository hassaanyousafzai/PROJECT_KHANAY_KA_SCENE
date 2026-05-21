"""
PROJECT KHANAY KA SCENE - Pydantic Models / Schemas
"""
from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime


# ============================================
# Chef Registration
# ============================================
class ChefRegisterRequest(BaseModel):
    phone: str
    message: str


class MenuItem(BaseModel):
    name: str
    price: int
    category: Optional[str] = "Pakistani"


class ChefProfile(BaseModel):
    name: str
    phone: str
    location: str
    service_area: Optional[str] = None
    food_categories: list[str] = ["Pakistani", "Homemade"]
    menu_items: list[MenuItem] = []
    recurring_type: list[str] = []
    monthly_plan_price: Optional[int] = None
    delivery_available: bool = True
    daily_capacity: int = 10
    available: bool = True


# ============================================
# Customer Request
# ============================================
class CustomerRequestInput(BaseModel):
    customer_name: str
    customer_phone: Optional[str] = None
    message: str


class CustomerRequestParsed(BaseModel):
    request_type: str  # one_day or monthly
    meal: Optional[str] = None
    location: str
    date: Optional[str] = None
    time: Optional[str] = None
    budget: Optional[int] = None
    preferences: list[str] = []


# ============================================
# Selection
# ============================================
class SelectionInput(BaseModel):
    request_id: str
    message: str


# ============================================
# Booking
# ============================================
class SendWhatsAppRequest(BaseModel):
    request_id: str
    chef_ids: list[str]


class FollowUpRequest(BaseModel):
    booking_id: str


# ============================================
# Rating
# ============================================
class RatingInput(BaseModel):
    booking_id: str
    rating_score: int = Field(ge=1, le=5)
    review_text: Optional[str] = None


# ============================================
# Chef Match (for API responses)
# ============================================
class ChefMatchResponse(BaseModel):
    chef_id: str
    chef_name: str
    meal_item: Optional[str] = None
    price: Optional[int] = None
    monthly_plan_price: Optional[int] = None
    location: str
    rating: Optional[float] = None
    rating_label: str = "New"
    match_score: float
    match_reason: str
    recurring_type: list[str] = []
    delivery_available: bool = True


# ============================================
# Agent Log
# ============================================
class AgentLogEntry(BaseModel):
    agent_name: str
    input: Optional[dict] = None
    output: Optional[dict] = None
    action: Optional[str] = None
    created_at: Optional[str] = None
