"""
Agent 7: Confirmation Agent
Processes WhatsApp webhook responses from chefs.
"""
from services.supabase_service import (
    get_chef_by_whatsapp_number,
    get_pending_booking_for_chef,
    update_booking,
    update_chef_match_by_request_and_chef,
    create_whatsapp_log,
    create_agent_log,
)
from datetime import datetime


# Positive responses
POSITIVE_RESPONSES = {"haan", "yes", "ji", "available", "ha", "ok", "han", "jee"}
# Negative responses
NEGATIVE_RESPONSES = {"nahi", "no", "not available", "nhi", "na", "sorry"}


async def process_webhook_response(from_number: str, body: str) -> dict:
    """
    Process Twilio WhatsApp webhook response.
    
    Args:
        from_number: WhatsApp number (format: whatsapp:+923001234567)
        body: Message body (HAAN, NAHI, etc.)
    
    Returns:
        Result dict with booking update status
    """
    # Find the chef
    chef = get_chef_by_whatsapp_number(from_number)
    if not chef:
        return {
            "status": "error",
            "message": "Chef not found for this number",
            "from": from_number
        }
    
    # Find pending booking for this chef
    booking = get_pending_booking_for_chef(chef["id"])
    if not booking:
        return {
            "status": "error",
            "message": "No pending booking found for this chef",
            "chef_name": chef["name"]
        }
    
    # Normalize response
    response_text = body.strip().lower()
    
    # Determine status
    if response_text in POSITIVE_RESPONSES:
        status = "accepted"
        booking_status = "confirmed"
    elif response_text in NEGATIVE_RESPONSES:
        status = "rejected"
        booking_status = "rejected"
    else:
        status = "unknown"
        booking_status = "pending"
    
    # Update booking
    booking_update = {"status": booking_status}
    if booking_status == "confirmed":
        booking_update["confirmed_at"] = datetime.now().isoformat()
    
    update_booking(booking["id"], booking_update)
    
    # Update chef match status
    request_id = booking.get("request_id")
    if request_id:
        update_chef_match_by_request_and_chef(
            request_id, chef["id"], {"status": status}
        )
    
    # Log incoming WhatsApp message
    create_whatsapp_log({
        "booking_id": booking["id"],
        "chef_id": chef["id"],
        "message": body,
        "direction": "incoming",
        "response": status,
    })
    
    # Log agent action
    if request_id:
        create_agent_log({
            "request_id": request_id,
            "agent_name": "Confirmation Agent",
            "input": {"from": from_number, "body": body},
            "output": {"status": status, "booking_status": booking_status},
            "action": f"Chef {chef['name']} responded with '{body}' → booking {booking_status}",
        })
    
    return {
        "status": "booking_updated",
        "chef_name": chef["name"],
        "chef_id": chef["id"],
        "chef_phone": chef.get("phone"),
        "booking_id": booking["id"],
        "booking_status": booking_status,
        "response": status,
        "request_id": request_id,
    }
