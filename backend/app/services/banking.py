from datetime import date, timedelta
from typing import List, Dict
from ..models import BankingWeek, DailyLog, MealEntry
from datetime import date

def calculate_banking(week: BankingWeek, logs: List[DailyLog]) -> BankingWeek:
    """
    Recalculates the weekly banking based on consumption logs.
    
    Logic:
    1. Calculate total consumed for the week based on logs.
    2. Identify 'past' days (before today) vs 'remaining' days (today onwards).
    3. Update per_day_budget:
       - Past days: budget = what was consumed
       - Remaining days: (WeeklyTarget + ActivityBonus - PastConsumed) / RemainingDays
    """
    today = date.today()
    
    # 1. Total Consumed
    total_consumed = sum(log.total_calories for log in logs)
    week.consumed_total = total_consumed
    
    # 2. Week Dates
    days = [week.week_start_date + timedelta(days=i) for i in range(7)]
    
    consumed_past = 0.0
    remaining_days_count = 0
    
    new_budget = {}
    
    # First pass: Calculate past consumption
    for d in days:
        # Find log for this day
        log = next((l for l in logs if l.date == d), None)
        consumed = log.total_calories if log else 0.0
        
        if d < today:
            consumed_past += consumed
            new_budget[d.isoformat()] = round(consumed) # Past budget = Actual
        else:
            remaining_days_count += 1
            
    # 3. Calculate Remaining Budget to distribute
    total_budget_available = (week.weekly_target + week.activity_bonus_total)
    remaining_to_spend = total_budget_available - consumed_past
    
    # Prevent negative budget if user overate significantly in past
    # In strict mode, it could go to 0 or even negative (debt).
    # For MVP, clamp to 0 but show debt in specific field if needed.
    # User requested 'drop remaining days budget'.
    
    daily_allocation = 0
    if remaining_days_count > 0:
        daily_allocation = max(0, remaining_to_spend / remaining_days_count)
        
    # Second pass: Assign future
    for d in days:
        if d >= today:
             new_budget[d.isoformat()] = round(daily_allocation)

    week.per_day_budget = new_budget
    week.remaining_total = max(0, total_budget_available - total_consumed)
    
    return week
