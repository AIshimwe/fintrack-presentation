# 🚀 Quick Email Setup - Get OTP Working in 5 Minutes!

## ⚡ Fastest Solution: Resend.com

### Step 1: Get Free API Key
1. Go to [resend.com](https://resend.com)
2. Click "Get Started" 
3. Sign up with your email
4. **No credit card required** - 100 free emails/day

### Step 2: Get Your API Key
1. After signing up, go to [resend.com/keys](https://resend.com/keys)
2. Click "Create API Key"
3. Copy the key (starts with `re_`)

### Step 3: Update Code
1. Open `Services/EmailService.swift`
2. Find this line:
   ```swift
   private let resendAPIKey = "YOUR_RESEND_API_KEY"
   ```
3. Replace `YOUR_RESEND_API_KEY` with your actual key:
   ```swift
   private let resendAPIKey = "re_1234567890abcdef..."
   ```

### Step 4: Test
1. Build and run the app
2. Sign up/login with any email
3. Check your email for the OTP code!

## 🎯 What This Gives You

- ✅ **Real emails** sent to your address
- ✅ **No setup complexity** 
- ✅ **100 free emails/day**
- ✅ **Professional email delivery**
- ✅ **Works immediately** after setup

## 🔧 Alternative: SendGrid

If Resend doesn't work:
1. Go to [sendgrid.com](https://sendgrid.com)
2. Sign up for free (100 emails/day)
3. Get API key from dashboard
4. Replace `YOUR_SENDGRID_API_KEY` in the code

## 🚫 Why Not Gmail API?

- ❌ **Complex OAuth setup** required
- ❌ **User consent** needed every time
- ❌ **Service account** won't work for Gmail
- ❌ **More setup steps** than alternatives

## 💡 Pro Tip

Resend.com is the fastest way to get emails working. Once you have the API key, the app will automatically send real OTP codes to your email address instead of just printing them to the console.

**Time to setup: ~5 minutes**
**Result: Real emails with OTP codes!**


