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
3. After a successful workflow, open the run under **Actions** and download the `mehran-solar-service-apk` artifact.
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
