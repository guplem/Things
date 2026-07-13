

<!-- toc -->

- [Things (old Time Manager)](#things-old-time-manager)
  * [Overview](#overview)

<!-- tocstop -->

# Things (old Time Manager)
Let's manage your things so you don't have to.

> The README related to the project code is available [here](/things/README.md).

## Overview

**Things** is a software that helps you manage your tasks and projects. It is designed to be simple, intuitive, and efficient, allowing you to focus on what matters most and more importantly, to avoid wasting time choosing what to do next by selecting for you *thing* that you should do at any given time.

## Deploy your own instance

You can run your own copy of Things on your own Firebase project. Firebase is Google's app platform; the free tier is enough for personal use. You need: a GitHub account, a Google account, [Flutter](https://docs.flutter.dev/get-started/install), and [Node.js](https://nodejs.org) (for the Firebase CLI).

1. **Fork this repository** on GitHub and clone your fork.
2. **Create a Firebase project** at <https://console.firebase.google.com> ("Add project"). Inside it:
   - **Authentication**: Build > Authentication > Get started. Enable the **Email/Password** sign-in method. Optionally enable **Google** too (step 5).
   - **Firestore**: Build > Firestore Database > Create database (production mode). The access rules deploy automatically with the app.
3. **Point the app to your project**:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   cd things
   flutterfire configure --project=<your-project-id> --platforms=web
   ```

   This rewrites `things/lib/global/firebase_options.dart` with your project's values (they are identifiers, not secrets). Commit the change.
4. **Set your instance values** in `things/lib/global/app_config.dart`: admin users, optional Google sign-in client id, optional external links. Every field is documented in the file.
5. *(Optional)* **Google sign-in**: Firebase console > Authentication > Sign-in method > Google > enable it, then copy the **Web client ID** (under "Web SDK configuration") into `googleOAuthClientId` in `app_config.dart`. Leave it `null` to offer email/password only.
6. **Let GitHub deploy for you**: Firebase console > Project settings (gear icon) > Service accounts > **Generate new private key**. This downloads a JSON file with FULL access to your project: never commit it. In your fork on GitHub, go to Settings > Secrets and variables > Actions and add:
   - Secret `FIREBASE_SERVICE_ACCOUNT`: the whole content of that JSON file.
   - Variable `FIREBASE_PROJECT_ID`: your Firebase project id.
   - *(Optional)* Variable `FIREBASE_HOSTING_SITES`: comma-separated Firebase Hosting site ids, only if you use more than the default site.
7. **Enable GitHub Actions** in your fork (Actions tab) and push to `main`. CI builds, tests, and deploys. Your app appears at `https://<your-project-id>.web.app`.

To run locally instead: see [things/README.md](/things/README.md). Note that local runs talk to whatever Firebase project `firebase_options.dart` points to.

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE).