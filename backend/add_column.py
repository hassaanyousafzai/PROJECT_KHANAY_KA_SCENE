import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

def add_column():
    supabase_url = os.getenv("SUPABASE_URL", "")
    project_ref = "feycwfqqgsbgwcauyoaj" # from URL
    db_password = os.getenv("SUPABASE_DB_PASSWORD", "")
    
    conn_params = {
        "host": f"db.{project_ref}.supabase.co",
        "database": "postgres",
        "user": "postgres",
        "password": db_password,
        "port": 5432
    }
    
    print("Connecting to Supabase PostgreSQL Database...")
    conn = None
    try:
        conn = psycopg2.connect(**conn_params)
        conn.autocommit = True
        cursor = conn.cursor()
        
        print("Connected! Adding 'ai_message' column to 'bookings' table...")
        cursor.execute("ALTER TABLE bookings ADD COLUMN IF NOT EXISTS ai_message TEXT;")
        print("✅ Column 'ai_message' added successfully!")
        
        cursor.close()
    except Exception as e:
        print(f"❌ Error adding column: {e}")
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    add_column()
