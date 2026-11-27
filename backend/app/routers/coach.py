from fastapi import APIRouter, Depends, HTTPException, File, UploadFile
from sqlmodel import Session, select
from typing import Optional, List, Dict
from pydantic import BaseModel
from datetime import date
import random, time

from ..database import get_session
from ..models import User, UserProfile, DailyLog
from ..services.coach import coach_service
from .auth import get_current_user

router = APIRouter(tags=["coach"])


# ─── Chat ─────────────────────────────────────────────────────────────────────
class ChatMessage(BaseModel):
    role: str  # "user" | "assistant"
    content: str

class ChatRequest(BaseModel):
    message: str
    history: List[ChatMessage] = []

@router.post("/coach/chat")
async def chat(
    request: ChatRequest,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    """Contextual AI chat — injects user profile + today's log into system prompt."""
    # 1. Fetch user profile for context
    profile = session.exec(
        select(UserProfile).where(UserProfile.user_id == current_user.id)
    ).first()

    # 2. Fetch today's log totals
    today = date.today()
    log = session.exec(
        select(DailyLog).where(DailyLog.user_id == current_user.id, DailyLog.date == today)
    ).first()

    # 3. Build context string
    profile_ctx = ""
    if profile:
        goal_label = {
            "perte_poids": "perte de poids",
            "prise_masse": "prise de masse musculaire",
            "maintien": "maintien du poids",
        }.get(profile.goal, profile.goal)

        profile_ctx = (
            f"Profil utilisateur: {profile.name or 'Athlète'}, "
            f"objectif={goal_label}, mode={'Léger (satiety)' if profile.mode == 'light' else 'Performance (muscle)'}, "
            f"poids={profile.weight_kg}kg, taille={profile.height_cm}cm, "
            f"cible: {profile.weekly_calorie_target // 7} kcal/j, "
            f"prot={profile.protein_target}g, glucides={profile.carb_target}g, lip={profile.fat_target}g."
        )

    log_ctx = ""
    if log:
        remaining = max(0, (profile.weekly_calorie_target // 7 if profile else 2000) - int(log.total_calories))
        log_ctx = (
            f"Aujourd'hui: {int(log.total_calories)} kcal consommées, "
            f"prot={int(log.total_protein)}g, glucides={int(log.total_carbs)}g, lip={int(log.total_fat)}g. "
            f"Il reste environ {remaining} kcal pour la journée."
        )

    # 4. Call service
    reply = await coach_service.chat(
        message=request.message,
        history=[m.model_dump() for m in request.history],
        profile_context=profile_ctx,
        log_context=log_ctx,
    )

    return {"reply": reply}


# ─── Quick Suggest (legacy) ────────────────────────────────────────────────────
class SuggestionRequest(BaseModel):
    remaining_calories: int
    preference: str = "balanced"
    allergies: Optional[str] = None

@router.post("/coach/suggest")
async def suggest_meal(
    request: SuggestionRequest,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
):
    profile = session.exec(select(UserProfile).where(UserProfile.user_id == current_user.id)).first()
    suggestion = await coach_service.suggest_meal(
        remaining_calories=request.remaining_calories,
        diet_type=profile.mode if profile else "omnivore",
    )
    return suggestion


# ─── Vision endpoints ──────────────────────────────────────────────────────────
@router.post("/coach/vision")
async def scan_fridge(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
):
    time.sleep(1)
    mock_detections = [
        ["tomates", "concombre", "feta"],
        ["poulet", "citron", "riz"],
        ["oeufs", "lait", "pommes de terre"],
        ["avocat", "saumon", "pain complet"],
    ]
    return {"detected_ingredients": random.choice(mock_detections)}


@router.post("/coach/market-lens-mock")
async def analyze_market_product(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
):
    time.sleep(1)
    products = [
        {"name": "Yaourt Grec 0%", "score": 95, "kalicore": "A",
         "pros": ["Riche en protéines", "Faible en gras"], "cons": [],
         "calories_100g": 59, "protein_100g": 10},
        {"name": "Granola Chocolat", "score": 45, "kalicore": "D",
         "pros": ["Fibres"], "cons": ["Trop de sucre", "Calories élevées"],
         "calories_100g": 450, "protein_100g": 8},
        {"name": "Barre Protéinée", "score": 85, "kalicore": "B",
         "pros": ["Pratique", "Protéiné"], "cons": ["Édulcorants"],
         "calories_100g": 350, "protein_100g": 20},
    ]
    return random.choice(products)
