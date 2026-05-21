"""
Agent 3: Customer Intent Agent
Extracts structured request from customer natural language input.
"""
from services.llm_service import call_llm_json
from datetime import datetime
from utils.time_utils import normalize_meal_time


SYSTEM_INSTRUCTION = """You are a customer intent extraction agent for a Pakistani homemade food platform called "Khanay Ka Scene".
You understand customer food requests in Urdu, Roman Urdu, and English.

Key concepts:
- "one_day": customer wants a single meal (biryani, daal chawal, etc.)
- "monthly": customer wants a monthly dinner/lunch plan
- Common meals: biryani, daal chawal, chicken karahi, nihari, haleem, pulao, sabzi roti, paratha roll, etc.
- Common locations in Pakistan: Gulberg, F-11, G-9, DHA, Bahria Town, Johar Town, etc.
- Budget is usually in PKR (Pakistani Rupees)
- "aaj raat" = tonight, "kal" = tomorrow, "abhi" = now

Return JSON only."""


async def extract_customer_intent(message: str) -> dict:
    """
    Extract customer request intent from natural language.
    
    Returns:
        {
            "request_type": "one_day" | "monthly",
            "meal": "Biryani" (for one_day),
            "location": "Gulberg Islamabad",
            "date": "today",
            "time": "dinner",
            "budget": null or integer,
            "monthly_budget": null or integer (for monthly),
            "preferences": ["homemade", "healthy"],
            "delivery_preferred": true
        }
    """
    today = datetime.now().strftime("%Y-%m-%d")
    
    prompt = f"""Extract customer food request from this message:

Message: "{message}"
Today's date: {today}

Return a JSON object with:
- "request_type": "one_day" (single meal) or "monthly" (monthly plan)
- "meal": specific meal item if one_day request (string or null)
- "location": customer's area/location (string)
- "date": when they want food - "today", "tomorrow", or specific date (string)
- "time": meal time if mentioned — use words like "subah", "dopahar", "raat", "dinner", or a clock time; null if not mentioned
- "budget": budget for one-time meal in PKR (integer or null)
- "monthly_budget": monthly budget in PKR for monthly plans (integer or null)
- "preferences": food preferences like ["homemade", "healthy", "low oil", "spicy", "desi", "high protein", "vegetarian"] (array)
- "delivery_preferred": whether customer prefers delivery (boolean, default true)

Guidelines:
- If message mentions "monthly plan", "monthly dinner", "monthly", set request_type to "monthly"
- If message asks for specific food item, set request_type to "one_day"
- Convert Urdu/Roman Urdu time references to English
- "aaj raat" = date: "today", time: "raat"
- "kal dopahar" = date: "tomorrow", time: "dopahar"
- Do NOT guess time — leave "time" null unless the customer mentions it
- Set reasonable defaults for date only; not for time

Return ONLY the JSON object."""

    result = await call_llm_json(prompt, SYSTEM_INSTRUCTION)
    
    # Set defaults
    if "request_type" not in result:
        result["request_type"] = "one_day"
    if "preferences" not in result:
        result["preferences"] = ["homemade"]
    if "date" not in result:
        result["date"] = "today"
    result["time"] = normalize_meal_time(result.get("time"))

    return result
