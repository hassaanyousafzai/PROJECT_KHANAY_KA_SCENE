# Deployment Guide — Google Cloud Run

## Prerequisites

- Google Cloud SDK (`gcloud`) installed
- Docker installed
- Google Cloud project with billing enabled
- Cloud Run API enabled

## Step 1: Set Up Environment

```bash
# Login to Google Cloud
gcloud auth login

# Set project
gcloud config set project YOUR_PROJECT_ID

# Enable required APIs
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com
```

## Step 2: Configure Environment Variables

Create `.env` in the `backend/` directory:

```env
GEMINI_API_KEY=your_gemini_api_key
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
TWILIO_ACCOUNT_SID=your_twilio_account_sid
TWILIO_AUTH_TOKEN=your_twilio_auth_token
TWILIO_WHATSAPP_FROM=whatsapp:+14155238886
BACKEND_BASE_URL=https://your-cloud-run-url
```

## Step 3: Build & Deploy

```bash
cd backend

# Build the container
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/khanay-ka-scene

# Deploy to Cloud Run
gcloud run deploy khanay-ka-scene \
  --image gcr.io/YOUR_PROJECT_ID/khanay-ka-scene \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars "GEMINI_API_KEY=xxx,SUPABASE_URL=xxx,SUPABASE_SERVICE_ROLE_KEY=xxx,TWILIO_ACCOUNT_SID=xxx,TWILIO_AUTH_TOKEN=xxx,TWILIO_WHATSAPP_FROM=whatsapp:+14155238886"
```

## Step 4: Get the URL

After deployment, Cloud Run gives you a URL like:
```
https://khanay-ka-scene-xxxxx-uc.a.run.app
```

## Step 5: Update Flutter Config

Update `mobile/lib/config.dart`:
```dart
static const String backendBaseUrl = 'https://khanay-ka-scene-xxxxx-uc.a.run.app';
```

## Step 6: Set Twilio Webhook

In Twilio Console → Messaging → WhatsApp Sandbox Settings:
- Set webhook URL to: `https://khanay-ka-scene-xxxxx-uc.a.run.app/api/whatsapp/webhook`
- Method: POST

## Step 7: Verify

```bash
curl https://khanay-ka-scene-xxxxx-uc.a.run.app/api/health
# Should return: {"status":"ok","project":"PROJECT KHANAY KA SCENE"}
```

## Local Development

```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

For mobile:
```bash
cd mobile
flutter pub get
flutter run
```

Use ngrok for local Twilio webhook testing:
```bash
ngrok http 8000
# Set Twilio webhook to ngrok URL
```
