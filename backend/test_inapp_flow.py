import requests
import json
import time

BASE_URL = "http://localhost:8000"

def print_separator(title):
    print("\n" + "="*60)
    print(f" {title} ")
    print("="*60)

def test_inapp_flow():
    # 1. Health Check
    print_separator("1. Checking Server Health")
    try:
        response = requests.get(f"{BASE_URL}/api/health")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
    except Exception as e:
        print(f"Error connecting to server: {e}")
        print("Please ensure your FastAPI backend is running.")
        return

    # 2. Register Home Chef 1 (Sara)
    print_separator("2. Onboarding Chef 1: Sara's Kitchen")
    chef_payload_1 = {
        "phone": "+923001234567",
        "message": "Assalamualaikum, mera naam Sara hai. Main Gulberg Islamabad mein homemade food banati hoon. One-time meals mein biryani 450 ki hai, chicken karahi 800 ki hai. Delivery available hai."
    }
    try:
        response = requests.post(f"{BASE_URL}/api/chef/register", json=chef_payload_1)
        print(f"Status Code: {response.status_code}")
        result_1 = response.json()
        print(f"Response Status: {result_1.get('status')}")
        print(f"Chef ID: {result_1.get('chef_profile', {}).get('id')}")
    except Exception as e:
        print(f"Error onboarding chef 1: {e}")

    # 3. Register Home Chef 2 (Amna)
    print_separator("3. Onboarding Chef 2: Amna's Delights")
    chef_payload_2 = {
        "phone": "+923002345678",
        "message": "Hi, I am Amna from Gulberg Islamabad. I provide premium healthy homemade food. Biryani is 500, Sabzi Roti 250. Delivery available."
    }
    try:
        response = requests.post(f"{BASE_URL}/api/chef/register", json=chef_payload_2)
        print(f"Status Code: {response.status_code}")
        result_2 = response.json()
        print(f"Response Status: {result_2.get('status')}")
        print(f"Chef ID: {result_2.get('chef_profile', {}).get('id')}")
    except Exception as e:
        print(f"Error onboarding chef 2: {e}")

    # 4. Customer Search Query (Hassaan looking for Biryani in Gulberg)
    print_separator("4. Searching Homemade Food (Customer Request)")
    customer_payload = {
        "customer_name": "Hassaan",
        "customer_phone": "+923009999999",
        "message": "Aaj raat biryani chahiye Gulberg mein"
    }
    try:
        response = requests.post(f"{BASE_URL}/api/customer/request", json=customer_payload)
        print(f"Status Code: {response.status_code}")
        search_result = response.json()
        
        request_id = search_result.get("request", {}).get("id")
        matches = search_result.get("matches", [])
        
        print(f"\nRequest ID: {request_id}")
        print("\nExtracted Intent:")
        print(json.dumps(search_result.get("intent"), indent=2))
        
        print(f"\nFound {len(matches)} Home Chef Matches:")
        for idx, match in enumerate(matches, 1):
            chef_name = match.get("chef_name") or match.get("home_chefs", {}).get("name") or "Unknown Chef"
            chef_phone = match.get("phone") or match.get("home_chefs", {}).get("phone") or "Unknown Phone"
            chef_id = match.get("chef_id")
            print(f"  [{idx}] {chef_name} (Phone: {chef_phone}, ID: {chef_id})")
            print(f"      Score: {match.get('match_score')}%")
            print(f"      Reason: {match.get('match_reason')}")
    except Exception as e:
        print(f"Error during customer request: {e}")
        request_id = None
        matches = []

    if not request_id or not matches:
        print("\nUnable to proceed. Check if Supabase and Groq keys are configured.")
        return

    # Extract top two chefs
    chef_ids = [m.get("chef_id") for m in matches[:2]]
    chef_phones = [m.get("phone") or m.get("home_chefs", {}).get("phone") for m in matches[:2]]
    chef_names = [m.get("chef_name") or m.get("home_chefs", {}).get("name") for m in matches[:2]]

    # 5. Dispatch Booking Request to selected chefs
    print_separator("5. Dispatching Multi-Chef Booking Orchestration")
    booking_payload = {
        "request_id": request_id,
        "chef_ids": chef_ids
    }
    print(f"Sending booking cascading requests to: {chef_names}")
    try:
        response = requests.post(f"{BASE_URL}/api/booking/create-bookings", json=booking_payload)
        print(f"Status Code: {response.status_code}")
        booking_result = response.json()
        print(json.dumps(booking_result, indent=2))
    except Exception as e:
        print(f"Error creating bookings: {e}")
        return

    # 6. Check Chef 1 Inbox
    print_separator(f"6. Checking Chef 1 ({chef_names[0]}) Inbox")
    try:
        response = requests.get(f"{BASE_URL}/api/provider/inbox", params={"phone": chef_phones[0]})
        print(f"Status Code: {response.status_code}")
        inbox_1 = response.json()
        print(f"Pending Bookings Count: {inbox_1.get('pending_count')}")
        pending_bookings = inbox_1.get("pending_bookings", [])
        if pending_bookings:
            print(f"Top Pending Booking ID: {pending_bookings[0]['id']}")
            booking_id_1 = pending_bookings[0]['id']
        else:
            print("No pending bookings found.")
            booking_id_1 = None
    except Exception as e:
        print(f"Error checking Chef 1 inbox: {e}")
        booking_id_1 = None

    if not booking_id_1:
        print("Cannot simulate chef response without booking.")
        return

    # 7. Simulate Chef 1 Decline (NAHI) and watch it cascade automatically to Chef 2
    print_separator(f"7. Chef 1 ({chef_names[0]}) Declines Booking (NAHI)")
    respond_payload_1 = {
        "booking_id": booking_id_1,
        "response": "NAHI"
    }
    try:
        response = requests.post(f"{BASE_URL}/api/provider/respond", json=respond_payload_1)
        print(f"Status Code: {response.status_code}")
        respond_result_1 = response.json()
        print(f"Response: {json.dumps(respond_result_1, indent=2)}")
        print("\nNotice how the Agentic Orchestrator automatically cascade-routes the order to the next chef!")
    except Exception as e:
        print(f"Error declining booking 1: {e}")

    # 8. Check Chef 2 Inbox
    print_separator(f"8. Checking Chef 2 ({chef_names[1]}) Inbox")
    try:
        response = requests.get(f"{BASE_URL}/api/provider/inbox", params={"phone": chef_phones[1]})
        print(f"Status Code: {response.status_code}")
        inbox_2 = response.json()
        print(f"Pending Bookings Count: {inbox_2.get('pending_count')}")
        pending_bookings_2 = inbox_2.get("pending_bookings", [])
        if pending_bookings_2:
            print(f"Top Pending Booking ID: {pending_bookings_2[0]['id']}")
            booking_id_2 = pending_bookings_2[0]['id']
        else:
            print("No pending bookings found for Chef 2.")
            booking_id_2 = None
    except Exception as e:
        print(f"Error checking Chef 2 inbox: {e}")
        booking_id_2 = None

    if not booking_id_2:
        return

    # 9. Simulate Chef 2 Acceptance (HAAN)
    print_separator(f"9. Chef 2 ({chef_names[1]}) Accepts Booking (HAAN)")
    respond_payload_2 = {
        "booking_id": booking_id_2,
        "response": "HAAN"
    }
    try:
        response = requests.post(f"{BASE_URL}/api/provider/respond", json=respond_payload_2)
        print(f"Status Code: {response.status_code}")
        respond_result_2 = response.json()
        print(f"Response: {json.dumps(respond_result_2, indent=2)}")
    except Exception as e:
        print(f"Error accepting booking 2: {e}")

    # 10. Check Request status
    print_separator("10. Verify Final Booking Status")
    try:
        response = requests.get(f"{BASE_URL}/api/booking/status/{request_id}")
        print(f"Status Code: {response.status_code}")
        print(json.dumps(response.json(), indent=2))
    except Exception as e:
        print(f"Error verifying final status: {e}")

if __name__ == "__main__":
    test_inapp_flow()
