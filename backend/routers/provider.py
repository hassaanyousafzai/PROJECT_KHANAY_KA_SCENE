"""
Provider Router
Endpoints for home chef inbox and booking responses.
Replaces Twilio/WhatsApp with in-app confirmation.
"""
from fastapi import APIRouter
from datetime import datetime
from services.supabase_service import (
    get_pending_bookings_for_chef_phone,
    get_all_bookings_for_chef_phone,
    get_booking,
    update_booking,
    update_chef_match_by_request_and_chef,
    get_next_pending_booking_for_request,
    create_agent_log,
)
from agents.followup import generate_follow_up

router = APIRouter(prefix="/api/provider", tags=["Provider"])


@router.get("/inbox")
async def provider_inbox(phone: str = ""):
    """
    Get all pending booking requests for a home chef.
    
    Query: ?phone=+923001234567
    
    Returns pending bookings with customer request details.
    """
    if not phone:
        return {"status": "error", "message": "phone query parameter is required"}
    
    pending = get_pending_bookings_for_chef_phone(phone)
    all_bookings = get_all_bookings_for_chef_phone(phone)
    
    return {
        "status": "success",
        "phone": phone,
        "pending_count": len(pending),
        "total_count": len(all_bookings),
        "pending_bookings": pending,
        "all_bookings": all_bookings,
    }


@router.post("/respond")
async def provider_respond(payload: dict):
    """
    Process home chef's response to a booking request.
    
    Input: {
        "booking_id": "uuid",
        "response": "HAAN" or "NAHI"
    }
    
    If HAAN:
    - booking.status = confirmed
    - chef_matches.status = accepted
    - confirmed_at = now()
    - create follow-up reminder
    - create agent log
    
    If NAHI:
    - booking.status = rejected
    - chef_matches.status = rejected
    - create agent log
    - check for next selected chef
    """
    booking_id = payload.get("booking_id", "")
    response = payload.get("response", "").strip().upper()
    
    if not booking_id:
        return {"status": "error", "message": "booking_id is required"}
    
    if response not in ("HAAN", "NAHI"):
        return {"status": "error", "message": "response must be HAAN or NAHI"}
    
    # Get booking details
    booking = get_booking(booking_id)
    if not booking:
        return {"status": "error", "message": "Booking not found"}
    
    chef = booking.get("home_chefs", {})
    request = booking.get("customer_requests", {})
    request_id = booking.get("request_id")
    chef_id = booking.get("chef_id")
    
    if response == "HAAN":
        # Update booking to confirmed
        update_booking(booking_id, {
            "status": "confirmed",
            "confirmed_at": datetime.now().isoformat(),
        })
        
        # Update chef match
        if request_id and chef_id:
            update_chef_match_by_request_and_chef(
                request_id, chef_id, {"status": "accepted"}
            )
        
        # Generate follow-up reminder
        follow_up = await generate_follow_up(booking_id)
        
        # Log agent action
        if request_id:
            create_agent_log({
                "request_id": request_id,
                "agent_name": "Provider Confirmation Agent",
                "input": {"booking_id": booking_id, "response": "HAAN"},
                "output": {"status": "confirmed", "follow_up": follow_up.get("reminder", "")[:200]},
                "action": f"Chef {chef.get('name', 'Unknown')} accepted booking → CONFIRMED",
            })
        
        return {
            "status": "confirmed",
            "booking_id": booking_id,
            "chef_name": chef.get("name"),
            "chef_phone": chef.get("phone"),
            "follow_up": follow_up,
            "request_id": request_id,
        }
    
    else:  # NAHI
        # Update booking to rejected
        update_booking(booking_id, {"status": "rejected"})
        
        # Update chef match
        if request_id and chef_id:
            update_chef_match_by_request_and_chef(
                request_id, chef_id, {"status": "rejected"}
            )
        
        # Check for next selected chef
        next_booking = None
        if request_id and chef_id:
            next_booking = get_next_pending_booking_for_request(request_id, chef_id)
        
        # Log agent action
        if request_id:
            next_chef_name = next_booking.get("home_chefs", {}).get("name") if next_booking else None
            create_agent_log({
                "request_id": request_id,
                "agent_name": "Provider Confirmation Agent",
                "input": {"booking_id": booking_id, "response": "NAHI"},
                "output": {
                    "status": "rejected",
                    "next_chef": next_chef_name,
                },
                "action": f"Chef {chef.get('name', 'Unknown')} rejected booking → trying next chef" if next_booking else f"Chef {chef.get('name', 'Unknown')} rejected booking → no more chefs",
            })
        
        return {
            "status": "rejected",
            "booking_id": booking_id,
            "chef_name": chef.get("name"),
            "next_booking": {
                "booking_id": next_booking.get("id"),
                "chef_name": next_booking.get("home_chefs", {}).get("name"),
            } if next_booking else None,
            "request_id": request_id,
        }
