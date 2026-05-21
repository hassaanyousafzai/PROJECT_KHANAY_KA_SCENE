import os
import re
import sys
import psycopg2
from dotenv import load_dotenv

# Load env variables from .env
load_dotenv()

def extract_project_ref(url):
    """Extract Supabase project reference from URL."""
    match = re.search(r"https://(.*?)\.supabase\.co", url)
    if match:
        return match.group(1)
    return None

def setup_database():
    print("=" * 60)
    print(" PROJECT KHANAY KA SCENE — Supabase Database Setup ")
    print("=" * 60)
    
    supabase_url = os.getenv("SUPABASE_URL", "")
    if not supabase_url:
        print("❌ Error: SUPABASE_URL not found in backend/.env")
        sys.exit(1)
        
    project_ref = extract_project_ref(supabase_url)
    if not project_ref:
        print(f"❌ Error: Could not extract project reference from URL: {supabase_url}")
        sys.exit(1)
        
    print(f"Detected Supabase Project Reference: {project_ref}")
    
    # Get database password from env or ask user
    db_password = os.getenv("SUPABASE_DB_PASSWORD", "")
    if not db_password:
        print("\nPlease enter your Supabase Database Password (the one you set when creating the project):")
        db_password = input("Password: ").strip()
        
    if not db_password:
        print("❌ Error: Database password is required.")
        sys.exit(1)
        
    # Read the schema file
    schema_path = "../database/schema.sql"
    if not os.path.exists(schema_path):
        schema_path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "database", "schema.sql"))
        
    if not os.path.exists(schema_path):
        print(f"❌ Error: schema.sql not found at {schema_path}")
        sys.exit(1)
        
    print(f"Reading schema SQL from {schema_path}...")
    with open(schema_path, "r") as f:
        schema_sql = f.read()
        
    # Connection details
    conn_params = {
        "host": f"db.{project_ref}.supabase.co",
        "database": "postgres",
        "user": "postgres",
        "password": db_password,
        "port": 5432
    }
    
    print("\nConnecting to Supabase PostgreSQL Database...")
    conn = None
    try:
        conn = psycopg2.connect(**conn_params)
        conn.autocommit = True
        cursor = conn.cursor()
        
        print("Successfully connected!")
        print("Executing SQL schema...")
        
        # Execute the schema
        cursor.execute(schema_sql)
        print("✅ Schema created successfully!")
        
        # Apply RLS disable commands for Hackathon MVP speed
        print("Disabling RLS on all tables for Hackathon MVP speed...")
        rls_disable_sql = """
        ALTER TABLE home_chefs DISABLE ROW LEVEL SECURITY;
        ALTER TABLE menu_items DISABLE ROW LEVEL SECURITY;
        ALTER TABLE customer_requests DISABLE ROW LEVEL SECURITY;
        ALTER TABLE chef_matches DISABLE ROW LEVEL SECURITY;
        ALTER TABLE bookings DISABLE ROW LEVEL SECURITY;
        ALTER TABLE whatsapp_logs DISABLE ROW LEVEL SECURITY;
        ALTER TABLE ratings DISABLE ROW LEVEL SECURITY;
        ALTER TABLE agent_logs DISABLE ROW LEVEL SECURITY;
        """
        cursor.execute(rls_disable_sql)
        print("✅ Row Level Security (RLS) disabled successfully!")
        
        print("\n" + "=" * 60)
        print(" 🎉 DATABASE SETUP COMPLETE! ")
        print(" All tables are created and ready for Project Khanay Ka Scene!")
        print("=" * 60)
        
        cursor.close()
        
    except Exception as e:
        print(f"\n❌ Error connecting to database or executing SQL:")
        print(str(e))
        print("\nPlease make sure:")
        print("1. Your database password is correct.")
        print("2. Your Supabase project is active.")
        print("3. You allow external connections (if your network blocks port 5432).")
        sys.exit(1)
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    setup_database()
