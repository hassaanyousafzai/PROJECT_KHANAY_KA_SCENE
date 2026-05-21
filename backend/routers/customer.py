"""
Customer Router
Endpoints for customer requests and chef selection.
"""
from fastapi import APIRouter, UploadFile, File, Form
from agents.text_understanding import understand_text
from agents.customer_intent import extract_customer_intent
from agents.matching import match_and_rank_chefs
from agents.selection import understand_selection
from services.supabase_service import (
    create_customer_request,
    create_chef_matches,
    get_all_available_chefs,
    get_matches_for_request,
    update_chef_match_by_request_and_chef,
    create_agent_log,
)
from services.llm_service import transcribe_audio

router = APIRouter(prefix="/api/customer", tags=["Customer"])


@router.post("/request")
async def create_request(request: dict):
    """
    Create customer request from text.
    
    Input: {
        "customer_name": "Hassaan",
        "customer_phone": "+923001234567",
        "message": "Aaj raat biryani chahiye Gulberg mein"
    }
    """
    customer_name = request.get("customer_name", "Customer")
    customer_phone = request.get("customer_phone", "")
    message = request.get("message", "")
    
    if not message:
        return {"status": "error", "message": "Message is required"}
    
    # Agent 1: Understand text
    understanding = await understand_text(message)
    
    # Agent 3: Extract customer intent
    intent = await extract_customer_intent(message)
    
    # Save customer request
    request_data = {
        "customer_name": customer_name,
        "customer_phone": customer_phone,
        "request_type": intent.get("request_type", "one_day"),
        "meal": intent.get("meal"),
        "location": intent.get("location") or "Not specified",
        "date": intent.get("date"),
        "time": intent.get("time"),
        "budget": intent.get("monthly_budget") or intent.get("budget"),
        "preferences": intent.get("preferences", []),
        "status": "pending",
    }
    
    saved_request = create_customer_request(request_data)
    request_id = saved_request.get("id")
    
    # Log Agent 1
    create_agent_log({
        "request_id": request_id,
        "agent_name": "Voice/Text Understanding Agent",
        "input": {"message": message},
        "output": understanding,
        "action": f"Detected language: {understanding.get('language')}, role: {understanding.get('role')}",
    })
    
    # Log Agent 3
    create_agent_log({
        "request_id": request_id,
        "agent_name": "Customer Intent Agent",
        "input": {"message": message},
        "output": intent,
        "action": f"Extracted {intent.get('request_type')} request for {intent.get('meal', 'monthly plan')} in {intent.get('location')}",
    })
    
    # Agent 4: Match and rank chefs
    all_chefs_count = len(get_all_available_chefs())
    matches = await match_and_rank_chefs(intent)
    
    # Save matches to database
    match_records = []
    for match in matches:
        match_records.append({
            "request_id": request_id,
            "chef_id": match["chef_id"],
            "match_score": match["match_score"],
            "match_reason": match["match_reason"],
            "status": "shortlisted",
        })
    
    if match_records:
        create_chef_matches(match_records)
    
    # Log Agent 4
    create_agent_log({
        "request_id": request_id,
        "agent_name": "Home Food Matching Agent",
        "input": intent,
        "output": {
            "total_matches": len(matches),
            "top_matches": [{"name": m["chef_name"], "score": m["match_score"]} for m in matches]
        },
        "action": f"Found {len(matches)} matching home chefs",
    })
    
    return {
        "status": "success",
        "request": saved_request,
        "message": message,
        "understanding": understanding,
        "intent": intent,
        "matches": matches,
        "total_chefs_searched": all_chefs_count,
        "filtered_chefs_count": len(matches),
    }


@router.post("/request-voice")
async def create_request_voice(
    customer_name: str = Form("Customer"),
    customer_phone: str = Form(""),
    audio: UploadFile = File(...)
):
    """
    Create customer request from voice.
    """
    audio_data = await audio.read()
    transcript = await transcribe_audio(audio_data, audio.content_type or "audio/wav")
    
    result = await create_request({
        "customer_name": customer_name,
        "customer_phone": customer_phone,
        "message": transcript,
    })
    result["transcript"] = transcript
    
    return result


@router.post("/select")
async def select_chefs(request: dict):
    """
    Customer selects one or more home chefs.
    
    Input: {
        "request_id": "uuid",
        "message": "Sara aur Ghar Ka Dabba ko confirm kardo"
    }
    """
    request_id = request.get("request_id", "")
    message = request.get("message", "")
    
    if not request_id or not message:
        return {"status": "error", "message": "request_id and message are required"}
    
    # Get current matches
    matches = get_matches_for_request(request_id)
    
    if not matches:
        return {"status": "error", "message": "No matches found for this request"}
    
    # Build chef list for selection agent
    available_chefs = []
    for match in matches:
        chef = match.get("home_chefs", {})
        available_chefs.append({
            "chef_id": match["chef_id"],
            "chef_name": chef.get("name", "Unknown"),
        })
    
    # Agent 5: Understand selection
    selected_ids = await understand_selection(message, available_chefs)
    
    # Update match statuses
    for match in matches:
        if match["chef_id"] in selected_ids:
            update_chef_match_by_request_and_chef(
                request_id, match["chef_id"], {"status": "selected"}
            )
    
    # Log Agent 5
    create_agent_log({
        "request_id": request_id,
        "agent_name": "Selection Agent",
        "input": {"message": message, "available_chefs": available_chefs},
        "output": {"selected_ids": selected_ids},
        "action": f"Customer selected {len(selected_ids)} chef(s)",
    })
    
    # Get selected chef details
    selected_chefs = []
    for match in matches:
        if match["chef_id"] in selected_ids:
            chef = match.get("home_chefs", {})
            selected_chefs.append({
                "chef_id": match["chef_id"],
                "chef_name": chef.get("name", "Unknown"),
                "match_score": match.get("match_score"),
            })
    
    return {
        "status": "success",
        "selected_chefs": selected_chefs,
        "selected_ids": selected_ids,
        "request_id": request_id,
    }
