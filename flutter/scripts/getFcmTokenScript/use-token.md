# FCM Token Script - Usage Guide

This script generates a Firebase Cloud Messaging (FCM) access token for testing push notifications.

## Setup

### 1. Get Service Account Key from Firebase

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `luieraanbiedingen-app`
3. Click the gear icon ⚙️ **Project settings**
4. Navigate to the **Service accounts** tab
5. Click **Generate new private key**
6. Save the downloaded JSON file

### 2. Place Service Account Key

- Move the downloaded JSON file to this folder: `/scripts/getFcmTokenScript/`
- Rename it to: `serviceAccountKey.json`

### 3. Install Dependencies

```bash
cd scripts/getFcmTokenScript
npm install
```

### 4. Configure APNs Authentication Key (iOS only)

For iOS push notifications to work, you need to configure Apple Push Notification service (APNs) credentials in Firebase:

1. **Create APNs Authentication Key in Apple Developer Portal:**
   - Go to [Apple Developer - Keys](https://developer.apple.com/account/resources/authkeys/list)
   - Click the "+" button to create a new key
   - Give it a name (e.g., "FCM Push Notifications")
   - Enable **Apple Push Notifications service (APNs)**
   - Click "Continue" and then "Register"
   - Download the `.p8` file (you can only download this once!)
   - Note the **Key ID** shown on the page
   - Find your **Team ID** at [Apple Developer Account](https://developer.apple.com/account) (top right corner)

2. **Upload to Firebase Console:**
   - Go to [Firebase Console](https://console.firebase.google.com/) → Select your project
   - Navigate to **Project Settings** (gear icon) → **Cloud Messaging** tab
   - Scroll down to **Apple app configuration**
   - Under **APNs authentication key**, click **Upload**
   - Upload your `.p8` file
   - Enter your **Key ID**
   - Enter your **Team ID**
   - Click **Upload**

3. **For Development/Sandbox Environment:**
   - If testing with debug builds or TestFlight, you may need to upload the same key again
   - Some Firebase configurations require separate keys for sandbox and production environments
   - If you get a `BadEnvironmentKeyInToken` error, verify both environments are configured

**Note:** The APNs authentication key works for both development and production environments, but Firebase requires it to be properly configured before sending notifications to iOS devices.

## Usage

### Generate Access Token

Run the script to generate and copy the token to your clipboard:

```bash
./get-token.sh
```

The token is valid for approximately 1 hour.

### Test Push Notification

Use the following curl command to send a test notification. Make sure to replace:
- `[your-device-fcm-token]` with your actual device FCM token

```bash
curl --location 'https://fcm.googleapis.com/v1/projects/luieraanbiedingen-app/messages:send' \
--header 'Content-Type: application/json' \
--header 'Authorization: Bearer [paste-token-from-clipboard]' \
--data '{
   "message":{
      "token":"[your-device-fcm-token]",
      "notification":{
        "body":"This is an FCM notification message!",
        "title":"FCM Message"
      }
   }
}'
```

## Getting Your Device FCM Token

You can get your device FCM token from:
- The app logs when Firebase initializes
- Device registration/settings screen in the app
- Firebase Console � Cloud Messaging � Device tokens

## Troubleshooting

- **Token expired**: Run `./get-token.sh` again to generate a new token
- **Permission denied**: Make sure the script is executable: `chmod +x get-token.sh`
- **Module not found**: Run `npm install` in the script directory
- **Invalid service account**: Verify `serviceAccountKey.json` is in the correct location and format
