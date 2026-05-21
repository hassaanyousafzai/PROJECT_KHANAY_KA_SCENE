# Demo Script — PROJECT KHANAY KA SCENE 🍛

## Pre-Demo Setup (Do Before Recording)

### 1. Start Backend
```bash
cd backend && uvicorn main:app --reload --port 8000
```

### 2. Start Flutter App
```bash
cd mobile && flutter run
```

### 3. Verify Health
```bash
curl http://localhost:8000/api/health
```

### 4. Ensure Twilio Sandbox Numbers Joined
Each demo phone must have sent the sandbox join code to the Twilio sandbox number.

---

## Demo Flow (5-7 Minutes)

### Scene 1: Introduction (30 sec)
> "This is PROJECT KHANAY KA SCENE — an AI Home Food Companion for Pakistan. It connects customers with home chefs using agentic AI orchestration."

**Show:** Welcome screen on phone

---

### Scene 2: Home Chef Registration (1 min)

> "First, we register home chefs. No seed data — everything comes through onboarding."

**Action:** Tap "Register as Home Chef"

**Enter phone:** `+923001234567`

**Enter message:**
```
Assalamualaikum, mera naam Sara hai. Main Gulberg Islamabad mein homemade food banati hoon. One-time meals mein biryani 450 ki hai, daal chawal 300 ka hai, chicken karahi 800 ki hai. Monthly dinner plan bhi available hai 15000 per month. Delivery available hai.
```

**Tap:** Register Chef

> "The AI extracted her name, location, menu items with prices, monthly plan price, delivery info — all from natural language in Roman Urdu."

**Show:** Success response with extracted profile

**Repeat with 2nd chef:**
- Phone: `+923002345678`
- Message: `Hi, I am Amna from F-11 Islamabad. I provide healthy homemade food. Biryani is 500, Sabzi Roti 250, Pulao 400. Monthly dinner plan 14000. I deliver within 5km.`

---

### Scene 3: Customer Request (1 min)

> "Now a customer searches for food."

**Action:** Go back → Tap "Find Homemade Food"

**Enter name:** `Hassaan`

**Enter message:**
```
Aaj raat biryani chahiye Gulberg mein
```

**Tap:** Find Home Chefs

> "The AI understood: one-time meal, Biryani, tonight, Gulberg. It searched the database and ranked chefs."

**Show:** Matches screen with ranked results

> "Notice the AI reasoning for each match — menu match, location, availability, rating."

---

### Scene 4: Selection & WhatsApp (1 min)

> "Customer selects a chef and we send a WhatsApp message through Twilio."

**Action:** Tap on Sara's Kitchen (select)

**Tap:** "Send WhatsApp to 1 chef(s)"

> "A WhatsApp availability message was sent to Sara's phone via Twilio Sandbox. It includes the meal, price, date, and location."

**Show:** Booking status screen with WhatsApp log

---

### Scene 5: Chef Response (1 min)

> "Sara receives the WhatsApp message on her phone."

**Show:** WhatsApp message on chef's phone (if possible)

> "Sara replies HAAN."

**Show the status refresh:**

**Tap:** Refresh button

> "The system received the webhook, updated the booking to CONFIRMED, and revealed the chef's contact."

**Tap:** View (confirmed booking)

**Show:** Confirmation screen with chef contact and before/after state

---

### Scene 6: Rating (30 sec)

**Tap:** Rate Your Experience

**Select:** 5 stars

**Enter review:** "Biryani was amazing, fresh and less oily"

**Tap:** Submit Rating

> "The rating is saved and the chef's average is updated for future matching."

---

### Scene 7: Agent Logs (30 sec)

> "Let's see the complete agent trace."

**Navigate back to matches → Tap analytics icon**

> "Every step is logged: text understanding, intent extraction, matching decisions, WhatsApp actions, webhook processing, follow-up generation."

**Show:** Agent logs screen with expanded entries

---

### Scene 8: Monthly Plan (Optional, 1 min)

> "Let's also show a monthly plan request."

**New request:**
```
Monthly dinner plan chahiye under 15000 Islamabad mein. Healthy homemade food.
```

> "The AI detected this as a monthly plan request, matched chefs offering monthly plans within budget."

---

### Closing (30 sec)

> "PROJECT KHANAY KA SCENE demonstrates:
> - Agentic AI orchestration with 8 agents
> - Multi-language NLU (Urdu, Roman Urdu, English)
> - Real Supabase data from onboarding
> - Real WhatsApp via Twilio Sandbox
> - Complete agent trace visibility
> - Pakistan-specific impact"

---

## Backup Demo (API Only)

If Flutter has issues, demo via curl:

```bash
# Register chef
curl -X POST http://localhost:8000/api/chef/register \
  -H "Content-Type: application/json" \
  -d '{"phone": "+923001234567", "message": "Mera naam Sara hai, Gulberg Islamabad mein biryani 450, daal chawal 300 banati hoon. Monthly plan 15000."}'

# Customer request
curl -X POST http://localhost:8000/api/customer/request \
  -H "Content-Type: application/json" \
  -d '{"customer_name": "Hassaan", "customer_phone": "+923009999999", "message": "Aaj raat biryani chahiye Gulberg mein"}'

# Select and send WhatsApp
curl -X POST http://localhost:8000/api/booking/send-whatsapp \
  -H "Content-Type: application/json" \
  -d '{"request_id": "REQUEST_UUID", "chef_ids": ["CHEF_UUID"]}'

# Simulate webhook
curl -X POST http://localhost:8000/api/whatsapp/webhook \
  -d "From=whatsapp:+923001234567&Body=HAAN"
```
