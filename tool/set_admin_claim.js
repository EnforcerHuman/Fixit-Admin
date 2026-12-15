#!/usr/bin/env node
// Sets the `admin` claim on one Firebase Auth account in the fixit-1b8b8 project.
//
// The Firebase console can create the account but cannot set a custom claim, so
// this script does that one job with the Admin SDK. It is a one-off tool: the
// app never runs it, and it is not part of the build.
//
//   1. npm install firebase-admin
//   2. Download a service account key from the Firebase console
//      (Project settings -> Service accounts -> Generate new private key) and
//      save it as serviceAccountKey.json in this folder. Never commit it.
//   3. node tool/set_admin_claim.js admin@example.com
//
// Signing in again afterwards picks the claim up; the app asks for a fresh token
// at sign-in for exactly this reason.

const admin = require('firebase-admin');
const path = require('path');

const email = process.argv[2];
if (!email) {
  console.error('Usage: node tool/set_admin_claim.js <email>');
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(
    path.resolve(__dirname, '..', 'serviceAccountKey.json'),
  ),
});

admin
  .auth()
  .getUserByEmail(email)
  .then((user) => admin.auth().setCustomUserClaims(user.uid, { admin: true }))
  .then(() => {
    console.log(`admin claim set on ${email}`);
    console.log('Sign out of the admin app and sign in again.');
  })
  .catch((error) => {
    console.error('Could not set the claim:', error.message);
    process.exit(1);
  });
