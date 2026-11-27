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

> **Free plan storage note:** Firebase's free "Spark" plan gives each project only 1 GB of Hosting storage, and every deploy keeps a full copy of the app (see the versioned-directory strategy in [things/deploy/README.md](/things/deploy/README.md)). That space fills over time, and a deploy eventually fails with a `429 "exceeded the Hosting storage quota"` error. To prevent this:
> 1. In the Firebase console, open **Hosting** (left menu). The **Dashboard** tab lists your sites under "All sites".
> 2. On your site's card, click **View** to open the **Manage site** page. If you have more than one site, use the **site:** dropdown at the top to switch, and repeat these steps for each.
> 3. Under **Previous releases**, click **Release storage settings**.
> 4. Set **Number of previous releases to keep** to a small value such as `5`, then click **Save**. The dialog shows a storage estimate as you type; for this app, 5 releases is about 83 MB, well under the 1 GB limit.

> **Billing cap warning (paid "Blaze" plan):** By default this app runs on the free "Spark" plan, where you can never be charged. If you upgrade to the paid **Blaze** (pay-as-you-go) plan, note that **Firebase has no hard spending limit**. A Google Cloud budget only sends an email alert; it does not stop usage or charges. Because the deployed app is public, a bot could run up cost through your public endpoints (for example, creating an account and looping database reads, or hammering your Hosting bandwidth). Your Firestore security rules limit what any single account can access, but they do not cap money. Before relying on Blaze:
> 1. Set a **budget** in the [Google Cloud billing console](https://console.cloud.google.com/billing) so you get alerted early.
> 2. Add a billing **kill-switch**: a small Cloud Function (a snippet of backend code Firebase runs for you) that disables billing when the budget is reached (see [Google's guide](https://cloud.google.com/billing/docs/how-to/disable-billing-with-notifications)). This is the only real spending cap.
> 3. Optionally enable **App Check** (in the Firebase console) to block automated abuse of your Firebase endpoints.

To run locally instead: see [things/README.md](/things/README.md). Note that local runs talk to whatever Firebase project `firebase_options.dart` points to.

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE).

Some files in this repository come from other people and have their own licence. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for each source and the credit it requires.