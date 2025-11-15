#!/bin/bash

TOKEN=$(node -e "
const { google } = require('googleapis');
(async () => {
  const auth = new google.auth.GoogleAuth({
    keyFile: './serviceAccountKey.json',
    scopes: ['https://www.googleapis.com/auth/firebase.messaging']
  });
  const client = await auth.getClient();
  const token = await client.getAccessToken();
  console.log(token.token);
})();
")

echo "$TOKEN" | pbcopy
echo "✅ Token gekopieerd naar clipboard!"
echo "⏰ Geldig voor ~1 uur"