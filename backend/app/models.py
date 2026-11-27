from datetime import date, datetime
from typing import Optional, List, Dict
import uuid
from sqlmodel import Field, SQLModel, Relationship, Column, JSON

# User & Auth
class User(SQLModel, table=True):
    id: Optional[uuid.UUID] = Field(default_factory=uuid.uuid4, primary_key=True)
    email: Optional[str] = Field(unique=True, index=True)
    password_hash: Optional[str] = None
    created_at: datetime = Field(default=datetime.utcnow())
    locale: str = "fr"
    premium_status: str = "free"
    premium_expiry: Optional[datetime] = None

    logs: List["DailyLog"] = Relationship(back_populates="user")
    banking_weeks: List["BankingWeek"] = Relationship(back_populates="user")
    profile: Optional["UserProfile"] = Relationship(back_populates="user")
    favorites: List["UserFavorite"] = Relationship(back_populates="user")
    recents: List["UserRecent"] = Relationship(back_populates="user")

class UserProfile(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="user.id")
    
    name: str = "Utilisateur KALI" # New field
    weight_kg: float
    height_cm: float
    activity_level: str
    goal: str
    mode: str
    
    weekly_calorie_target: int
    protein_target: int
    carb_target: int
    fat_target: int

    user: Optional[User] = Relationship(back_populates="profile")

# Meal & Logs
class DailyLog(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="user.id")
    date: date
    
    total_calories: float = 0.0
    total_protein: float = 0.0
    total_carbs: float = 0.0
    total_fat: float = 0.0

    user: Optional[User] = Relationship(back_populates="logs")
    meals: List["MealEntry"] = Relationship(back_populates="daily_log")

class MealEntry(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    daily_log_id: int = Field(foreign_key="dailylog.id")
    
    name: str
    meal_type: str = "snack"
    quantity: float
    unit: str = "g"
    calories: float
    protein: float
    carbs: float
    fat: float
    source: str = "manual"
    created_at: datetime = Field(default_factory=datetime.utcnow)

    daily_log: Optional[DailyLog] = Relationship(back_populates="meals")

# Banking Logic
class BankingWeek(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="user.id")
    week_start_date: date
    
    weekly_target: float
    activity_bonus_total: float = 0.0
    consumed_total: float = 0.0
    remaining_total: float = 0.0
    
    # Store daily budgets as JSON: {"2023-10-23": 1800, "2023-10-24": 1750...}
    per_day_budget: Dict = Field(default={}, sa_column=Column(JSON)) 
    
    updated_at: datetime = Field(default=datetime.utcnow())

    user: Optional[User] = Relationship(back_populates="banking_weeks")

# Favorites & Recents
class UserFavorite(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="user.id")
    
    food_id: str # OFF code or internal ID
    name: str # Label cached
    payload: Dict = Field(default={}, sa_column=Column(JSON)) # Full food object cached
    created_at: datetime = Field(default_factory=datetime.utcnow)

    user: Optional[User] = Relationship(back_populates="favorites")

class UserRecent(SQLModel, table=True):
    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: uuid.UUID = Field(foreign_key="user.id")
    
    food_id: str
    name: str
    payload: Dict = Field(default={}, sa_column=Column(JSON))
    last_used: datetime = Field(default_factory=datetime.utcnow)
    count: int = 1

    user: Optional[User] = Relationship(back_populates="recents")
