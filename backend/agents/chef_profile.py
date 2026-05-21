"""
Agent 2: Home Chef Profile Extraction Agent
Extracts structured profile data from chef registration messages.
"""
import re
from services.llm_service import call_llm_json


SYSTEM_INSTRUCTION = """You are a profile extraction agent for a Pakistani homemade food platform called "Khanay Ka Scene".
You extract structured home chef profiles from natural language messages in Urdu, Roman Urdu, or English.

Important rules:
1. Extract all mentioned food items as menu_items with their prices
2. If no prices mentioned, set price to 0 and mark needs_price=true
3. Determine recurring_type: "one_day" for single meals, "monthly" for plans, or both
4. NEVER generate a rating - ratings are only from customers
5. If location is not clear, ask for it
6. If food items are not mentioned, mark needs_menu=true
7. Common Pakistani food items: biryani, daal chawal, chicken karahi, nihari, haleem, pulao, sabzi roti, paratha, etc.
8. The name should be the chef's name or business name

Return JSON only."""


async def extract_chef_profile(message: str, phone: str) -> dict:
    """
    Extract home chef profile from registration message.
    
    Returns:
        {
            "name": "...",
            "phone": "+92...",
            "location": "...",
            "service_area": "...",
            "food_categories": ["Pakistani", "Homemade"],
            "menu_items": [{"name": "Biryani", "price": 450}],
            "recurring_type": ["one_day", "monthly"],
            "monthly_plan_price": 15000,
            "delivery_available": true,
            "daily_capacity": 10,
            "needs_menu": false,
            "needs_price": false,
            "needs_location": false,
            "needs_recurring_type": false
        }
    """
    prompt = f"""Extract home chef profile from this registration message:

Message: "{message}"
Phone: "{phone}"

Return a JSON object with these fields:
- "name": chef's name or business name (string)
- "phone": the phone number provided (string)
- "location": their location/area (string)
- "service_area": delivery/service area if mentioned (string or null)
- "food_categories": categories like ["Pakistani", "Homemade", "Desi"] (array)
- "menu_items": array of objects with "name" (string) and "price" (integer in PKR)
- "recurring_type": array containing "one_day" and/or "monthly"
- "monthly_plan_price": monthly plan price in PKR (integer or null)
- "delivery_available": whether delivery is available (boolean, default true)
- "daily_capacity": daily order capacity (integer, default 10)
- "needs_menu": true if no food items were mentioned
- "needs_price": true if food items mentioned but no prices
- "needs_location": true if location was not mentioned
- "needs_recurring_type": true if it's unclear whether they offer one-time, monthly, or both

Important:
- Do NOT include any rating field
- Price should be in PKR (Pakistani Rupees)
- Default daily_capacity to 10 if not mentioned
- Default delivery_available to true if not mentioned
- If they mention both one-time meals and monthly plans, include both in recurring_type

Return ONLY the JSON object."""

    result = await call_llm_json(prompt, SYSTEM_INSTRUCTION)
    result["phone"] = phone  # Ensure phone is always set
    return normalize_chef_profile(result, phone, message)


def _non_empty_str(value) -> str | None:
    """Return stripped string or None if missing/null."""
    if value is None:
        return None
    text = str(value).strip()
    return text if text else None


def _infer_name_from_message(message: str) -> str | None:
    """Best-effort name from Roman Urdu patterns like 'Main Sara hoon'."""
    patterns = [
        r"(?:main|mein|mai|mujhe)\s+(.+?)\s+(?:hoon|hun|hain)\b",
        r"(?:i am|i'm|my name is)\s+(.+?)(?:\.|,|$)",
        r"(?:mera naam|naam)\s+(.+?)(?:\.|,|$)",
    ]
    for pattern in patterns:
        match = re.search(pattern, message, re.IGNORECASE)
        if match:
            candidate = match.group(1).strip().title()
            if len(candidate) >= 2:
                return candidate
    return None


def normalize_chef_profile(profile: dict, phone: str, message: str = "") -> dict:
    """
    Fill required DB fields when the LLM returns null/empty values.
    JSON null makes profile.get('name', default) return None — fix that here.
    """
    name = _non_empty_str(profile.get("name"))
    if not name:
        name = _infer_name_from_message(message)
    if not name:
        location_hint = _non_empty_str(profile.get("location"))
        if location_hint:
            name = f"Chef {location_hint}"
        else:
            digits = re.sub(r"\D", "", phone)[-4:] or "New"
            name = f"Home Chef {digits}"
    profile["name"] = name

    location = _non_empty_str(profile.get("location"))
    if not location:
        location = _non_empty_str(profile.get("service_area"))
    if not location:
        profile["needs_location"] = True
        profile["location"] = "Not specified"
    else:
        profile["location"] = location
        profile["needs_location"] = False

    if not profile.get("food_categories"):
        profile["food_categories"] = ["Pakistani", "Homemade"]

    if not profile.get("recurring_type"):
        profile["recurring_type"] = ["one_day"]

    return profile


def get_follow_up_question(profile: dict) -> str | None:
    """Generate follow-up question if profile is incomplete."""
    if profile.get("needs_name"):
        return "Aap ka naam ya kitchen ka naam batayein (e.g. Sara's Kitchen)."
    if profile.get("needs_menu"):
        return "Aap kaun kaun se meals provide kar sakti/sakte hain? Example: biryani, daal chawal, chicken karahi, sabzi, roti, rice, etc."
    if profile.get("needs_price"):
        return "One-time meal ka price aur monthly plan ka price mention kar dein."
    if profile.get("needs_location"):
        return "Aap kis area mein food provide karti/karte hain?"
    if profile.get("needs_recurring_type"):
        return "Kya aap one-time meal deti/dete hain, monthly plan deti/dete hain, ya dono?"
    return None
