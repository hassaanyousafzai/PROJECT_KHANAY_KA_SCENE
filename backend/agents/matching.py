"""
Agent 4: Home Food Matching & Ranking Agent
Searches Supabase for matching chefs and ranks them.
"""
from services.supabase_service import (
    get_all_available_chefs,
    get_menu_items_for_chef,
    search_chefs_by_menu_item,
)
from services.llm_service import call_llm_json


async def match_and_rank_chefs(customer_request: dict) -> list[dict]:
    """
    Match and rank home chefs based on customer request.
    Uses different ranking formulas for one_day vs monthly.
    
    Returns top 5 matches with scores and reasons.
    """
    request_type = customer_request.get("request_type", "one_day")
    
    # Get all available chefs
    all_chefs = get_all_available_chefs()
    
    if not all_chefs:
        return []
    
    # Enrich chefs with their menu items
    for chef in all_chefs:
        chef["menu"] = get_menu_items_for_chef(chef["id"])
    
    if request_type == "one_day":
        return await _rank_one_day(customer_request, all_chefs)
    else:
        return await _rank_monthly(customer_request, all_chefs)


async def _rank_one_day(request: dict, chefs: list) -> list[dict]:
    """
    Rank chefs for one-time meal request.
    
    Ranking formula:
    - Menu item match: 35%
    - Recurring type match: 20%
    - Location match: 15%
    - Availability/capacity: 15%
    - Rating: 10%
    - Price fit: 5%
    """
    meal = request.get("meal", "").lower()
    location = request.get("location", "").lower()
    budget = request.get("budget")
    
    scored_chefs = []
    
    for chef in chefs:
        score = 0.0
        reasons = []
        matched_item = None
        matched_price = None
        
        # 1. Menu item match (35%)
        menu_items = chef.get("menu", [])
        for item in menu_items:
            item_name = item.get("item_name", "").lower()
            if meal and (meal in item_name or item_name in meal):
                score += 35
                matched_item = item.get("item_name")
                matched_price = item.get("price")
                reasons.append(f"Serves {matched_item}")
                break
            elif meal:
                # Partial match
                meal_words = meal.split()
                for word in meal_words:
                    if len(word) > 2 and word in item_name:
                        score += 20
                        matched_item = item.get("item_name")
                        matched_price = item.get("price")
                        reasons.append(f"Has similar item: {matched_item}")
                        break
        
        if not matched_item and menu_items:
            # No direct match but has menu items
            score += 5
            matched_item = menu_items[0].get("item_name")
            matched_price = menu_items[0].get("price")
        
        # 2. Recurring type match (20%)
        recurring = chef.get("recurring_type", [])
        if "one_day" in recurring:
            score += 20
            reasons.append("Offers one-time meals")
        
        # 3. Location match (15%)
        chef_location = chef.get("location", "").lower()
        chef_service_area = (chef.get("service_area") or "").lower()
        if location:
            loc_words = location.split()
            for word in loc_words:
                if len(word) > 2 and (word in chef_location or word in chef_service_area):
                    score += 15
                    reasons.append(f"Located in {chef.get('location')}")
                    break
        
        # 4. Availability/capacity (15%)
        if chef.get("available", True):
            capacity = chef.get("daily_capacity", 10)
            if capacity > 0:
                score += 15
                reasons.append(f"Available ({capacity} capacity)")
        
        # 5. Rating (10%)
        rating = chef.get("average_rating", 0)
        if rating and rating > 0:
            score += (rating / 5.0) * 10
            reasons.append(f"Rated {rating}/5")
        
        # 6. Price fit (5%)
        if matched_price and budget:
            if matched_price <= budget:
                score += 5
                reasons.append(f"Within budget (Rs. {matched_price})")
        elif matched_price:
            score += 3  # Has pricing
        
        if score > 0:
            rating_label = f"{rating}" if rating and rating > 0 else "New"
            scored_chefs.append({
                "chef_id": chef["id"],
                "chef_name": chef["name"],
                "meal_item": matched_item,
                "price": matched_price,
                "monthly_plan_price": chef.get("monthly_plan_price"),
                "location": chef.get("location", ""),
                "rating": rating if rating > 0 else None,
                "rating_label": rating_label,
                "match_score": round(score, 1),
                "match_reason": " | ".join(reasons),
                "recurring_type": recurring,
                "delivery_available": chef.get("delivery_available", True),
                "phone": chef.get("phone", ""),
            })
    
    # Sort by score descending, return top 5
    scored_chefs.sort(key=lambda x: x["match_score"], reverse=True)
    return scored_chefs[:5]


