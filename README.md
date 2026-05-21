# PROJECT KHANAY KA SCENE 🍛
> **Homemade food, sorted. Built with Antigravity.**

**KHANAY KA SCENE** is a state-of-the-art **Agentic AI Service Orchestrator** designed for the informal Pakistani home food economy. Rather than building a generic restaurant discovery application, this platform uses an autonomous multi-agent pipeline to connect local customer needs with registered home chefs, tiffin services, and family kitchens in Pakistan.

Using low-latency **Groq AI Models** (Whisper Large, Llama 3.3, and Llama 3.1) alongside real-time **Supabase database sync**, the system understands natural Urdu/Roman Urdu voice/text queries, ranks candidate chefs, manages interactive provider booking dispatches, cascades rejections, and tracks delivery with an automated ticking countdown.

---

## 🎯 Value Proposition & Solution Design

Hostelites, students, and office workers seek clean, affordable, organic homemade food but have no centralized discovery mechanism. At the same time, thousands of talented home chefs operate home kitchens but are excluded from commercial food delivery platforms due to high fees or lack of technical onboarding.

**KHANAY KA SCENE** solves this with three core principles:
1. **AI-First Discovery Desk**: No complicated filter forms. Customers simply speak or type their requirement in Roman Urdu or English (e.g., *"Aaj raat Gulberg mein chicken biryani chahiye"*).
2. **Autonomous Multi-Chef Orchestration**: If a chef declines an order, the orchestrator detects the capacity drop and cascades the booking request to the next-highest-scoring chef in under 2 seconds.
3. **In-App SIMConfirmations**: Replaces complex, paid, and restricted WhatsApp/Twilio APIs with seamless simulated in-app Home Chef dashboards that write directly to the Supabase database.

---

## 🏗️ System Architecture

```
                 ┌────────────────────────────────┐
                 │       Flutter Mobile App       │
                 │   Custom Glassmorphic HSL UI   │
                 └───────────────┬────────────────┘
                                 │
                                 │ HTTP REST API
                                 ▼
                 ┌────────────────────────────────┐
                 │        FastAPI Backend         │
                 │    Python 3.11 / Uvicorn       │
                 └───────────────┬────────────────┘
                                 │
         ┌───────────────────────┼────────────────────────┐
         ▼                       ▼                        ▼
┌─────────────────┐     ┌─────────────────┐     ┌──────────────────┐
│    Groq API     │     │    Supabase     │     │   Antigravity    │
│  Llama & Whisper│     │   PostgreSQL    │     │   Trace Logs     │
└─────────────────┘     └─────────────────┘     └──────────────────┘
```

### Technology Stack
* **Mobile Client**: Flutter (Dart) — Dark-neon themed glassmorphic UI, Speech-to-Text integration.
* **Backend API Server**: FastAPI (Python) — Multi-agent routing logic.
* **LLM Reasoning & Voice**: **Groq API**
  * **Voice Transcription**: `whisper-large-v3-turbo` (Urdu/English recognition)
  * **Primary Reasoning Agent**: `llama-3.3-70b-versatile` (Intent structuring, location extraction, message tailoring)
  * **Logistics Validation**: `llama-3.1-8b-instant` (Fast fallback operations and scoring check)
* **Database & Synchronization**: **Supabase (PostgreSQL)** — Real-time booking data, chef availability, customer queries, and agent logs.

---

## 🤖 The Multi-Agent Reasoning Pipeline

When a customer submits their food requirements, the orchestrator activates **8 distinct, autonomous AI agents** acting in sequence:

```
[Customer Input] ──► Agent 1: Speech & Parse
                        │
                        ▼
                     Agent 2: Intent Extractor
                        │
                        ▼
                     Agent 3: Location Matchmaker
                        │
                        ▼
                     Agent 4: Logistic Ranker
                        │
                        ▼
                     Agent 5: Backup Cascader & Dispatcher
                        │
                        ▼
                     Agent 6: Simconfirm Provider Inbox
                        │
                        ▼
                     Agent 7: Synchronized Ticking Delivery
                        │
                        ▼
                     Agent 8: Database Auto-Completion
```

### Detailed Agent Responsibilities:
1. **Voice Parse Agent (`whisper-large-v3-turbo`)**: Takes raw customer speech in Roman Urdu or English and transcribes it instantly with high dialect accuracy.
2. **Intent Extraction Agent (`llama-3.3-70b-versatile`)**: Reads the transcript and normalizes it into a structured JSON payload: `request_type`, `meal`, `location`, `date`, `time`, `budget`, `preferences`, and `delivery_preferred`.
3. **Location Boundary Matchmaker**: Queries Supabase to fetch Home Chefs who service the requested coordinates and neighborhood boundaries.
4. **Logistic Ranking & Scoring Agent**: Evaluates matching candidates against a weighted scoring formula:
   * *One-time meals*: Menu match (35%) | Plan type (20%) | Proximity (15%) | Availability (15%) | Rating (10%) | Price (5%).
   * *Monthly plans*: Plan type (25%) | Budget alignment (25%) | Proximity (20%) | Preferences (15%) | Rating (10%) | Capacity (5%).
