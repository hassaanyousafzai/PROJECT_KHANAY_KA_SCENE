"""
PROJECT KHANAY KA SCENE - Supabase Database Service
All database CRUD operations.
"""
from database import supabase
from datetime import datetime
import json


# ============================================
# HOME CHEFS
# ============================================

def create_home_chef(chef_data: dict) -> dict:
    """Insert a new home chef record."""
    result = supabase.table("home_chefs").insert(chef_data).execute()
    return result.data[0] if result.data else {}


def get_chef_by_phone(phone: str) -> dict | None:
    """Find chef by phone number."""
    result = supabase.table("home_chefs").select("*").eq("phone", phone).execute()
    return result.data[0] if result.data else None


def get_chef_by_id(chef_id: str) -> dict | None:
    """Find chef by ID."""
    result = supabase.table("home_chefs").select("*").eq("id", chef_id).execute()
    return result.data[0] if result.data else None


def get_all_available_chefs() -> list:
    """Get all available home chefs."""
    result = supabase.table("home_chefs").select("*").eq("available", True).execute()
    return result.data or []


def update_chef(chef_id: str, updates: dict) -> dict:
    """Update chef record."""
    result = supabase.table("home_chefs").update(updates).eq("id", chef_id).execute()
    return result.data[0] if result.data else {}


def get_chef_by_whatsapp_number(whatsapp_from: str) -> dict | None:
    """Find chef by WhatsApp number (format: whatsapp:+923001234567)."""
    phone = whatsapp_from.replace("whatsapp:", "")
    return get_chef_by_phone(phone)


# ============================================
# MENU ITEMS
# ============================================

def create_menu_items(chef_id: str, items: list[dict]) -> list:
    """Insert menu items for a chef."""
    menu_data = []
    for item in items:
        menu_data.append({
            "chef_id": chef_id,
            "item_name": item.get("name", item.get("item_name", "")),
            "price": item.get("price", 0),
            "category": item.get("category", "Pakistani"),
            "available": True
        })
    if menu_data:
        result = supabase.table("menu_items").insert(menu_data).execute()
        return result.data or []
    return []


def get_menu_items_for_chef(chef_id: str) -> list:
    """Get all menu items for a chef."""
    result = supabase.table("menu_items").select("*").eq("chef_id", chef_id).execute()
    return result.data or []


def search_chefs_by_menu_item(item_name: str) -> list:
    """Search chefs who have a specific menu item."""
    result = supabase.table("menu_items").select(
        "*, home_chefs(*)"
    ).ilike("item_name", f"%{item_name}%").execute()
    return result.data or []


# ============================================
# CUSTOMER REQUESTS
# ============================================

def create_customer_request(request_data: dict) -> dict:
    """Create a new customer request."""
    result = supabase.table("customer_requests").insert(request_data).execute()
    return result.data[0] if result.data else {}


def get_customer_request(request_id: str) -> dict | None:
    """Get customer request by ID."""
    result = supabase.table("customer_requests").select("*").eq("id", request_id).execute()
    return result.data[0] if result.data else None


def update_customer_request(request_id: str, updates: dict) -> dict:
    """Update customer request."""
    result = supabase.table("customer_requests").update(updates).eq("id", request_id).execute()
    return result.data[0] if result.data else {}


# ============================================
# CHEF MATCHES
# ============================================

def create_chef_matches(matches: list[dict]) -> list:
    """Insert chef match records."""
    if matches:
        result = supabase.table("chef_matches").insert(matches).execute()
        return result.data or []
    return []


def get_matches_for_request(request_id: str) -> list:
    """Get all chef matches for a request."""
    result = supabase.table("chef_matches").select(
        "*, home_chefs(*)"
    ).eq("request_id", request_id).order("match_score", desc=True).execute()
    return result.data or []


def update_chef_match(match_id: str, updates: dict) -> dict:
    """Update a chef match status."""
    result = supabase.table("chef_matches").update(updates).eq("id", match_id).execute()
    return result.data[0] if result.data else {}


def update_chef_match_by_request_and_chef(request_id: str, chef_id: str, updates: dict) -> dict:
    """Update match by request and chef."""
    result = supabase.table("chef_matches").update(updates).eq(
        "request_id", request_id
    ).eq("chef_id", chef_id).execute()
    return result.data[0] if result.data else {}


# ============================================
# BOOKINGS
# ============================================

def create_booking(booking_data: dict) -> dict:
    """Create a new booking."""
    result = supabase.table("bookings").insert(booking_data).execute()
    return result.data[0] if result.data else {}


