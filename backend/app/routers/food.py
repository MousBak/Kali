from fastapi import APIRouter, Query, Depends, HTTPException
from sqlmodel import Session, select
from typing import List, Dict
from ..database import get_session
from ..services.openfoodfacts import OpenFoodFactsSource
from ..models import User
from .auth import get_current_user

router = APIRouter(tags=["food"])
off_service = OpenFoodFactsSource()

@router.get("/foods/search")
def search_food(q: str = Query(..., min_length=2), locale: str = 'fr'):
    return off_service.search(q, locale=locale)

@router.get("/foods/barcode/{code}")
def barcode_scan(code: str):
    res = off_service.get_by_barcode(code)
    if res:
        return res
    raise HTTPException(status_code=404, detail="Product not found")

from ..models import User, UserFavorite, UserRecent
from datetime import datetime

@router.get("/foods/favorites")
def get_favorites(
    current_user: User = Depends(get_current_user), 
    session: Session = Depends(get_session)
):
    user = current_user
    
    favs = session.exec(select(UserFavorite).where(UserFavorite.user_id == user.id)).all()
    # Return payload lists
    return [f.payload for f in favs]

@router.post("/foods/favorites")
def toggle_favorite(
    food: Dict, 
    current_user: User = Depends(get_current_user), 
    session: Session = Depends(get_session)
):
    user = current_user
    
    food_id = food.get("id") or food.get("code")
    if not food_id: raise HTTPException(400, "Invalid food data")
    
    existing = session.exec(select(UserFavorite).where(
        UserFavorite.user_id == user.id, 
        UserFavorite.food_id == food_id
    )).first()
    
    if existing:
        session.delete(existing)
        session.commit()
        return {"status": "removed"}
    else:
        new_fav = UserFavorite(
            user_id=user.id,
            food_id=food_id,
            name=food.get("name", "Unknown"),
            payload=food
        )
        session.add(new_fav)
        session.commit()
        return {"status": "added"}

@router.get("/foods/recents")
def get_recents(
    current_user: User = Depends(get_current_user), 
    session: Session = Depends(get_session)
):
    user = current_user
    
    recents = session.exec(select(UserRecent).where(UserRecent.user_id == user.id).order_by(UserRecent.last_used.desc()).limit(20)).all()
    return [r.payload for r in recents]
