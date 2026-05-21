"""
PROJECT KHANAY KA SCENE - Supabase Database Client
"""
from supabase import create_client, Client
from config import settings


def get_supabase_client() -> Client:
    """Get Supabase client with service role key (backend only)."""
    return create_client(settings.supabase_url, settings.supabase_service_role_key)


# Singleton client
supabase: Client = get_supabase_client()
