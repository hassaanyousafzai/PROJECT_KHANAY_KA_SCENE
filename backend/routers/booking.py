"""
Booking Router
Endpoints for booking creation and management.
"""
from fastapi import APIRouter
from agents.booking_orchestration import create_booking_requests
from agents.followup import generate_follow_up
from services.supabase_service import (
    create_agent_log,
    get_bookings_for_request,
    get_booking,
    update_booking,
)

router = APIRouter(prefix="/api/booking", tags=["Booking"])


@router.post("/create-bookings")
async def create_bookings(request: dict):
    """
    Create booking requests for selected chefs.
    Bookings appear in Provider Inbox for chef confirmation.
    
    Input: {
        "request_id": "uuid",
        "chef_ids": ["uuid1", "uuid2"]
    }
    """
    request_id = request.get("request_id", "")
    chef_ids = request.get("chef_ids", [])
    
    if not request_id or not chef_ids:
        return {"status": "error", "message": "request_id and chef_ids are required"}
    
    # Agent 6: Create booking requests
    results = await create_booking_requests(request_id, chef_ids)
    
    # Log Agent 6
    create_agent_log({
        "request_id": request_id,
        "agent_name": "Booking Orchestration Agent",
        "input": {"chef_ids": chef_ids},
        "output": {"results": results},
        "action": f"Created {len(chef_ids)} booking request(s) → sent to Provider Inbox",
    })
    
    return {
        "status": "bookings_created",
        "results": results,
        "request_id": request_id,
    }


@router.post("/follow-up")
async def follow_up(request: dict):
    """
    Generate follow-up reminder for a booking.
    
    Input: {"booking_id": "uuid"}
    """
    booking_id = request.get("booking_id", "")
    
    if not booking_id:
        return {"status": "error", "message": "booking_id is required"}
    
    result = await generate_follow_up(booking_id)
    return result


@router.get("/status/{request_id}")
async def get_booking_status(request_id: str):
    """Get all bookings for a request."""
    bookings = get_bookings_for_request(request_id)
    return {
        "request_id": request_id,
        "bookings": bookings,
    }


@router.post("/complete")
async def complete_booking(request: dict):
    """
    Mark a booking as completed.
    
    Input: {"booking_id": "uuid"}
    """
    booking_id = request.get("booking_id", "")
    
    if not booking_id:
        return {"status": "error", "message": "booking_id is required"}
    
    booking = get_booking(booking_id)
    if not booking:
        return {"status": "error", "message": "Booking not found"}
        
    # Update status in db
    update_booking(booking_id, {"status": "completed"})
    
    # Log order completion
    request_id = booking.get("request_id")
    if request_id:
        create_agent_log({
            "request_id": request_id,
            "agent_name": "Order Completion Agent",
            "input": {"booking_id": booking_id},
            "output": {"status": "completed"},
            "action": f"Order from Chef {booking.get('home_chefs', {}).get('name', 'Unknown')} completed & received!",
        })
        
    return {
        "status": "success",
        "message": "Booking marked as completed",
        "booking_id": booking_id,
    }