def get_booking(booking_id: str) -> dict | None:
    """Get booking by ID."""
    result = supabase.table("bookings").select(
        "*, home_chefs(*), customer_requests(*)"
    ).eq("id", booking_id).execute()
    return result.data[0] if result.data else None


def get_bookings_for_request(request_id: str) -> list:
    """Get all bookings for a request."""
    result = supabase.table("bookings").select(
        "*, home_chefs(*)"
    ).eq("request_id", request_id).execute()
    return result.data or []


def get_pending_booking_for_chef(chef_id: str) -> dict | None:
    """Get the most recent pending booking for a chef."""
    result = supabase.table("bookings").select(
        "*, customer_requests(*)"
    ).eq("chef_id", chef_id).eq("status", "pending").order(
        "created_at", desc=True
    ).limit(1).execute()
    return result.data[0] if result.data else None


def update_booking(booking_id: str, updates: dict) -> dict:
    """Update booking."""
    result = supabase.table("bookings").update(updates).eq("id", booking_id).execute()
    return result.data[0] if result.data else {}


# ============================================
# WHATSAPP LOGS
# ============================================

def create_whatsapp_log(log_data: dict) -> dict:
    """Log a WhatsApp message."""
    result = supabase.table("whatsapp_logs").insert(log_data).execute()
    return result.data[0] if result.data else {}


def get_whatsapp_logs_for_booking(booking_id: str) -> list:
    """Get WhatsApp logs for a booking."""
    result = supabase.table("whatsapp_logs").select("*").eq("booking_id", booking_id).execute()
    return result.data or []


# ============================================
# RATINGS
# ============================================

def create_rating(rating_data: dict) -> dict:
    """Create a rating."""
    result = supabase.table("ratings").insert(rating_data).execute()
    return result.data[0] if result.data else {}


def get_ratings_for_chef(chef_id: str) -> list:
    """Get all ratings for a chef."""
    result = supabase.table("ratings").select("*").eq("chef_id", chef_id).execute()
    return result.data or []


def update_chef_rating(chef_id: str):
    """Recalculate and update chef's average rating."""
    ratings = get_ratings_for_chef(chef_id)
    if ratings:
        avg = sum(r["rating_score"] for r in ratings) / len(ratings)
        update_chef(chef_id, {
            "average_rating": round(avg, 1),
            "rating_count": len(ratings)
        })


# ============================================
# AGENT LOGS
# ============================================

def create_agent_log(log_data: dict) -> dict:
    """Log an agent action."""
    # Convert non-serializable types
    clean_data = {}
    for key, value in log_data.items():
        if isinstance(value, (dict, list)):
            clean_data[key] = value
        else:
            clean_data[key] = value
    result = supabase.table("agent_logs").insert(clean_data).execute()
    return result.data[0] if result.data else {}


def get_agent_logs(request_id: str) -> list:
    """Get agent logs for a request."""
    result = supabase.table("agent_logs").select("*").eq(
        "request_id", request_id
    ).order("created_at").execute()
    return result.data or []


# ============================================
# PROVIDER INBOX
# ============================================

def get_pending_bookings_for_chef_phone(phone: str) -> list:
    """Get all pending bookings for a chef by phone number.
    Returns bookings joined with customer_requests data."""
    # First find the chef
    chef = get_chef_by_phone(phone)
    if not chef:
        return []
    
    result = supabase.table("bookings").select(
        "*, customer_requests(*), home_chefs(*)"
    ).eq("chef_id", chef["id"]).eq("status", "pending").order(
        "created_at", desc=True
    ).execute()
    return result.data or []


def get_all_bookings_for_chef_phone(phone: str) -> list:
    """Get all bookings for a chef by phone number."""
    chef = get_chef_by_phone(phone)
    if not chef:
        return []
    
    result = supabase.table("bookings").select(
        "*, customer_requests(*), home_chefs(*)"
    ).eq("chef_id", chef["id"]).order(
        "created_at", desc=True
    ).execute()
    return result.data or []


def get_next_pending_booking_for_request(request_id: str, exclude_chef_id: str) -> dict | None:
    """Get the next pending booking for a request, excluding a specific chef.
    Used when a chef says NAHI to try the next selected chef."""
    result = supabase.table("bookings").select(
        "*, home_chefs(*), customer_requests(*)"
    ).eq("request_id", request_id).eq(
        "status", "pending"
    ).neq("chef_id", exclude_chef_id).order(
        "created_at"
    ).limit(1).execute()
    return result.data[0] if result.data else None

