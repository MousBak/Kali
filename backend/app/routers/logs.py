from fastapi import APIRouter, Depends, Query, HTTPException
from sqlmodel import Session, select
from typing import List, Dict
from datetime import date, timedelta, datetime
import time
from ..database import get_session
from ..models import User, DailyLog, MealEntry, BankingWeek, UserRecent
from .auth import get_current_user 
from ..services.banking import calculate_banking

router = APIRouter(tags=["logs", "banking"])

@router.get("/logs/day/{date_str}")
def get_daily_log(
    date_str: str, 
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session)
):
    # Parse date
    try:
        current_date = date.fromisoformat(date_str)
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid date")
        
    user = current_user
        
    log = session.exec(select(DailyLog).where(DailyLog.user_id == user.id, DailyLog.date == current_date)).first()
    
    if not log:
        # Return empty structure
        return {"total_calories": 0, "meals": []}
        
    return {
        "id": log.id,
        "date": log.date,
        "total_calories": log.total_calories,
        "total_protein": log.total_protein,
        "total_carbs": log.total_carbs,
        "total_fat": log.total_fat,
        "meals": log.meals
    }

@router.post("/logs/day/{date_str}/meals")
def add_meal(
    date_str: str, 
    meal: MealEntry, # Body with name, calories, etc.
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session)
):
    try:
        current_date = date.fromisoformat(date_str)
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid date")

    # Get user
    user = current_user
    
    # 1. Get or Create DailyLog
    log = session.exec(select(DailyLog).where(DailyLog.user_id == user.id, DailyLog.date == current_date)).first()
    if not log:
        log = DailyLog(user_id=user.id, date=current_date, total_calories=0)
        session.add(log)
        session.commit()
        session.refresh(log)
        
    # 2. Add Meal
    meal.daily_log_id = log.id
    session.add(meal)
    
    # 3. Update Log Totals
    log.total_calories += meal.calories
    log.total_protein += meal.protein
    log.total_carbs += meal.carbs
    log.total_fat += meal.fat
    session.add(log)
    
    # 4. Trigger Banking Recalc
    # We need the BankingWeek covering this date
    # Week starts Monday. Find Monday for current_date
    week_start = current_date - timedelta(days=current_date.weekday())
    
    banking = session.exec(
        select(BankingWeek).where(BankingWeek.user_id == user.id, BankingWeek.week_start_date == week_start)
    ).first()
    
    if not banking:
        # Create new week
        banking = BankingWeek(
            user_id=user.id, 
            week_start_date=week_start,
            weekly_target=14000, # Default MVP target
            activity_bonus_total=0
        )
        session.add(banking)
        session.commit() # Get ID
        
    # Recalculate
    # We need ALL logs for this week
    logs_for_week = session.exec(
        select(DailyLog).where(
            DailyLog.user_id == user.id, 
            DailyLog.date >= week_start,
            DailyLog.date < week_start + timedelta(days=7)
        )
    ).all()
    
    banking = calculate_banking(banking, logs_for_week)
    session.add(banking)
    
    session.commit()
    session.refresh(log)
    session.refresh(banking)
    
    # 5. Update Recents — always track (regardless of source)
    recent = session.exec(select(UserRecent).where(
        UserRecent.user_id == user.id,
        UserRecent.name == meal.name
    )).first()
    
    if recent:
        recent.last_used = datetime.utcnow()
        recent.count += 1
        session.add(recent)
    else:
        new_recent = UserRecent(
            user_id=user.id,
            food_id=f"rec_{meal.name.lower().replace(' ', '_')}_{int(time.time())}",
            name=meal.name,
            payload={
                "name": meal.name,
                "calories": meal.calories,
                "calories_per_100g": round(meal.calories / meal.quantity * 100, 1) if meal.quantity else meal.calories,
                "protein": meal.protein,
                "protein_per_100g": round(meal.protein / meal.quantity * 100, 1) if meal.quantity else meal.protein,
                "carbs": meal.carbs,
                "carbs_per_100g": round(meal.carbs / meal.quantity * 100, 1) if meal.quantity else meal.carbs,
                "fat": meal.fat,
                "fat_per_100g": round(meal.fat / meal.quantity * 100, 1) if meal.quantity else meal.fat,
                "portion_g": meal.quantity,
                "portion_display": f"{int(meal.quantity)}g",
            }
        )
        session.add(new_recent)
        
    session.commit()
    
    session.refresh(log)
    session.refresh(banking)
    
    return {"log": log, "banking": banking}

@router.delete("/logs/meals/{meal_id}")
def delete_meal(
    meal_id: int,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session)
):
    meal = session.get(MealEntry, meal_id)
    if not meal:
        raise HTTPException(status_code=404, detail="Meal not found")
    
    # Verify ownership via DailyLog
    log = session.get(DailyLog, meal.daily_log_id)
    if not log or log.user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Not allowed")
    
    # Update log totals
    log.total_calories = max(0, log.total_calories - meal.calories)
    log.total_protein  = max(0, log.total_protein  - meal.protein)
    log.total_carbs    = max(0, log.total_carbs    - meal.carbs)
    log.total_fat      = max(0, log.total_fat      - meal.fat)
    session.add(log)
    
    session.delete(meal)
    session.commit()
    return {"status": "deleted", "meal_id": meal_id}


@router.get("/banking/week/{date_str}")
def get_banking(
    date_str: str,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session)
):
    try:
        current_date = date.fromisoformat(date_str)
    except:
        current_date = date.today()
        
    user = current_user
        
    week_start = current_date - timedelta(days=current_date.weekday())
    
    banking = session.exec(
        select(BankingWeek).where(BankingWeek.user_id == user.id, BankingWeek.week_start_date == week_start)
    ).first()
    
    if not banking:
        # Create empty
        banking = BankingWeek(
            user_id=user.id, 
            week_start_date=week_start, 
            weekly_target=14000
        )
        calculate_banking(banking, []) # Init defaults
        session.add(banking)
        session.commit()
        session.refresh(banking)
        
    return banking
