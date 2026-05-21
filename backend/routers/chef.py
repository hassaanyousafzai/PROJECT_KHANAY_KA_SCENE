"""
Chef Registration Router
Endpoints for home chef registration via text and voice.
"""
from fastapi import APIRouter, UploadFile, File, Form
from agents.text_understanding import understand_text
from agents.chef_profile import extract_chef_profile, get_follow_up_question
from services.supabase_service import (
    create_home_chef,
    create_menu_items,
    get_chef_by_phone,
    create_agent_log,
)
from services.llm_service import transcribe_audio

router = APIRouter(prefix="/api/chef", tags=["Chef"])


@router.post("/register")
async def register_chef(request: dict):
    """
    Register home chef from text message.
    
    Input: {"phone": "+923001234567", "message": "Main Sara hoon..."}
    """
    phone = request.get("phone", "")
    message = request.get("message", "")
    
    if not phone or not message:
        return {"status": "error", "message": "Phone and message are required"}
    
    # Check if chef already exists
    existing = get_chef_by_phone(phone)
    if existing:
        return {
            "status": "already_exists",
            "message": "Chef already registered with this phone number",
            "chef_profile": existing
        }
    
    # Agent 1: Understand text
    understanding = await understand_text(message)
    
    # Agent 2: Extract chef profile
    profile = await extract_chef_profile(message, phone)
    
    # Check for missing fields
    follow_up = get_follow_up_question(profile)
    if follow_up:
        return {
            "status": "needs_info",
            "message": follow_up,
            "partial_profile": profile,
            "understanding": understanding
        }
    
    # Save chef to database (profile already normalized in extract_chef_profile)
    chef_data = {
        "name": profile.get("name") or "Unknown Chef",
        "phone": phone,
        "location": profile.get("location") or "Not specified",
        "service_area": profile.get("service_area"),
        "food_categories": profile.get("food_categories") or ["Pakistani", "Homemade"],
        "recurring_type": profile.get("recurring_type") or ["one_day"],
        "monthly_plan_price": profile.get("monthly_plan_price"),
        "delivery_available": profile.get("delivery_available", True),
        "daily_capacity": profile.get("daily_capacity") or 10,
        "available": True,
        "average_rating": 0,
        "rating_count": 0,
    }
    
    chef = create_home_chef(chef_data)
    
    # Save menu items
    menu_items = profile.get("menu_items", [])
    if menu_items and chef.get("id"):
        create_menu_items(chef["id"], menu_items)
    
    # Log agent action
    create_agent_log({
        "request_id": None,
        "agent_name": "Chef Profile Agent",
        "input": {"phone": phone, "message": message},
        "output": profile,
        "action": f"Registered home chef: {profile.get('name')}",
    })
    
    return {
        "status": "success",
        "message": "Registration successful. Your home food profile has been created.",
        "chef_profile": chef,
        "menu_items": menu_items,
        "understanding": understanding,
    }


@router.post("/register-voice")
async def register_chef_voice(
    phone: str = Form(...),
    audio: UploadFile = File(...)
):
    """
    Register home chef from voice message.
    
    Input: audio file + phone number
    """
    # Read audio
    audio_data = await audio.read()
    
    # Transcribe using Groq Whisper
    transcript = await transcribe_audio(audio_data, audio.content_type or "audio/wav")
    
    # Reuse text registration
    result = await register_chef({"phone": phone, "message": transcript})
    result["transcript"] = transcript
    
    return result
