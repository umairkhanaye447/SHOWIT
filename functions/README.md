Deploy Cloud Functions:

1. Install Firebase CLI and login:

```bash
npm install -g firebase-tools
firebase login
```

2. From this `functions` folder install dependencies:

```bash
cd functions
npm install
```

3. Deploy functions:

```bash
firebase deploy --only functions
```

Notes:
- Ensure your Firebase project is selected (run `firebase use <projectId>`).
- The function expects `users/{userId}` documents to contain either `fcmToken` (string) or `fcmTokens` (array of strings).
- Update security rules and tokens storage strategy for production.
