# Eco Shop — Android app

Native Flutter (Android) app for **http://eco.sovrabroy.online/**, talking to the
site's stateless REST API at `/api` with a bearer token.

## Structure

```
lib/
  core/theme/     design tokens (white base + premium purple) and the light ThemeData
  core/api/       api_config, api_client (Dio), api_exception, json helpers
  core/storage/   auth_store (token + cached user in SharedPreferences)
  models/         Product, ProductDetail, Category, Brand, HomeFeed, ShopSettings, AppUser…
  data/           catalog_repository, auth_repository
  ui/widgets/     product card, badges, search field, image, async states
  ui/screens/     home, product detail
```

## Run locally

```
flutter pub get
flutter run
```

## Build

`flutter build apk --release`, or just push to `main` — GitHub Actions
(`.github/workflows/android.yml`) analyzes and builds the APK, and uploads it as
a workflow artifact. Push a `v*` tag to attach the APK to a GitHub Release.

The CI APK is signed with Flutter's debug key, so it installs on a device but is
not Play-Store ready. Play releases need a real keystore added as repo secrets.

## Notes

- The API is served over plain `http://`, so `android/app/src/main/res/xml/network_security_config.xml`
  allows cleartext for `eco.sovrabroy.online` only. When the site gets SSL, delete that
  file, drop `android:networkSecurityConfig` from the manifest, and switch
  `ApiConfig.host` to `https`.
- Product listing paging uses `per_page` — the server ignores `per`.
- Light theme only; `darkTheme` is intentionally unset.
