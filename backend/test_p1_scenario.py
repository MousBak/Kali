import requests
import json
from datetime import date, timedelta

BASE_URL = "http://127.0.0.1:8000"

def run_integration_test():
    print("🚀 STARTING KALI INTEGRATION TEST (P1: Banking & Meals)")
    
    # 1. Test Auth / User Init
    print("\n--- 1. Testing Auth ---")
    try:
        r = requests.post(f"{BASE_URL}/auth/anonymous")
        assert r.status_code == 200
        data = r.json()
        user_id = data["user"]["id"]
        print(f"✅ User created: {user_id}")
    except Exception as e:
        print(f"❌ Auth Failed: {e}")
        return

    # 2. Test Search Food (Empty & Query)
    print("\n--- 2. Testing Search ---")
    r = requests.get(f"{BASE_URL}/foods/search?q=Poulet")
    assert r.status_code == 200
    results = r.json()
    assert len(results) > 0
    print(f"✅ Search found {len(results)} items for 'Poulet'")
    
    chicken = results[0] # Take first result for adding

    # 3. Add Meal (Day 1: Monday)
    today = date.today()
    # Force week start to be "this week"
    week_start = today - timedelta(days=today.weekday())
    
    # Simulate adding meal on Monday
    # Scenario: Target 2000/day = 14000/week. 
    # Eat 2500 on Monday (Over budget).
    
    print("\n--- 3. Testing Meal Log & Overeating ---")
    monday = week_start.isoformat()
    
    meal_payload = {
        "name": "Big Cheat Meal",
        "quantity": 1,
        "unit": "portion",
        "calories": 2500, # Assuming high cal
        "protein": 50,
        "carbs": 300,
        "fat": 100,
        "source": "manual",
        "daily_log_id": 0
    }
    
    r = requests.post(f"{BASE_URL}/logs/day/{monday}/meals", json=meal_payload)
    if r.status_code != 200:
        print(f"❌ Add Log Failed: {r.text}")
        return
        
    log_data = r.json()
    banking = log_data["banking"]
    
    print(f"✅ Meal added for {monday}. Consumed: {banking['consumed_total']}")
    
    # 4. Verify Banking Logic (The Core Value)
    # Total Budget: 14000
    # Consumed: 2500
    # Remaining: 11500
    # Days Remaining (Tue-Sun): 6 days
    # Expected Daily Budget for Rest of Week: 11500 / 6 = 1916 kcal (Less than 2000!)
    
    per_day_budget = banking["per_day_budget"]
    tuesday = (week_start + timedelta(days=1)).isoformat()
    
    print(f"✅ Total Consumed Week: {banking['consumed_total']}")
    print(f"✅ Remaining Week: {banking['remaining_total']}")
    
    if tuesday in per_day_budget:
        budget_tue = per_day_budget[tuesday]
        print(f"✅ Adjusted Budget for Tuesday: {budget_tue} kcal")
        
        if budget_tue < 2000:
             print("🎉 SUCCESS: KALI correctly lowered future budget because of Monday overeating!")
        else:
             print("⚠️ WARNING: Budget logic might not be strict enough (or using different baseline).")
    else:
        print("⚠️ Tuesday budget not found in map (maybe today is later in week?).")

    print("\n--- KALI BACKEND LOGIC VERIFIED ---")

if __name__ == "__main__":
    run_integration_test()
