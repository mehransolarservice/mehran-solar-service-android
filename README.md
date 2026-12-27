# Mehran Solar Service — Android App

A Flutter Android customer app for Mehran Solar Service. The app reads published WordPress blog posts from the public REST API and provides branded service, contact, WhatsApp and directions screens.

## Included
- App name: Mehran Solar Service
- Brand palette: deep navy and solar gold
- Verified workshop photo loaded from the public website; branded navy and solar-gold app iconography
- Services overview
- Live blog article list from `https://mehransolarservice.com/wp-json/wp/v2/posts`
- Phone, WhatsApp, website, Facebook, TikTok and Google Maps links
- GitHub Actions workflow to build a release APK

## Zero-cost build route
1. The project is intended for the separate repository `mehransolarservice/mehran-solar-service-android`. It must remain separate from the existing Manager app repository.
2. The GitHub Actions workflow builds a release APK whenever code is pushed to `main`.
3. After a successful workflow, open the run under **Actions** and download the `mehran-solar-service-android-apk` artifact.
4. Extract the ZIP and install `app-release.apk` on your Android phone. Android may ask you to allow installation from that source.

## Build locally
Install Flutter and Android Studio, then run:
```bash
flutter pub get
flutter create . --platforms=android --org com.mehransolarservice
flutter build apk --release
```

## Important
- This project does not modify the live WordPress website or its database.
- Blog content is fetched live from the public WordPress REST API. The rest of the app is a first implementation and should be tested on a real Android device before public release.
- GitHub Actions free-tier availability and usage limits are controlled by GitHub.
- Publishing on Google Play is optional and may require a paid developer registration.


## Shared database API integration (feature branch)

The feature branch now includes `lib/shared_api.dart`, a reusable HTTPS client for the companion WordPress API:
- Staff login uses the existing WordPress staff credentials.
- Access tokens are stored with `flutter_secure_storage` (Android encrypted storage), never in source code or a plain-text preference.
- Read-only paginated manager jobs and quotation lists are supported.
- Logout requests server-side token revocation.
- The app continues to read public website pages and posts from the WordPress REST API.

The Staff tab is now connected to the shared API for secure staff login and read-only repair-job, quotation and customer service-request lists. Each section loads independently so accounts with narrower permissions can still see the records they are authorized to access. Customer registration/login, booking submission, job updates, quotation approval, billing, payments and inventory are not implemented through the shared API yet. These require additional server-side endpoints and authorization tests.

The API plugin is in the Manager repository's `feature/shared-database-api` branch. It must be installed on a staging WordPress copy and runtime-tested before the Staff tab can successfully sign in. Until then, the Staff tab will not connect to the live site. No production deployment or database change is made by this Android feature branch.
