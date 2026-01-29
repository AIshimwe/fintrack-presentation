# Email Setup for FinTrack MFA

## Quick Setup (Choose One)

### Option 1: Gmail API (Most Gmail-like) ⭐
1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create a new project or select existing
3. Enable Gmail API
4. Create credentials (API key)
5. Replace `YOUR_GMAIL_API_KEY` in `Services/EmailService.swift`

### Option 2: Resend.com (Easiest)
1. Go to [resend.com](https://resend.com)
2. Sign up for free account (100 emails/day)
3. Verify your email domain or use their sandbox
4. Get your API key from dashboard
5. Replace `YOUR_RESEND_API_KEY` in `Services/EmailService.swift`

### Option 3: SendGrid
1. Go to [sendgrid.com](https://sendgrid.com)
2. Sign up for free account (100 emails/day)
3. Verify your sender email
4. Get your API key from dashboard
5. Replace `YOUR_SENDGRID_API_KEY` in `Services/EmailService.swift`

## Current Configuration

Your email service is configured to send from: **chriscorrina@gmail.com**

## What Happens Now

1. **Before Setup**: OTP codes only print to console (not sent to email)
2. **After Setup**: OTP codes will be sent to your actual email address
3. **Fallback**: If one service fails, it automatically tries the other

## Testing

1. Sign up or login with any email
2. Check your email for the OTP code
3. Enter the code in the MFA verification screen

## Troubleshooting

### If emails still don't arrive:
1. Check console logs for error messages
2. Verify API key is correct
3. Check spam/junk folder
4. Ensure your email domain is verified with the service

### Common Issues:
- **API key invalid**: Check the key format and permissions
- **Domain not verified**: Verify your email domain with the service
- **Rate limit exceeded**: Free tiers have daily limits

## Security Notes

- API keys are stored in the app (for demo purposes)
- In production, use environment variables or secure key storage
- Consider using your own backend server for email delivery

## Next Steps

1. Choose an email service (Resend recommended)
2. Get your API key
3. Replace the placeholder in the code
4. Test the MFA flow
5. Check your email for OTP codes

The app will automatically use the configured service to send real emails with verification codes!
