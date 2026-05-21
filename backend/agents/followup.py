"""
Agent 8: Follow-Up & Rating Agent
Generates follow-up reminders and processes customer ratings.
"""
from utils.time_utils import normalize_meal_time
from services.supabase_service import (
    get_booking,
    update_booking,
    create_rating,
    update_chef_rating,
    create_agent_log,
)


async def generate_follow_up(booking_id: str) -> dict:
    """
    Generate follow-up reminder for a confirmed booking.
    
    Returns:
        Reminder message and booking details
    """
    booking = get_booking(booking_id)
    if not booking:
        return {"error": "Booking not found"}
    
    chef = booking.get("home_chefs", {})
    request = booking.get("customer_requests", {})
    
    booking_type = booking.get("booking_type", "one_day")
    chef_name = chef.get("name", "Chef")
    chef_phone = chef.get("phone", "")
    location = request.get("location", "")
    
    if booking_type == "one_day":
        date = request.get("date", "today")
        time = normalize_meal_time(request.get("time"))
        meal = request.get("meal", "meal")
        when = f"{date} ({time})" if time else date
        reminder = (
            f"✅ Your {meal} order is confirmed!\n\n"
            f"Chef: {chef_name}\n"
            f"Contact: {chef_phone}\n"
            f"Delivery/Pickup: {when}\n"
            f"Location: {location}\n"
            f"Price: Rs. {booking.get('price', 'TBD')}\n\n"
            f"Enjoy your homemade food! 🍛"
        )
    else:
        reminder = (
            f"✅ Your monthly dinner plan is confirmed!\n\n"
            f"Chef: {chef_name}\n"
            f"Contact: {chef_phone}\n"
            f"Monthly Price: Rs. {booking.get('price', 'TBD')}\n"
            f"Location: {location}\n\n"
            f"Your plan starts soon. Enjoy daily homemade food! 🍛"
        )
    
    # Log the follow-up
    request_id = booking.get("request_id")
    if request_id:
        create_agent_log({
            "request_id": request_id,
            "agent_name": "Follow-Up Agent",
            "input": {"booking_id": booking_id},
            "output": {"reminder": reminder},
            "action": "Generated follow-up reminder",
        })
    
    return {
        "reminder": reminder,
        "booking_id": booking_id,
        "booking_status": booking.get("status"),
        "chef_name": chef_name,
        "chef_phone": chef_phone if booking.get("status") == "confirmed" else "Hidden until confirmed",
        "confirmed_at": booking.get("confirmed_at"),
    }


async def process_rating(
    booking_id: str,
    rating_score: int,
    review_text: str = None,
) -> dict:
    """
    Process customer rating for a completed booking.
    Updates chef's average rating.
    """
    booking = get_booking(booking_id)
    if not booking:
        return {"error": "Booking not found"}
    
    chef_id = booking.get("chef_id")
    request = booking.get("customer_requests", {})
    customer_name = request.get("customer_name", "Customer")
    
    # Create rating
    rating = create_rating({
        "booking_id": booking_id,
        "chef_id": chef_id,
        "customer_name": customer_name,
        "rating_score": rating_score,
        "review_text": review_text,
    })
    
    # Update booking status to completed
    update_booking(booking_id, {"status": "completed"})
    
    # Recalculate chef average rating
    update_chef_rating(chef_id)
    
    # Get updated chef info
    from services.supabase_service import get_chef_by_id
    updated_chef = get_chef_by_id(chef_id)
    
    # Log the rating
    request_id = booking.get("request_id")
    if request_id:
        create_agent_log({
            "request_id": request_id,
            "agent_name": "Rating Agent",
            "input": {"rating_score": rating_score, "review_text": review_text},
            "output": {
                "new_average": updated_chef.get("average_rating") if updated_chef else None,
                "total_ratings": updated_chef.get("rating_count") if updated_chef else None,
            },
            "action": f"Customer rated {rating_score}/5 - chef average updated",
        })
    
    return {
        "status": "rating_saved",
        "rating_score": rating_score,
        "new_average_rating": updated_chef.get("average_rating") if updated_chef else None,
        "total_ratings": updated_chef.get("rating_count") if updated_chef else None,
    }
