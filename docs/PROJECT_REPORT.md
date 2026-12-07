# Project Report — PG Finder App

## 1. Overview
**PG Finder** is a full-stack mobile application designed to help students and working professionals discover nearby Paying Guest (PG) accommodations, compare amenities and pricing side-by-side, and save favourites. PG owners can list and manage their hostels, upload photos, and view aggregate interest without compromising user privacy.

## 2. Architecture & Tech Stack
- **Mobile Frontend**: Flutter (Material 3), Provider state management, `flutter_secure_storage`, `geolocator`, `geocoding`, `google_maps_flutter`, `cached_network_image`, `firebase_messaging`, `flutter_local_notifications`, `home_widget`.
- **Backend API**: Node.js, Express.js, Mongoose ODM, JWT authentication, `bcryptjs`, `express-validator`, `multer` + Cloudinary (with `/uploads` fallback), `firebase-admin`.
- **Database**: MongoDB with a `2dsphere` geospatial index on `PG.location` for `$near` queries.

## 3. Key Features
- **Role-Based Authentication**: Separate User and PG Owner flows with dynamic conditional sign-up fields (Studying vs. Employee for Users; Map pin picker + PG details for Owners).
- **Geolocation & Search**: Auto-detects user location (with permission-denied fallback), supports area search via geocoding, and filters by gender, AC/Non-AC, food, sharing, and rent range.
- **Favourites & Side-by-Side Comparison**: Users can favourite PGs and compare 2+ PGs in a structured table.
- **Privacy-First Owner Dashboard**: Owners see only the integer count of users who favourited their PG—no personal user data is ever exposed.
- **Push & Scheduled Notifications**: FCM topic `all_users` broadcasts new PG listings with deep-linking to PG Details; daily 8:00 AM offline motivational quote notification via `flutter_local_notifications`.
- **Android Home Screen Widget**: Displays today's quote and the latest PG added using `home_widget`.

## 4. Creative Features
- **Dark Mode**: System-independent Material 3 dark/light theme toggle persisted locally.
- **PG of the Week & Ratings/Reviews**: Highlights a top PG on the Home dashboard and lets users rate (1–5 stars), review, and share PGs.

## 5. Setup Summary
1. Configure `backend/.env` and run `npm install && npm start`.
2. Add `google-services.json` and Google Maps API key to `mobile/android/app/`.
3. Run `flutter pub get && flutter run` or `flutter build apk --release`.
4. Sign up as a PG Owner to list a PG dynamically, then browse/favourite/compare as a User.
