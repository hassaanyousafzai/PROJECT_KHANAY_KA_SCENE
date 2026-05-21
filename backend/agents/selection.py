"""
Agent 5: Selection Agent
Understands customer selection from natural language.
"""
from services.llm_service import call_llm_json


SYSTEM_INSTRUCTION = """You are a selection understanding agent for a Pakistani food platform.
You understand customer selections in Urdu, Roman Urdu, and English.

The customer is selecting from a list of home chefs.
They might use:
- Chef names: "Sara ko confirm kardo"
- Option numbers: "Option 1 and 2"
- Multiple selections: "Sara aur Ghar Ka Dabba ko confirm kardo"
- Simple confirmations: "First one", "Pehla wala"

Return JSON only."""


async def understand_selection(message: str, available_chefs: list[dict]) -> list[str]:
    """
    Parse customer selection message and return selected chef IDs.
    
    Args:
        message: Customer selection text
        available_chefs: List of matched chefs with id, name, etc.
    
    Returns:
        List of selected chef IDs
    """
    # Build chef list context
    chef_list = []
    for i, chef in enumerate(available_chefs, 1):
        chef_list.append(f"Option {i}: {chef.get('chef_name', '')} (ID: {chef.get('chef_id', '')})")
    
    chef_context = "\n".join(chef_list)
    
    prompt = f"""The customer is selecting from these home chefs:

{chef_context}

Customer's selection message: "{message}"

Return a JSON object with:
- "selected_ids": array of chef IDs that the customer selected
- "selection_text": what the customer selected in plain English

Match by:
- Name match (partial or full)
- Option number (e.g., "Option 1" or "1")
- "Pehla" = first, "Doosra" = second, "Teesra" = third
- "Sab" or "all" = all options
- "Confirm kardo" after a name = select that chef

Return ONLY the JSON object."""

    result = await call_llm_json(prompt, SYSTEM_INSTRUCTION)
    return result.get("selected_ids", [])
