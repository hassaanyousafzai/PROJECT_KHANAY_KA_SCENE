"""
Agent 1: Voice/Text Understanding Agent
Accepts Urdu, Roman Urdu, English input.
Normalizes text and detects language.
"""
from services.llm_service import call_llm_json


SYSTEM_INSTRUCTION = """You are a text understanding agent for a Pakistani homemade food platform called "Khanay Ka Scene".
Your job is to:
1. Detect the language (urdu, roman_urdu, english, mixed)
2. Clean and normalize the text
3. Determine if the user is a "home_chef" registering to provide food, or a "customer" requesting food

Signs of home chef:
- Mentions cooking, providing food, offering meals
- Mentions menu items with prices
- Mentions tiffin service, monthly plans they offer
- Mentions capacity, delivery
- Says things like "main banati hoon", "I cook", "meal provide karti hoon"

Signs of customer:
- Asking for food, meals, or plans
- Mentions wanting to order or find food
- Says things like "chahiye", "I need", "looking for", "order karna hai"

Return JSON only."""


async def understand_text(raw_text: str) -> dict:
    """
    Process raw text input and return structured understanding.
    
    Returns:
        {
            "language": "urdu" | "roman_urdu" | "english" | "mixed",
            "role": "home_chef" | "customer",
            "cleaned_text": "...",
            "confidence": 0.0-1.0
        }
    """
    prompt = f"""Analyze this text from a Pakistani food platform user:

Text: "{raw_text}"

Return a JSON object with:
- "language": detected language ("urdu", "roman_urdu", "english", or "mixed")
- "role": whether user is "home_chef" (registering to cook/provide food) or "customer" (looking for food)
- "cleaned_text": normalized clean version of the text
- "confidence": your confidence in the role detection (0.0 to 1.0)

Return ONLY the JSON object, no explanation."""

    result = await call_llm_json(prompt, SYSTEM_INSTRUCTION)
    return result
