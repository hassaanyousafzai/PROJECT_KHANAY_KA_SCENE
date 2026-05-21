import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

REGIONS = [
    "ap-southeast-1", # Singapore
    "us-east-1",      # N. Virginia
    "eu-central-1",   # Frankfurt
    "ap-south-1",     # Mumbai
    "us-east-2",      # Ohio
    "us-west-1",      # N. California
    "us-west-2",      # Oregon
    "ca-central-1",   # Central Canada
    "sa-east-1",      # Sao Paulo
    "eu-west-1",      # Ireland
    "eu-west-2",      # London
    "eu-west-3",      # Paris
    "ap-northeast-1", # Tokyo
    "ap-northeast-2", # Seoul
    "ap-southeast-2", # Sydney
]

def try_connections():
    project_ref = "feycwfqqgsbgwcauyoaj"
    db_password = os.getenv("SUPABASE_DB_PASSWORD", "")
    
    if not db_password:
        print("❌ DB Password not found in environment!")
        return

    user = f"postgres.{project_ref}"
    print(f"Attempting to find the correct database pooler region for user: {user}...")

    success = False
    for region in REGIONS:
        host = f"aws-0-{region}.pooler.supabase.com"
        print(f"Trying region: {region} ({host})...")
        
        # Try both Session (5432) and Transaction (6543) ports
        for port in [5432, 6543]:
            conn_params = {
                "host": host,
                "database": "postgres",
                "user": user,
                "password": db_password,
                "port": port,
                "connect_timeout": 3
            }
            try:
                conn = psycopg2.connect(**conn_params)
                conn.autocommit = True
                cursor = conn.cursor()
                
                print(f"🎉 SUCCESSFUL CONNECTION using host={host}, port={port}!")
                print("Running 'ALTER TABLE bookings ADD COLUMN IF NOT EXISTS ai_message TEXT;'...")
                cursor.execute("ALTER TABLE bookings ADD COLUMN IF NOT EXISTS ai_message TEXT;")
                print("✅ Column 'ai_message' added successfully!")
                
                cursor.close()
                conn.close()
                success = True
                break
            except Exception as e:
                # Print simplified error
                err_msg = str(e).split('\n')[0]
                print(f"  Port {port} failed: {err_msg}")
                pass
        if success:
            break
            
    if not success:
        print("❌ Could not connect to any pooler host region. Please check if database is online or password is correct.")

if __name__ == "__main__":
    try_connections()
