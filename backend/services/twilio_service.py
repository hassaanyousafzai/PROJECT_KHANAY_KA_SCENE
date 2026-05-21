"""
PROJECT KHANAY KA SCENE - Twilio WhatsApp Service
Sends WhatsApp messages via Twilio Sandbox.
"""
from twilio.rest import Client
from config import settings


def get_twilio_client() -> Client:
    """Get Twilio client."""
    return Client(settings.twilio_account_sid, settings.twilio_auth_token)


def send_whatsapp_message(to: str, body: str) -> dict:
    """
    Send WhatsApp message via Twilio Sandbox.
    
    Args:
        to: Phone number in format 'whatsapp:+923001234567'
        body: Message text
    
    Returns:
        dict with message sid and status
    """
    try:
        client = get_twilio_client()
        
        # Ensure 'whatsapp:' prefix
        if not to.startswith("whatsapp:"):
            to = f"whatsapp:{to}"
        
        message = client.messages.create(
            from_=settings.twilio_whatsapp_from,
            body=body,
            to=to
        )
        
        return {
            "sid": message.sid,
            "status": message.status,
            "to": to,
            "body": body
        }
    except Exception as e:
        print(f"Twilio WhatsApp error: {e}")
        return {
            "sid": None,
            "status": "failed",
            "error": str(e),
            "to": to,
            "body": body
        }