async def _rank_monthly(request: dict, chefs: list) -> list[dict]:
    """
    Rank chefs for monthly plan request.
    
    Ranking formula:
    - Recurring type match: 25%
    - Budget fit: 25%
    - Location match: 20%
    - Preference match: 15%
    - Rating: 10%
    - Availability/capacity: 5%
    """
    location = request.get("location", "").lower()
    monthly_budget = request.get("monthly_budget") or request.get("budget")
    preferences = [p.lower() for p in request.get("preferences", [])]
    
    scored_chefs = []
    
    for chef in chefs:
        score = 0.0
        reasons = []
        
        # 1. Recurring type match (25%)
        recurring = chef.get("recurring_type", [])
        if "monthly" in recurring:
            score += 25
            reasons.append("Offers monthly plans")
        else:
            continue  # Skip chefs without monthly plans
        
        # 2. Budget fit (25%)
        plan_price = chef.get("monthly_plan_price")
        if plan_price and monthly_budget:
            if plan_price <= monthly_budget:
                score += 25
                reasons.append(f"Within budget (Rs. {plan_price}/month)")
            elif plan_price <= monthly_budget * 1.1:  # 10% tolerance
                score += 15
                reasons.append(f"Close to budget (Rs. {plan_price}/month)")
        elif plan_price:
            score += 10
            reasons.append(f"Monthly plan: Rs. {plan_price}")
        
        # 3. Location match (20%)
        chef_location = chef.get("location", "").lower()
        chef_service_area = (chef.get("service_area") or "").lower()
        if location:
            loc_words = location.split()
            for word in loc_words:
                if len(word) > 2 and (word in chef_location or word in chef_service_area):
                    score += 20
                    reasons.append(f"Located in {chef.get('location')}")
                    break
        
        # 4. Preference match (15%)
        chef_categories = [c.lower() for c in chef.get("food_categories", [])]
        matched_prefs = []
        for pref in preferences:
            if pref in chef_categories or any(pref in cat for cat in chef_categories):
                matched_prefs.append(pref)
        if matched_prefs:
            pref_score = min(15, (len(matched_prefs) / max(len(preferences), 1)) * 15)
            score += pref_score
            reasons.append(f"Matches: {', '.join(matched_prefs)}")
        
        # 5. Rating (10%)
        rating = chef.get("average_rating", 0)
        if rating and rating > 0:
            score += (rating / 5.0) * 10
            reasons.append(f"Rated {rating}/5")
        
        # 6. Availability/capacity (5%)
        if chef.get("available", True):
            score += 5
            reasons.append("Available")
        
        rating_label = f"{rating}" if rating and rating > 0 else "New"
        scored_chefs.append({
            "chef_id": chef["id"],
            "chef_name": chef["name"],
            "meal_item": None,
            "price": None,
            "monthly_plan_price": plan_price,
            "location": chef.get("location", ""),
            "rating": rating if rating > 0 else None,
            "rating_label": rating_label,
            "match_score": round(score, 1),
            "match_reason": " | ".join(reasons),
            "recurring_type": recurring,
            "delivery_available": chef.get("delivery_available", True),
            "phone": chef.get("phone", ""),
        })
    
    # Sort by score descending, return top 5
    scored_chefs.sort(key=lambda x: x["match_score"], reverse=True)
    return scored_chefs[:5]