5. **Dynamic Booking Cascading Agent**: Takes the top-ranked chefs, drafts a customized, polite Roman Urdu offering message (e.g., *"Hassaan ko aaj raat Gulberg mein biryani chahiye, kya aap taiyar hain?"*), and inserts booking records in the Supabase database.
6. **Provider Confirmation Agent**: Handles accepting (`HAAN`) or declining (`NAHI`) inputs from the Chef Inbox. If rejected, it automatically cascades the request down to the backup matching chef instantly.
7. **Synchronized Delivery Tracking Agent**: Triggers a ticking 5-minute timer calculated from the server's `confirmed_at` timestamp. Ticking is synchronized in lockstep on both the Home Screen order card and the Confirmation Screen.
8. **Auto-Completion & Rating Agent**: Automatically makes a database REST query to finalize the status to `'completed'` upon countdown zero, and prompts the user for a rating.

---

## 📱 Interactive High-Fidelity Delivery & Status Flow

### 1. In-App Provider Respond & Auto-Redirection
* Replaces restricted WhatsApp business accounts with an interactive on-device chef login.
* The simulated chef opens their inbox, views the tailored Urdu message, and taps **HAAN (Accept)** or **NAHI (Decline)**.
* Tapping either instantly writes status updates to Supabase, pops all screens back to the Home Screen (`WelcomeScreen`), and displays a premium SnackBar toast outlining the active transition.

### 2. Live Estimations & Double-Screen Sync
* If a booking is accepted, a glassmorphic **"My Active Orders & Updates"** section appears at the top of the Home Screen.
* The order shows a ticking 5-minute timer (`05:00`). Tapping the card opens the detailed **Confirmation Screen**, showing the same timer ticking down in perfect sync.

### 3. Automated Database Completion
* When the countdown hits `00:00`, the client automatically dispatches a secure request to `/api/booking/complete`.
* The FastAPI backend marks the status as `'completed'` in Supabase and registers an `'Order Completion Agent'` log event.
* The UI seamlessly updates to show a celebratory green banner: **🎉 Order Completed & Received!**

### 4. ⚡ FAST FORWARD Demo Mode
* To avoid waiting for 5 minutes during hackathon judging, both screens feature a glowing **"FAST FORWARD"** button.
* Tapping it cuts the remaining time immediately to **5 seconds**, so judges can verify E2E live database updates and completion transitions in a couple of seconds!

---

## 🚀 API Endpoint Documentation

| Method | Endpoint | Purpose | Payload Schema |
| :--- | :--- | :--- | :--- |
| **POST** | `/api/chef/register` | Register a new chef profile | `{"phone": "+92300...", "message": "Urdu menu..."}` |
| **POST** | `/api/customer/request` | Parse food request & structured intent | `{"customer_name": "Hassaan", "message": "..."}` |
| **POST** | `/api/booking/create-bookings` | Dispatch booking offers to selected chefs | `{"request_id": "uuid", "chef_ids": ["uuid"]}` |
| **GET** | `/api/booking/status/{request_id}` | Retrieve real-time booking statuses | *Path Parameter: request_id* |
| **POST** | `/api/booking/complete` | Finalize booking as completed in database | `{"booking_id": "uuid"}` |
| **GET** | `/api/provider/inbox` | Fetch simulated chef pending bookings | *Query Parameter: phone* |
| **POST** | `/api/provider/respond` | Handle HAAN/NAHI response from chef | `{"booking_id": "uuid", "response": "HAAN"}` |
| **GET** | `/api/logs/{request_id}` | Fetch agentic reasoning audit traces | *Path Parameter: request_id* |
| **GET** | `/api/health` | Backend status verification | *None* |

---

## 📁 Project Structure

```
PROJECT_KHANAY_KA_SCENE/
├── backend/                  # FastAPI Backend API Server
│   ├── agents/               # 8 AI Agents (Intent, Booking, Follow-Up)
│   ├── routers/              # Modular Router (Provider, Booking, Customer)
│   ├── services/             # Supabase & Groq Integrations
│   └── main.py               # Application Entrypoint
├── mobile/                   # Flutter Mobile Client
│   ├── lib/
│   │   ├── screens/          # App UI (Welcome, Inbox, Confirmation, Logs)
│   │   ├── services/         # API HTTP Client
│   │   ├── theme.dart        # Premium Dark-Neon Glassmorphic System
│   │   └── main.dart         # Client Entrypoint & Routing Table
│   └── pubspec.yaml          # Flutter dependencies
├── database/                 # Database structure
│   └── schema.sql            # Supabase Postgres schema definition
├── project_overview.txt      # Text-based submission overview
└── README.md                 # This documentation portal
```

---

## ⚡ Quick Start

### 1. Backend Server Setup
```bash
cd backend
cp .env.example .env
# Set your GROQ_API_KEY, SUPABASE_URL, and SUPABASE_SERVICE_ROLE_KEY

python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

### 2. Flutter Mobile Setup
```bash
cd mobile
flutter pub get
# Update mobile/lib/config.dart with your backend host IP
flutter run -d chrome --web-port 3000
```

### 3. Automated Flow Verification
You can verify the entire multi-agent cascading backend routing and state changes by running our custom E2E integration test trace:
```bash
source backend/venv/bin/activate
python3 backend/test_inapp_flow.py
```
This test logs chef registrations, intent extractions, rejections, auto-routing backups, and final acceptances across your active Supabase endpoints!

---

## 👥 The Team
Built for **AISeekho Hackathon 2025** using **Antigravity AI (Google DeepMind)**. 

*Homemade food, sorted.*
