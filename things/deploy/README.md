# Deployment & Cache Busting Strategy

This document explains the versioned directory deployment strategy used to solve Flutter Web caching issues.

> Originally extracted from [here](https://lukasnevosad.medium.com/our-flutter-web-strategy-for-deferred-loading-instant-updates-happy-users-45ed90a7727c)

## The Problem

Flutter Web with deferred loading splits application code into a main bundle (`main.dart.js`) and numerous smaller chunks (`*.part.js`) loaded on demand. This creates a significant challenge with browser caching:

1. **User loads Version 1:** Browser downloads and caches `main.dart.js` (v1), `some_feature.part.js` (v1), etc.
2. **Deploy Version 2:** New build output is uploaded to hosting.
3. **User revisits/refreshes:** Browser might fetch updated `main.dart.js` (v2) but serve cached `some_feature.part.js` (v1).
4. **Runtime Crash:** The version mismatch causes a `DeferredLoadException` or blank page.

Standard cache-control headers don't fully solve this because the URLs for `*.part.js` files remain unchanged between deployments.

## The Solution: Versioned Directories & `<base href>`

The solution ensures that URLs for **all** version-dependent assets change with every deployment, forcing browsers to fetch fresh, consistent files.

### How It Works

1. **Build Output Restructuring:** After `flutter build web`, the `post-process.sh` script:
   - Reads the version from `build/web/version.json`
   - Creates a `dist/` directory with a versioned subdirectory (e.g., `dist/2025.1228.0+123/`)
   - Moves all build assets into the versioned subdirectory
   - Elevates `index.html` and `version.json` to the root

2. **Base Href Modification:** The script modifies `<base href="/">` to `<base href="/2025.1228.0+123/">` in `index.html`.

3. **Result:** All relative paths are now resolved relative to the versioned directory:
   - `https://yourdomain.com/2025.1228.0+123/main.dart.js`
   - `https://yourdomain.com/2025.1228.0+123/main.dart.js_1.part.js`
   - etc.

Since the entire path segment changes with each deployment, browsers treat them as completely new resources.

### Directory Structure After Processing

```
dist/
├── index.html              # Contains <base href="/2025.1228.0+123/">
├── version.json            # Latest version info
└── 2025.1228.0+123/        # Versioned assets directory
    ├── main.dart.js
    ├── flutter.js
    ├── flutter_bootstrap.js
    ├── version.json
    ├── assets/
    └── *.part.js files...
```

## Cache Configuration

The `firebase.json` configures optimal caching:

| File Type | Cache Policy | Reason |
|-----------|--------------|--------|
| `/index.html` | `no-cache, no-store, must-revalidate` | Always fetch latest to get correct `<base href>` |
| `/version.json` | `no-cache, no-store, must-revalidate` | Always fetch latest version info |
| `/**/*.js`, `/**/*.wasm` | `max-age=31536000, immutable` | Aggressive caching - URLs are unique per version |
| `/**/*.{jpg,png,woff2,...}` | `max-age=31536000, immutable` | Aggressive caching for static assets |

## Hosting Storage on the Free Plan

Every deploy uploads a full copy of the app into a new versioned directory, so a project's Hosting storage grows with each release. Firebase's free "Spark" plan caps this at 1 GB, and once it is full a deploy fails with a `429 "exceeded the Hosting storage quota"` error. To keep releases bounded, set a per-site release keep-limit as described in "Deploy your own instance" in the [root README](/README.md).

## Scripts

### `post-process.sh`

Located in `deploy/post-process.sh`. Run after `flutter build web`:

```bash
chmod +x deploy/post-process.sh
./deploy/post-process.sh
```

The script:
1. Extracts version from `build/web/version.json`
2. Creates `dist/` directory structure
3. Moves build to versioned subdirectory
4. Updates `<base href>` in `index.html`

### `generate-hosting-config.sh`

Located in `deploy/generate-hosting-config.sh`. Rewrites the `hosting` section of `firebase.json` so the same repo can deploy to any number of Firebase Hosting sites without hardcoding them in git. Requires `jq` (preinstalled on GitHub's `ubuntu-latest` runners).

```bash
./deploy/generate-hosting-config.sh                 # no argument: keep the config as-is (project's default site)
./deploy/generate-hosting-config.sh "site-a,site-b" # one hosting entry per site id
```

## GitHub Actions Integration

The workflow in `.github/workflows/automatic-deployment.yml` automatically:
1. Checks the deploy configuration exists (repository secret `FIREBASE_SERVICE_ACCOUNT` and variable `FIREBASE_PROJECT_ID`)
2. Builds the Flutter web app with `--pwa-strategy none`
3. Runs the post-process script
4. Expands `firebase.json` to the hosting sites listed in the `FIREBASE_HOSTING_SITES` repository variable (`generate-hosting-config.sh`); with no variable set, the project's default site is used
5. Deploys the `dist/` directory to Firebase Hosting

## Manual Deployment

```bash
# Full deployment command
flutter clean
flutter pub get
flutter build web --release --verbose --pwa-strategy none --dart-define-from-file=instance.json
chmod +x deploy/post-process.sh && ./deploy/post-process.sh
firebase deploy --only hosting
```

## Benefits

- **Eliminates Cache Issues:** No more `DeferredLoadException` from stale `*.part.js` files
- **Instant Updates:** Users get the latest version immediately on refresh
- **CDN Friendly:** Unique URLs per version work well with CDN caching
- **Stable URLs:** Application routes remain unchanged (e.g., `/groups`, `/things`)
- **Active Session Support:** Users with open tabs continue working with their loaded version

## References

- [Flutter GitHub Issue #127459](https://github.com/flutter/flutter/issues/127459) - Discussion on web caching issues
- [Faabul's Strategy Post](https://github.com/flutter/flutter/issues/127459#issuecomment-2378870433) - Original inspiration for this approach
