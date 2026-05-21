"""
PROJECT KHANAY KA SCENE - Groq AI Service
Wrapper for Groq API calls with structured prompts.
"""
import json
from groq import AsyncGroq
from config import settings

# Configure Groq
client = AsyncGroq(api_key=settings.groq_api_key)

# Default models
PRIMARY_MODEL = "llama-3.3-70b-versatile"
FALLBACK_MODEL = "llama-3.1-8b-instant"
AUDIO_MODEL = "whisper-large-v3-turbo"


async def call_llm(prompt: str, system_instruction: str = None) -> str:
    """Call Groq API with a prompt and optional system instruction, falling back if needed."""
    messages = []
    if system_instruction:
        messages.append({"role": "system", "content": system_instruction})
    messages.append({"role": "user", "content": prompt})

    try:
        # Try primary model
        completion = await client.chat.completions.create(
            model=PRIMARY_MODEL,
            messages=messages,
            temperature=0.7,
        )
        return completion.choices[0].message.content
    except Exception as e:
        print(f"Groq API error with {PRIMARY_MODEL}: {e}. Retrying with {FALLBACK_MODEL}...")
        try:
            # Try fallback model
            completion = await client.chat.completions.create(
                model=FALLBACK_MODEL,
                messages=messages,
                temperature=0.7,
            )
            return completion.choices[0].message.content
        except Exception as fallback_err:
            print(f"Groq API error with fallback {FALLBACK_MODEL}: {fallback_err}")
            raise


async def call_llm_json(prompt: str, system_instruction: str = None) -> dict:
    """Call Groq and parse JSON response."""
    # Add a strong hint to output ONLY JSON if system_instruction is provided
    sys_inst = system_instruction or "You are a helpful AI."
    if "json" not in sys_inst.lower():
        sys_inst += " Return ONLY valid JSON."
    
    response_text = await call_llm(prompt, sys_inst)

    # Clean response - extract JSON from markdown code blocks if present
    text = response_text.strip()
    if text.startswith("```json"):
        text = text[7:]
    elif text.startswith("```"):
        text = text[3:]
    if text.endswith("```"):
        text = text[:-3]
    text = text.strip()

    try:
        return json.loads(text)
    except json.JSONDecodeError:
        # Try to find JSON in the response
        start = text.find("{")
        end = text.rfind("}") + 1
        if start != -1 and end > start:
            return json.loads(text[start:end])
        # Try array
        start = text.find("[")
        end = text.rfind("]") + 1
        if start != -1 and end > start:
            return json.loads(text[start:end])
        raise ValueError(f"Could not parse JSON from Groq response: {response_text[:200]}")


async def transcribe_audio(audio_data: bytes, mime_type: str = "audio/wav") -> str:
    """Transcribe audio using Groq Whisper."""
    try:
        # Determine file extension based on mime_type or just use .wav
        ext = ".wav"
        if "ogg" in mime_type:
            ext = ".ogg"
        elif "mp4" in mime_type:
            ext = ".mp4"
        elif "mpeg" in mime_type or "mp3" in mime_type:
            ext = ".mp3"
            
        file_tuple = (f"audio{ext}", audio_data)
        
        transcription = await client.audio.transcriptions.create(
            file=file_tuple,
            model=AUDIO_MODEL,
            prompt="The audio may be in Urdu, Roman Urdu, or English.",
            language="ur", # Force Urdu to handle Roman Urdu and Urdu better natively
        )
        return transcription.text.strip()
    except Exception as e:
        print(f"Audio transcription error with {AUDIO_MODEL}: {e}")
        raise
