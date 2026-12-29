# Optional Firebase integration

Firebase is **not integrated in this version**. Finora currently uses SharedPreferences for local transaction and budget storage.

A future implementation could use Firebase Authentication for account management and Cloud Firestore for synchronized transactions.

1. Create a Firebase project and configure the desired platforms using FlutterFire CLI.
2. Add `firebase_core`, `firebase_auth`, and `cloud_firestore` to the Flutter project.
3. Run `flutterfire configure` and initialize Firebase before starting the app.
4. Implement sign-in/sign-out and user-scoped transaction data.
5. Configure and test Firestore security rules so that each user can access only their own records. Never use open production rules.
6. Test authentication, offline behavior, synchronization and data deletion before claiming integration is complete.

Official setup guide: https://firebase.google.com/docs/flutter/setup
