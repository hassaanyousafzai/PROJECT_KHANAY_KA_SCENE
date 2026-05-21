"""Normalize meal times from customer intent and format for Urdu messages."""
import re

# Substring matches (order matters — longer phrases first)
_TIME_PHRASES: list[tuple[str, str]] = [
    ("raat ko", "9:00 PM"),
    ("aaj raat", "9:00 PM"),
    ("raat", "9:00 PM"),
    ("dopahar", "1:00 PM"),
    ("dupeher", "1:00 PM"),
    ("dhupehar", "1:00 PM"),
    ("subah", "9:00 AM"),
    ("morning", "9:00 AM"),
    ("nashta", "9:00 AM"),
    ("breakfast", "9:00 AM"),
    ("lunch", "1:00 PM"),
    ("dinner", "9:00 PM"),
    ("shaam", "9:00 PM"),
]

_EMPTY_VALUES = frozenset({"", "null", "none", "n/a", "not specified", "unknown"})


def normalize_meal_time(time_val) -> str | None:
    """
    Map natural-language meal times to display times.
    Returns None when the customer did not specify a time.
    """
    if time_val is None:
        return None

    if not isinstance(time_val, str):
        time_val = str(time_val)

    t = time_val.strip()
    if t.lower() in _EMPTY_VALUES:
        return None

    lower = t.lower()
    for phrase, display in _TIME_PHRASES:
        if phrase in lower:
            return display

    if re.search(r"\d", lower):
        return t

    return t


def schedule_phrase(date: str, time: str | None) -> str:
    """Urdu schedule fragment for booking messages."""
    date_part = (date or "today").strip()
    if time:
        return f"{date_part} {time} par"
    return date_part
