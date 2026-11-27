from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select
from pydantic import BaseModel
from typing import Optional

from ..database import get_session
from ..models import User, UserProfile
from .auth import get_current_user

router = APIRouter(tags=["user"])

class UserProfileUpdate(BaseModel):
    name: Optional[str] = None
    weight_kg: Optional[float] = None
    height_cm: Optional[float] = None
    activity_level: Optional[str] = None
    goal: Optional[str] = None # 'perte_poids' or 'prise_masse'
    mode: Optional[str] = None # 'light' or 'dark'

class UserProfileResponse(BaseModel):
    name: str = "Utilisateur KALI"
    weight_kg: float
    height_cm: float
    activity_level: str
    goal: str
    mode: str
    daily_calories: int

@router.get("/user/profile", response_model=UserProfileResponse)
def get_profile(
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session)
):
    profile = session.exec(select(UserProfile).where(UserProfile.user_id == current_user.id)).first()
    if not profile:
        # Create default profile if missing
        profile = UserProfile(
            user_id=current_user.id,
            name="Utilisateur KALI",
            weight_kg=70.0,
            height_cm=175.0,
            activity_level="moderate",
            goal="perte_poids",
            mode="light",
            weekly_calorie_target=14000,
            protein_target=120,
            carb_target=150,
            fat_target=60
        )
        session.add(profile)
        session.commit()
        session.refresh(profile)
    
    return UserProfileResponse(
        name=profile.name,
        weight_kg=profile.weight_kg,
        height_cm=profile.height_cm,
        activity_level=profile.activity_level,
        goal=profile.goal,
        mode=profile.mode,
        daily_calories=int(profile.weekly_calorie_target / 7)
    )

@router.put("/user/profile")
def update_profile(
    updates: UserProfileUpdate,
    session: Session = Depends(get_session),
    current_user: User = Depends(get_current_user)  # Order matters for Depends? No, but keep convention
):
    profile = session.exec(select(UserProfile).where(UserProfile.user_id == current_user.id)).first()
    
    if not profile:
        # Create default
        profile = UserProfile(
            user_id=current_user.id,
            name="Utilisateur KALI",
            weight_kg=70.0, height_cm=175.0, activity_level="moderate", 
            goal="perte_poids", mode="light",
            weekly_calorie_target=14000, 
            protein_target=120, carb_target=150, fat_target=60
        )
        session.add(profile)
        session.commit()
    
    # Update fields
    if updates.name is not None:
        profile.name = updates.name
    if updates.weight_kg is not None: 
        profile.weight_kg = updates.weight_kg
    if updates.height_cm is not None: 
        profile.height_cm = updates.height_cm
    if updates.activity_level is not None:
        profile.activity_level = updates.activity_level
    if updates.goal is not None:
        profile.goal = updates.goal
    if updates.mode is not None:
        profile.mode = updates.mode
    
    # Recalculate targets (Simple logic for MVP)
    # BMR (Mifflin-St Jeor) - simplified
    # Assuming male 25yo for MVP logic - age logic can be added later
    bmr = 10 * profile.weight_kg + 6.25 * profile.height_cm - (5 * 25) + 5 
    
    multiplier = 1.2 # Sedentary
    if profile.activity_level == "moderate": multiplier = 1.55
    if profile.activity_level == "active": multiplier = 1.725
    
    tdee = bmr * multiplier
    
    if profile.goal == "perte_poids":
        target = tdee - 500
    else: # prise_masse
        target = tdee + 300
        
    profile.weekly_calorie_target = int(target * 7)
    
    # Macros split 30/35/35 MVP
    profile.protein_target = int((target * 0.30) / 4)
    profile.carb_target = int((target * 0.35) / 4)
    profile.fat_target = int((target * 0.35) / 9)
    
    session.add(profile)
    session.commit()
    session.refresh(profile)
    
    return {"status": "updated", "daily_target": int(target)}
