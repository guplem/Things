# Things
Let's manage your things so you don't have to.

> The README related to the project code is available [here](/things/README.md).

> **Use your own instance.** The site that this repository links is the author's personal instance. It runs on Firebase's free plan, with small daily quotas, and it is not a service. It comes with no guarantee of availability, security, or data retention, and its administrators can read the data that you store there. To use Things, [deploy your own instance](#deploy-your-own-instance).

## Overview

**Things** is a software that helps you manage your tasks and projects. It is designed to be simple, intuitive, and efficient, allowing you to focus on what matters most and more importantly, to avoid wasting time choosing what to do next by selecting for you *thing* that you should do at any given time.

## Deploy your own instance

You can run your own copy of Things on your own Firebase project. Firebase is Google's app platform; the free tier is enough for personal use. You need: a GitHub account, a Google account, [Flutter](https://docs.flutter.dev/get-started/install), and [Node.js](https://nodejs.org) (for the Firebase CLI, Firebase's command-line program).

**Only the web app is supported.** The mobile and desktop builds still carry the original author's application ids; a web instance does not use them.

The Firebase console moves its menus from time to time. If a menu below has another name, use the search box at the top of the console.

1. **Fork this repository** on GitHub and clone your fork.
2. **Create a Firebase project** at <https://console.firebase.google.com> ("Add project"). Inside it:
   - **Authentication**: Security > Authentication > Get started. On the **Sign-in method** tab, enable **Email/Password**. Optionally enable **Google** too (step 5).
   - **Firestore**: Databases & Storage > Firestore > Create database. If the console asks for an edition, choose **Standard**. Choose a **location** with care: you cannot change it later. Pick a region near you, or the multi-region that contains it ([locations](https://firebase.google.com/docs/firestore/locations)). Choose **production mode**. The access rules deploy automatically with the app.
   - **Hosting**: Hosting & Serverless > Hosting. If the page shows **Get started**, click it and go through the wizard. Skip the commands that it shows: CI runs them for you.
3. **Point the app to your project**:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   cd things
   flutterfire configure --project=<your-project-id> --platforms=web
   ```

   This rewrites `things/lib/global/firebase_options.dart` with your project's values (they are identifiers, not secrets). Check that the `projectId` of the `web` entry is your project id: the deploy stops when it differs. Commit the change.
4. **Know your instance values.** The app reads a few values at build time: your Firebase project id, and optional ones such as the Google sign-in client id, a terms link, a credits line, and the admin user ids. They live in repository variables, not in the code. [Instance values](/things/README.md#instance-values) lists every one and what an empty value does. You set them in step 6.
5. *(Optional)* **Google sign-in**: Security > Authentication > Sign-in method > Google > enable it, then copy the **Web client ID** (under "Web SDK configuration"). You set it as the variable `GOOGLE_OAUTH_CLIENT_ID` in step 6. Leave it empty to offer email/password only.
6. **Let GitHub deploy for you.** CI needs a service account: a Google account for a program, with a key file. Give it only the roles that a deploy needs:
   1. Open [Service accounts in the Google Cloud console](https://console.cloud.google.com/iam-admin/serviceaccounts) and select your Firebase project.
   2. Click **Create service account**, give it a name (for example `github-deploy`), and grant it these roles:
      - **Firebase Hosting Admin** (`roles/firebasehosting.admin`): uploads the app.
      - **Firebase Rules Admin** (`roles/firebaserules.admin`): deploys `things/firestore.rules`.
      - **Cloud Datastore Index Admin** (`roles/datastore.indexAdmin`): deploys `things/firestore.indexes.json`.
      - **API Keys Viewer** (`roles/serviceusage.apiKeysViewer`): the Firebase CLI reads the project's API key during a deploy.
   3. Open the new account > **Keys** > **Add key** > **Create new key** > **JSON**. The browser downloads the key file. Never commit it.

   If a deploy fails with a permission error, the log names the missing permission. Add the role that holds it. As a fallback, Firebase console > Project settings > Service accounts > **Generate new private key** gives a key with full access to your project.

   In your fork on GitHub, go to Settings > Secrets and variables > Actions and add:
   - Secret `FIREBASE_SERVICE_ACCOUNT`: the whole content of the key file.
   - Variable `FIREBASE_PROJECT_ID`: your Firebase project id. It must match the `projectId` in `firebase_options.dart`.
   - *(Optional)* The other [instance values](/things/README.md#instance-values), each as a variable with the same name (for example `GOOGLE_OAUTH_CLIENT_ID`). Leave out the ones you do not use.
   - *(Optional)* Variable `FIREBASE_HOSTING_SITES`: comma-separated Firebase Hosting site ids, only if you use more than the default site.
7. **Enable GitHub Actions** in your fork (Actions tab) and push to `main`. CI builds, tests, and deploys. Your app appears at `https://<your-project-id>.web.app`.
8. **Become the first admin.** You need a user id (UID) before you can make it an admin:
   1. Open your app and sign up.
   2. Copy your UID from Security > Authentication > **Users** (the "User UID" column).
   3. Set it as the repository variable `ADMIN_USER_IDS` (several ids: separate them with commas), then push a commit to `main` so that CI builds the app again with it.

   Today no page of the app needs admin rights, so you can skip this step until one does.
9. *(Optional)* **Check your instance from a terminal** with the `things` command-line program: `things login --instance https://<your-project-id>.web.app`, then `things groups`. See [its README](/packages/things_cli/README.md).

### Keep your instance private

- **Firestore location.** Choose it in step 2. You cannot change it later.
- **Email enumeration protection.** It stops a stranger from finding out which email addresses have an account. It is on by default for projects created on or after 15 September 2023. Check it in Security > Authentication > **Settings** > **User actions** > "Email enumeration protection (recommended)".
- **Stop new sign-ups.** By default, anyone who opens your app can create an account. After everyone who needs an account has one, open Security > Authentication > **Settings** > **User actions** and turn off account creation. The people who have an account can still log in, but they can no longer delete their own account. You can still add a user by hand in Security > Authentication > **Users**.

> **Free plan storage note:** Firebase's free "Spark" plan gives each project only 1 GB of Hosting storage, and every deploy keeps a full copy of the app (see the versioned-directory strategy in [things/deploy/README.md](/things/deploy/README.md)). That space fills over time, and a deploy eventually fails with a `429 "exceeded the Hosting storage quota"` error. To prevent this:
> 1. In the Firebase console, open **Hosting** (left menu). The **Dashboard** tab lists your sites under "All sites".
> 2. On your site's card, click **View** to open the **Manage site** page. If you have more than one site, use the **site:** dropdown at the top to switch, and repeat these steps for each.
> 3. Under **Previous releases**, click **Release storage settings**.
> 4. Set **Number of previous releases to keep** to a small value such as `5`, then click **Save**. The dialog shows a storage estimate as you type; for this app, 5 releases is about 83 MB, well under the 1 GB limit.

> **Billing cap warning (paid "Blaze" plan):** By default this app runs on the free "Spark" plan, where you can never be charged. If you upgrade to the paid **Blaze** (pay-as-you-go) plan, note that **Firebase has no hard spending limit**. A Google Cloud budget only sends an email alert; it does not stop usage or charges. Because the deployed app is public, a bot could run up cost through your public endpoints (for example, creating an account and looping database reads, or hammering your Hosting bandwidth). Your Firestore security rules limit what any single account can access, but they do not cap money. Before relying on Blaze:
> 1. Set a **budget** in the [Google Cloud billing console](https://console.cloud.google.com/billing) so you get alerted early.
> 2. Add a billing **kill-switch**: a small Cloud Function (a snippet of backend code Firebase runs for you) that disables billing when the budget is reached (see [Google's guide](https://cloud.google.com/billing/docs/how-to/disable-billing-with-notifications)). This is the only real spending cap.
> 3. Optionally enable **App Check** (in the Firebase console) to block automated abuse of your Firebase endpoints.

To run locally instead: see [things/README.md](/things/README.md). A local run reads the instance values from `things/instance.json` (copy `things/instance.example.json`), and it talks to the Firebase project in `firebase_options.dart`.

## License

This project is licensed under the GNU General Public License v3.0. See [LICENSE](LICENSE).

The app also uses material that other people made, under its own licence. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for each source and the credit it requires.