# Twilio WhatsApp Sandbox Setup Guide

## Why Twilio Sandbox?

Meta WhatsApp Cloud API requires business setup and approval. Twilio Sandbox allows **instant WhatsApp testing** without any business account.

## Step 1: Create Twilio Account

1. Go to [twilio.com](https://www.twilio.com)
2. Create a free account
3. Verify your phone number

## Step 2: Get API Credentials

Go to **Console Dashboard**:

- **Account SID** → `TWILIO_ACCOUNT_SID`
- **Auth Token** → `TWILIO_AUTH_TOKEN`

## Step 3: Activate WhatsApp Sandbox

1. Go to **Messaging → Try it out → Send a WhatsApp message**
2. Or navigate to: `console.twilio.com/us1/develop/sms/try-it-out/whatsapp-learn`
3. You'll see a sandbox join code like: `join purple-fox`

## Step 4: Join Sandbox (Each Test Number)

**Every phone number that needs to receive WhatsApp messages must join the sandbox first.**

Each demo home chef phone should:
1. Open WhatsApp
2. Send a message to the Twilio sandbox number (usually `+1 415 523 8886`)
3. Send: `join purple-fox` (or whatever your join code is)
4. Wait for confirmation message

## Step 5: Set Webhook URL

In **Twilio Console → Messaging → WhatsApp Sandbox Settings**:

- **When a message comes in:** `https://YOUR_BACKEND_URL/api/whatsapp/webhook`
- **HTTP Method:** POST

For local development, use **ngrok**:
```bash
ngrok http 8000
# Use the ngrok URL as your webhook
```

## Step 6: Update Backend .env

```env
TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxx
TWILIO_AUTH_TOKEN=your_auth_token
TWILIO_WHATSAPP_FROM=whatsapp:+14155238886
```

## Important Notes

### Twilio Form Data Format
Twilio sends webhook data as **form-data**, not JSON. Our FastAPI webhook handles this:
```python
form = await request.form()
from_number = form.get("From")  # whatsapp:+923001234567
body = form.get("Body")          # HAAN or NAHI
```

### Sandbox Limitations
- Only sandbox-joined numbers can receive messages
- Messages may have sandbox branding
- Rate limits apply on free tier
- Sandbox expires after 72 hours of inactivity (rejoin if needed)

### Testing Responses
To test chef responses:
1. Send WhatsApp message to a joined phone
2. Chef replies to the sandbox number with `HAAN` or `NAHI`
3. Twilio forwards the reply to your webhook
4. Backend processes and updates booking

### Response Keywords
The system accepts these responses:
- **Accept:** HAAN, haan, yes, ji, available, ha, ok, han, jee
- **Reject:** NAHI, nahi, no, not available, nhi, na, sorry
