import requests
import json
import time

BASE_URL = "http://localhost:8000"

def print_separator(title):
    print("\n" + "="*50)
    print(f" {title} ")
    print("="*50)

def test_flow():
    # 1. Health Check
    print_separator("1. Checking Server Health")
    try:
        response = requests.get(f"{BASE_URL}/api/health")
        print(f"Status Code: {response.status_code}")
        print(f"Response: {json.dumps(response.json(), indent=2)}")
    except Exception as e:
        print(f"Error connecting to server: {e}")
        print("Please ensure your FastAPI backend is running via: uvicorn main:app --reload")
        return

    # 2. Register a Home Chef
    print_separator("2. Registering Sara's Kitchen (Chef Onboarding)")
    chef_payload = {
        "phone": "+923001234567",
        "message": "Assalamualaikum, mera naam Sara hai. Main Gulberg Islamabad mein homemade food banati hoon. One-time meals mein biryani 450 ki hai, chicken karahi 800 ki hai. Delivery available hai."
    }
    print(f"Sending onboarding text: \"{chef_payload['message']}\"")
    
    try:
        response = requests.post(f"{BASE_URL}/api/chef/register", json=chef_payload)
        print(f"Status Code: {response.status_code}")
        result = response.json()
        print(f"Response Status: {result.get('status')}")
        print(f"Extracted Profile: {json.dumps(result.get('chef_profile'), indent=2)}")
        print(f"Extracted Menu: {json.dumps(result.get('menu_items'), indent=2)}")
        chef_id = result.get("chef_profile", {}).get("id")
    except Exception as e:
        print(f"Error registering chef: {e}")
        chef_id = None

    # 3. Register a Second Home Chef (for ranking demo)
    print_separator("3. Registering Amna's Delights (Second Chef)")
    chef_payload_2 = {
        "phone": "+923002345678",
        "message": "Hi, I am Amna from F-11 Islamabad. I provide healthy homemade food. Biryani is 500, Sabzi Roti 250. Monthly dinner plan 14000. I deliver within 5km."
    }
    print(f"Sending onboarding text: \"{chef_payload_2['message']}\"")
    
    try:
        response = requests.post(f"{BASE_URL}/api/chef/register", json=chef_payload_2)
        print(f"Status Code: {response.status_code}")
        result_2 = response.json()
        print(f"Response Status: {result_2.get('status')}")
    except Exception as e:
        print(f"Error registering second chef: {e}")

    # 4. Customer Request Search
    print_separator("4. Searching Homemade Food (Customer Request)")
    customer_payload = {
        "customer_name": "Hassaan",
        "customer_phone": "+923009999999",
        "message": "Aaj raat biryani chahiye Gulberg mein"
    }
    print(f"Customer message: \"{customer_payload['message']}\"")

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
            chef_location = match.get("location") or match.get("home_chefs", {}).get("location") or "Unknown Location"
            print(f"\n  [{idx}] {chef_name} ({chef_location})")
            print(f"      Match Score: {match.get('match_score')}%")
            print(f"      Reasoning: {match.get('match_reason')}")
            
    except Exception as e:
        print(f"Error during customer request: {e}")
        request_id = None
        matches = []

    if not request_id or not matches:
        print("\nUnable to proceed with booking. Please check if your Supabase schema is set up and Groq API keys are valid.")
        return

    # 5. Book and Send WhatsApp Simulation
    print_separator("5. Selecting Chef & Sending WhatsApp Notification")
    # Choose the highest ranked chef (first match)
    selected_chef = matches[0].get("chef_id")
    selected_name = matches[0].get("chef_name") or matches[0].get("home_chefs", {}).get("name") or "Unknown Chef"
    
    booking_payload = {
        "request_id": request_id,
        "chef_ids": [selected_chef]
    }
    print(f"Booking {selected_name} (ID: {selected_chef})...")
    
    try:
        response = requests.post(f"{BASE_URL}/api/booking/send-whatsapp", json=booking_payload)
        print(f"Status Code: {response.status_code}")
        booking_result = response.json()
        print(json.dumps(booking_result, indent=2))
        
        bookings = booking_result.get("results", [])
        if bookings:
            booking_id = bookings[0].get("booking_id")
            chef_phone = matches[0].get("phone") or matches[0].get("home_chefs", {}).get("phone")
            print(f"\nBooking Created! Booking ID: {booking_id}")
            print(f"Chef WhatsApp: {chef_phone}")
            
            # Format phone number for Twilio simulation (must have exactly one + prefix)
            twilio_phone = chef_phone
            if not twilio_phone.startswith("+"):
                twilio_phone = f"+{twilio_phone}"
            
            # 6. Simulate Chef Confirmation Webhook
            print_separator("6. Simulating Chef Reply 'HAAN' via WhatsApp Webhook")
            print(f"Simulating WhatsApp incoming from {twilio_phone} with reply 'HAAN'...")
            
            webhook_data = {
                "From": f"whatsapp:{twilio_phone}",
                "Body": "HAAN"
            }
            webhook_response = requests.post(f"{BASE_URL}/api/whatsapp/webhook", data=webhook_data)
            print(f"Status Code: {webhook_response.status_code}")
            print(f"Webhook Response: {json.dumps(webhook_response.json(), indent=2)}")
            
            # 7. Check final booking status
            print_separator("7. Checking Final Booking Status")
            status_response = requests.get(f"{BASE_URL}/api/booking/status/{request_id}")
            print(f"Status Code: {status_response.status_code}")
            print(f"Final Status: {json.dumps(status_response.json(), indent=2)}")
            
    except Exception as e:
        print(f"Error during booking or webhook simulation: {e}")

if __name__ == "__main__":
    test_flow()
