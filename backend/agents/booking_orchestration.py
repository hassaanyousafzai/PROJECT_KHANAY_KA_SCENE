"""
Agent 6: Booking Orchestration Agent
Creates booking requests in Supabase and generates AI availability messages.
No Twilio/WhatsApp dependency — uses in-app Provider Inbox instead.
"""
from utils.time_utils import normalize_meal_time, schedule_phrase
from services.supabase_service import (
    get_chef_by_id,
    get_menu_items_for_chef,
    get_customer_request,
    create_booking,
    update_chef_match_by_request_and_chef,
)


def build_one_day_message(
    customer_name: str,
    meal: str,
    date: str,
    location: str,
    price: int,
    time: str | None = None,
) -> str:
    """Build availability message for one-time meal request."""
    when = schedule_phrase(date, time)
    return f"""Assalamualaikum.

{customer_name} ko {when} {location} mein {meal} chahiye.

Order type: One-time meal

Price: Rs. {price}

Kya aap yeh order fulfill kar sakti/sakte hain?

Agar haan ho to "HAAN" tap karein.

Agar nahi tou "NAHI" tap karein.

Shukriya."""


def build_monthly_message(
    customer_name: str,
    location: str,
    monthly_budget: int,
    preferences: list[str],
) -> str:
    """Build availability message for monthly plan request."""
    prefs = ", ".join(preferences) if preferences else "homemade food"
    return f"""Assalamualaikum.

{customer_name} ko {location} mein monthly dinner plan chahiye.

Customer budget: Rs. {monthly_budget}

Preferences: {prefs}

Kya aap yeh monthly plan provide kar sakti/sakte hain?

Agar haan ho to "HAAN" tap karein.

Agar nahi tou "NAHI" tap karein.

Shukriya."""


async def create_booking_requests(
    request_id: str,
    chef_ids: list[str],
) -> list[dict]:
    """
    Create booking requests for selected chefs.
    Stores bookings in Supabase with AI-generated messages.
    Chefs see these in their Provider Inbox.
    
    Returns list of booking results.
    """
    request = get_customer_request(request_id)
    if not request:
        return [{"error": "Request not found"}]
    
    results = []
    
    for chef_id in chef_ids:
        chef = get_chef_by_id(chef_id)
        if not chef:
            results.append({"chef_id": chef_id, "error": "Chef not found"})
            continue
        
        # Determine price for the booking
        request_type = request.get("request_type", "one_day")
        price = None
        
        if request_type == "one_day":
            # Use chef's menu price
            menu_items = get_menu_items_for_chef(chef_id)
            meal = request.get("meal", "")
            for item in menu_items:
                if meal.lower() in item.get("item_name", "").lower():
                    price = item.get("price", 0)
                    break
            if not price and menu_items:
                price = menu_items[0].get("price", 0)
            
            message = build_one_day_message(
                customer_name=request.get("customer_name", "Customer"),
                meal=request.get("meal", "meal"),
                date=request.get("date", "today"),
                time=normalize_meal_time(request.get("time")),
                location=request.get("location", ""),
                price=price or 0,
            )
        else:
            # Monthly plan - use customer budget
            price = chef.get("monthly_plan_price")
            budget = request.get("budget") or 0
            message = build_monthly_message(
                customer_name=request.get("customer_name", "Customer"),
                location=request.get("location", ""),
                monthly_budget=budget,
                preferences=request.get("preferences", []),
            )
        
        # Create booking record with AI-generated message
        booking = create_booking({
            "request_id": request_id,
            "chef_id": chef_id,
            "booking_type": request_type,
            "price": price,
            "status": "pending",
            "ai_message": message,
        })
        
        # Update chef match status
        update_chef_match_by_request_and_chef(request_id, chef_id, {"status": "pending"})
        
        results.append({
            "chef_id": chef_id,
            "chef_name": chef.get("name"),
            "booking_id": booking.get("id"),
            "status": "pending",
            "ai_message": message[:100] + "...",
        })
    
    return results
