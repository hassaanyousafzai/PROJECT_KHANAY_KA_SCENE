"""
Ratings Router
Endpoint for customer ratings after completed orders.
"""
from fastapi import APIRouter
from agents.followup import process_rating

router = APIRouter(prefix="/api", tags=["Ratings"])


@router.post("/ratings")
async def submit_rating(request: dict):
    """
    Customer rates home chef after order.
    
    Input: {
        "booking_id": "uuid",
        "rating_score": 5,
        "review_text": "Food was fresh"
    }
    """
    booking_id = request.get("booking_id", "")
    rating_score = request.get("rating_score", 5)
    review_text = request.get("review_text", "")
    
    if not booking_id:
        return {"status": "error", "message": "booking_id is required"}
    
    if not (1 <= rating_score <= 5):
        return {"status": "error", "message": "rating_score must be between 1 and 5"}
    
    result = await process_rating(booking_id, rating_score, review_text)
    return result
