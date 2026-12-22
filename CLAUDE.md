# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**Camel Market** (سوق الإبل, package name `camel_market`): a Flutter (Dart SDK ^3.7) mobile app for Android and iOS. It is a marketplace for camels and supplies, with fixed-price products, real-time auctions, seller live streams, buyer/seller chat, paid feature plans and subscriptions, a wallet, and ID verification. The UI is **Arabic-only and RTL** (`locale: Locale('ar')` in [lib/main.dart](lib/main.dart)), with the custom `Zain` font.

This app is a sister of **Horses Market** (`d:\projects\horse`). The code (layers, endpoints, Cubits, screens and widgets) is kept in sync with Horses Market. Only the branding differs: colors, names, assets, the API domain and the Firebase project. See "Syncing with Horses Market" below. **Sheep Market** (`d:\projects\sheep`, a git repository) is a third sister app synced the same way; its one non-Horses addition, the "wallet" item in the customer profile menu, is also in this app.

There is no backend API reference doc in the repo. `ApiService` (`lib/core/server/servise.dart`) and the existing data sources are the reference for endpoints and payloads. `README.md` is the unmodified Flutter template.

## Commands

```bash
flutter pub get
flutter run                          # DevicePreview wraps the app in non-release builds
flutter analyze                      # lints: package:flutter_lints/flutter.yaml
flutter test                         # see note below
flutter test test/some_test.dart     # single file
flutter test --plain-name "name"     # single test by name
flutter build apk --release
flutter build ipa
```

[test/widget_test.dart](test/widget_test.dart) is the unmodified Flutter counter template and fails against this app. There is no real test suite.

## Architecture

Requests go through these layers. Note that the folder is spelled `managment`, not `management`:

```
features/ (widgets)  →  managment/ (Cubits + State)  →  UserCaseState()  →  UseCase  →  RepoImpl  →  DataSourceImpl  →  DioClient (package:http)
```

- **`lib/core/server/dio_helper.dart`**: `DioClient` is a wrapper around `package:http`, **not Dio** (Dio isn't a dependency). Its single `request<T>()` method handles JSON and multipart requests (`isMultipart`, `files`, `namedFiles`), a 10s timeout, and verbose request/response logging. It returns `ApiResult<T>`. It also handles two cases globally, and only when the user is logged in:
  - The body's `statusCode == 405` means the session expired. It sends the user to `LoginScreen` and shows a toast.
  - HTTP `403` means the account isn't verified. It calls `AccountNotVerifiedHandler.open()`, which opens the rejected or needs-modification screen, shows a debounced "under review" toast for a pending request (there is no "under review" screen any more), and otherwise runs `AccountVerificationCheck.ensureVerified()`. For guests, a 403 at login means phone OTP is required, so it's left alone.
- **`lib/core/server/servise.dart`**: `ApiService` holds the base URLs (`url` for images and SignalR, `domain` for `/api/`) and every endpoint path as a static string. Add new endpoints here.
- **`lib/core/server/header.dart`**: builds the default headers, including `Accept-Language: ar` and the Bearer token read from stored user data.
- **`lib/core/server/result.dart`**: `ApiResult<T>` with success/failed/noInternet states, `messageAsString` (flattens list or map error messages), and `handle(onSuccess, onFailed, onNoInternet)`, which Cubits use.
- **Data sources** (`core/data/data_source/`) return raw `ApiResult<Map<String, dynamic>>`. **Repos** (`core/domain/repo/`) parse responses with `XResponse.fromJson`. **Use cases** (`core/domain/use_case/`) are thin pass-throughs. Each feature defines its abstract class and `Impl` in the same file.
- **`lib/core/user_case_state/user_case_state.dart`**: a hand-written service locator that wires each use case → repo → data source → `DioClient()`. Cubits call `UserCaseState().xUseCase.callX(...)`. A new domain area has to be registered here.
- **Models**: request models are in `core/data/request/` and response models in `core/data/response/`. Both use hand-written `fromJson`/`toJson`; there is no code generation.

### State management

- `flutter_bloc` Cubits. Each Cubit has a `*_state.dart` with `copyWith`. App-wide Cubits are provided in `MultiBlocProvider` in [lib/main.dart](lib/main.dart). Screen-scoped ones (live, auction form, bills, my lives) are created locally.
- **There are two `RequestStatus` enums.** UI state uses `lib/util/enum.dart` (`initial/loading/success/failure`). Transport results use `lib/core/server/result.dart` (`success/failed/noInternet`). Watch for import conflicts.
- Paginated lists follow the pattern in `ProductCustomerCubit`: private `_page`/`_hasMore`/`_loading`, plus `fetchX({refresh})` and `loadMore()`.

### Roles, auth and navigation

- Roles are `Customer` (buyer only), `StoreOwner`, `StableOwner` and `Admin`. The former `Advertiser` role was removed. They're defined as `UserRole` in `lib/util/enum.dart`, with string extensions like `isCustomerRole`.
- `HelperAuth` (`lib/managment/auth/helper.dart`) persists the user JSON and login flag in `GetStorage` through `AppStorage` (`lib/util/storge/`).
- **Countries and session renewal (multi-country, phase 1, 2026-12-22).** The backend serves 9 countries; Kuwait (id 1) is the default. `CountryService` (`lib/managment/country/country_service.dart`) loads them from `Auth/GetCountries` at startup (never hard-code the list, the backend changes rates and countries), caches the last answer under `StorageKeys.countries`, and falls back to `Country.kuwait`. Its `current` is the logged-in user's `countryId` (from Login / VerifyOtp / RefreshToken, stored on `Data.countryId`; it never changes after signup), else the guest's `guestCountryId`, else Kuwait. `ApiHeaders` sends `X-Country-Id` for guests only. Login, signup and forgot password pick the country from the phone prefix (`CountryPhonePrefix`, `showCountryPicker`, `validateLocalPhone` in `lib/features/auth/widget/country_phone.dart`, `CountryPhoneInputFormatter` in `lib/util/`); the phone goes to the API in full (`+966512345678`) and signup sends `countryId`. Access tokens now live minutes: `DioClient` renews them with `POST Auth/RefreshToken?RefreshToken=` ahead of time (JWT `exp`) and on HTTP 401, one renewal at a time, then retries the request once; a refused refresh logs the user out to `LoginScreen`. SignalR hubs get their token through `DioClient.freshAccessToken()`. **Phase 2 (2026-12-22):** a guest's first launch opens `ChooseCountryScreen` (`lib/features/country/`) after the splash (`CountryService.hasGuestCountry`). Public lists (GetProducts, GetAuctions, GetLives, GetStores) get `countryId` = `CountryService.browsing` through `withBrowsingCountry()` in their data sources, except one owner's list (`UserId`). The customer home chip (`BrowsingCountryChip`, `lib/features/shared/widgets/country_widgets.dart`) changes it: for a guest it becomes their country, for a user it is a session-only browse with `BrowsingCountryBanner` ("أنت تتصفح إعلانات …") on the home and the full lists; the home reloads on `browsingRevision`. Phone numbers the backend hides come back null: the shop page shows `HiddenContactNumber`, and `ShopDetailsData.displayPhone` no longer falls back to a phone-like `storeName`. A 403 whose message says "متاح لمستخدمي … فقط" is a country restriction: `DioClient` does not open the verification flow for it, and the caller shows the message (bids, live comments). All prices are KWD (`valueRS*`/`valueRiyal*`/`riyalAmount` now say د.ك); `ApproxPrice` adds `≈ … ر.س` for users whose country uses another currency. Items and details carry no country field, so the bid button and comment box can't be hidden ahead of time.
- [lib/features/splash/splash_page.dart](lib/features/splash/splash_page.dart) routes by verification status (rejected, needs modification; a pending account goes on into the app) and then by role: customers go to `RootCustomerScreen`, every seller role goes to `RootSellerScreen`. **Guest browsing is supported**; only actions are gated, using the helpers in `lib/util/guest_guard.dart`:
  - `requireLogin(context)`: guests get the login dialog.
  - `await requireVerifiedAccount(context)`: used for bidding and live comments. It returns immediately if the stored user is already verified. Otherwise it runs `AccountVerificationCheck.ensureVerified()` (`lib/core/server/`), which opens the verification wizard, the subscription payment or the status screen as needed. Seller actions (adding an auction, starting a live stream) and **customers** adding a product call `ensureVerified()` directly; store and stable owners add products without the check. `AccountVerificationCheck.refreshStoredVerification()` syncs the stored user from `Auth/GetMyVerificationData` without opening any screen.
  - The verification wizard (`VerificationCubit`) has an edit mode for replacing files; when the server returns `canEdit != true` it is read-only (`isReadOnly`) and only steps through the files.
- `SubscriptionAccessGate` (`lib/features/shared/widgets/`) wraps screens that need an active subscription and opens the subscription flow on a "no subscription" 400. **The check is currently disabled** with `_subscriptionCheckEnabled = false` (marked with a TODO), so the gate always allows access. When access is granted, it also syncs the FCM token.
- Navigation uses the helpers in `lib/util/route.dart` (`To`, `ToRemove`, `toRemoveAll`, …) together with the global `NavigationService.navigatorKey`, which also lets non-widget code navigate. Bottom-tab state lives in `RootCubit`.
- Seller profile UI branches by role (`features/seller/profile/widgets/*_profile.dart`).

### Real-time and media

- **SignalR** (`signalr_netcore`) hubs at `ApiService.url`: `/auctionHub` (bids, `AuctionHubService`), `/chatHub` (`ChatHubService`), and `/liveHub` (live comments in `managment/shared/live/`, plus the live report/stop service for sellers). Services expose broadcast `Stream`s that Cubits subscribe to.
- **Agora** (`agora_rtc_engine`) handles live streaming. Customers join in `LiveCustomerCubit`; sellers broadcast in `features/seller/live/`. Tokens come from `LiveStreams/GetToken`.
- Image URLs are `https://api.camel.market/img/{name}`. Legacy `/auctionImg/` and `/storeImg/` paths must be rewritten to `/img/`.

### UI conventions

- User-facing strings are hard-coded Arabic constants in `lib/util/constants/app_strings.dart`. `easy_localization` is a dependency but effectively unused. Many keys are ASCII transliterations of the Arabic text (`swqAlghnm`, `alrjaAdkhalValueBalanceWantedCharge`), generated by the one-off Node migration scripts in `tools/`. Those scripts rewrite files across `lib/`, so don't re-run them; name new keys by hand. Colors are in `app_colors.dart`, asset paths in `app_assets.dart`, and the theme in `lib/util/theme/`.
- Sizing often uses the globals `hi`/`wi` (screen height/width), which are set in `SplashPage.build` and declared in `main.dart`.
- Text scaling is locked to 1.0, and the app is portrait-only.
- Toasts and messages use `bot_toast`/`cherry_toast` through `lib/util/message_flash.dart` (`showMessage`).
- Reusable widgets live in `lib/util/widgets/` (`custom_text`, `custom_button`, `custom_form_faild`, …). Loading-state shimmers live in `lib/features/shared/widgets/shimmer/`.
- **Empty lists** use `EmptyState` (`lib/features/shared/widgets/empty_state.dart`): an icon in a tinted circle with waves spreading from it, a title and an optional hint (`AppStrings.emptyListHint`, or `emptySearchHint` for search), centred, fading and rising in, with the icon floating. `compact: true` is for sections inside a page (home rows, shop tabs, bids). In a `CustomScrollView` wrap it in `SliverFillRemaining(hasScrollBody: false)` so it sits in the middle. Use it for every new list instead of a bare "no data" text.

**Category picker.** On the publish-product screen (`form_product_screen.dart`), `CategoryDialog(circleGrid: true)` shows the categories as a 3-column grid of `CategoryCircleTile`: the icon inside a white circle with a black border, the name under it. The other screens that use `CategoryDialog` keep the plain list. The icon is `Category.image`, read from the first non-empty of several possible keys (`image`, `imageUrl`, `icon`, …) because the backend's key isn't confirmed; it goes through `AppAssets.parseImageUrl`, SVG is supported, and without an image the circle shows the name's first letter. The circle is sized from the grid cell (`CategoryCircleTile.cellHeight`), so the grid doesn't overflow on small screens. The chosen category is marked (`selectedId`), and the form field shows `AppStrings.selectCategoryHint` until a category is chosen.

**Home categories.** The customer home starts (after the title bar) with `HomeCategories` (`lib/features/customer/home/home_categories.dart`): two rows of the same `CategoryCircleTile`, scrolling sideways and loading more pages at the end. It uses its own `CategoryCubit`, created by `HomeScreenCustomer` and refreshed with the page, because the app-wide one is reloaded and filtered by `CategoryDialog`. Tapping a category opens `AllProductScreen(initialCategoryId:, title:)`, which calls `ProductFilterCustomerCubit.applyCategoryFilter`; that cubit is app-wide, so the screen calls `resetSilently()` when it closes, which also drops any request still in flight. The section is hidden when there are no categories. Its "show all" (`AppStrings.showAll`) opens `AllCategoriesScreen` (same folder): every category in a vertical 3-column grid of the same tile, with its own `CategoryCubit`, paging and pull to refresh. Both open a category through `HomeCategories.openProducts`, and both show `CategoryTilePlaceholder` in a shimmer while loading.

**Other markets.** The customer and seller profiles end with "أسواقنا الأخرى" (`OtherMarketsSection`, `lib/features/shared/widgets/`), which lists the two sister markets with their logo (`AppAssets.market*Logo`), name and Arabic link (`AppStrings.market*`). Tapping one opens its website in the browser (`Market.websiteUrl` in `lib/util/markets.dart`: sheep.market, horses.market, camel.market). `Market.current` is the one line of `markets.dart` that differs between the apps.

### Firebase

Firebase is configured in [firebase.json](firebase.json) and `lib/firebase_options.dart`. In `main()`, `Firebase.initializeApp` runs inside a try/catch, so a failure is printed (`debugPrint`, visible in logcat) and the app keeps running, but then nothing Firebase-based starts: no FCM and no update dialog. The FlutterFire packages are pinned to one release, and `firebase_core_platform_interface` is pinned with them (7.0.1 for `firebase_core` 4.9.0). Left to float, it rose to 7.1.0, whose Pigeon decoder expects one more field than the native side sends (`RangeError … 0..13: 14`), and Firebase never started. Upgrade the Firebase packages and this pin together. If it succeeds, `NotificationService().init()` (`lib/util/fcm/fcm.dart`) runs without being awaited, so the permission prompt doesn't block the first frame. `NotificationService` is a singleton that handles FCM listeners, local notifications, taps on notifications and the background handler. `syncTokenWithServer()` POSTs the device token to `ApiService.saveNotificationToken`, but only for logged-in users. It's called after login (`AuthCubit.updateFcmToken`) and from `SubscriptionAccessGate`.

**App update dialog (Remote Config).** `AppUpdate` (`lib/managment/app_update/app_update.dart`) reads one JSON parameter per platform from Firebase Remote Config: `app_update_android` and `app_update_ios`. The fields are `enabled`, `latestVersion`, `minVersion`, `storeUrl`, `titleAr`/`titleEn`, `messageAr`/`messageEn` and `remindAfterHours`. If the installed `PackageInfo.version` is below `minVersion`, it shows a forced dialog that can't be closed. If it is below `latestVersion` only, it shows an optional dialog. "Later" and back on the optional dialog snooze that version for `remindAfterHours` (default 24, `0` means every launch), and the snooze is stored under `StorageKeys.updateSnooze`. `storeUrl` defaults to the Play listing on Android and is required on iOS, where the dialog doesn't appear without it. Empty texts fall back to `AppStrings.appUpdate*`. `main()` calls `AppUpdate.init()` without awaiting it, and only when Firebase is ready. Changes are picked up live through `onConfigUpdated` and with a fetch when the app resumes. The dialog (`lib/features/shared/widgets/app_update_dialog.dart`) follows `AppUpdate.current` (a `ValueNotifier`), so it updates itself, turns forced, or closes when the config changes. A missing or invalid parameter, no internet, or a Firebase failure shows nothing. When releasing to a store, raise `version` in `pubspec.yaml`, and once the build is live in that store, update only that platform's parameter.

### Payments, verification and points

There is no Apple In-App Purchase anywhere (no `in_app_purchase` package, no StoreKit). Keep this in mind for iOS App Review: Apple asked about it under guideline 2.1(b), and adding any new paid digital feature risks a rejection under 3.1.1.

- **Real money is paid in the app in exactly one place: the one-time account verification fee.** It is paid through MyFatoorah, inside `SubscriptionPaymentWebViewScreen` (`lib/features/auth/`). `Payments/CreateSubscriptionPayment` returns the payment URL. The fee doesn't renew and stays valid for as long as the account exists. Buyers pay it to bid and to comment in lives, and sellers pay it to publish auctions and start lives. The code calls it a "subscription" (`GetCurrentSubscription`, `SubscriptionPlan`). Payment status 1 means pending payment, and `AccountVerificationCheck` reopens the payment directly in that case.
- **Camels and goods are never bought in the app.** Buyers and sellers agree in chat and settle the deal outside the app.
- **The wallet holds points that admins credit from the dashboard.** Sellers mostly buy them by paying the business owner in cash outside the app; admins can also grant them as rewards. One point equals 1 KWD. The balance is displayed as `نقطة` (`AppStrings.walletBalance`), with a note under it in the wallet screen. `WalletScreen` lives under `features/seller/wallet/` but customers also reach it from their profile menu. Sellers spend points on feature plans (`FeaturePlanType`: auction, product advertisement, live stream, product package). Each plan deducts its price from the balance.
- **The wallet top-up UI (`_ChargeSection`) is hidden on purpose,** and so is `Payments/CreateWalletTopupPayment`. Re-enabling it would add an in-app real-money payment for digital goods outside IAP. Even without it, the cash-bought points are spent on in-app promotion, which Apple is likely to say needs IAP (guideline 3.1.3(b)).

### Syncing with Horses Market

`d:\projects\horse` is not a git repository. To find what changed there since the last sync, list its files by modification time (skip `build/`, `.dart_tool/` and the generated `GeneratedPluginRegistrant` files). Then diff each Horses file against the Camel file after applying the mappings below: anything left besides the branding is new work to port. The last full sync was on 2026-12-03 (the first commit of this repository is the state before it).

When a file is ported from `d:\projects\horse\lib`, change `package:horse/` to `package:camel_market/` and `api.horses.market` to `api.camel.market`. Keep these Camel-specific parts:

- **Kept as Camel files, never overwritten:** `lib/firebase_options.dart` and `lib/util/constants/app_colors.dart` (tan `0xFFB89C74` / dark brown `0xFF3A2F23` palette, which Horses Market itself has since replaced with greys). `lib/features/splash/splash_page.dart` has the same layout in all three apps (Sheep's design, adopted on 2026-12-08), so it is ported like any other file. Camel's own parts: the `AppColors.ivory` background (the background baked into `logo.png`), the logo sized 114, `AppAssets.camelIcon` (60) in the loading circle, the keys `camelMarketTitle`, `wwwCamelMarket` (`www.ابل.com | www.camel.market`, laid out left to right) and `camelsAreBlessing`. The splash lasts 8 seconds in all three apps (`_splashDuration`, which the loading bar also fills over).
- **`app_strings.dart` and `app_assets.dart` are merged, not copied:** add the new Horses keys after the renames below, keep Camel's values for the branding keys (`appName`, `welcomeMessage`, `camels`, `searchAboutCamelsOrAccessories`, `sellerFarmsCamelFarm`, `camelMarketTitle`, `wwwCamelMarket`, `camelsAreBlessing`), and keep `AppAssets.camelIcon`.
- **Renamed string keys:** `horses` → `camels`, `searchAboutHorsesOrAccessories` → `searchAboutCamelsOrAccessories`, `sellerFarmsHorseFarm` → `sellerFarmsCamelFarm`, `horseMarketTitle` → `camelMarketTitle`, `wwwHorseMarket` → `wwwCamelMarket`, `horsesAreBlessing` → `camelsAreBlessing`, `isHorseSelected` → `isCamelSelected`. Any text that mentions الخيل / خيلك becomes الإبل / إبلك. The filter request field `'isSheep'` is a backend field name: keep it.
- **Stable-owner role label:** `ownerIstbl` is `'صاحب شبك'` here (Horses: `'صاحب إسطبل'`). It is the `StableOwner` option on the sign-up screen; don't overwrite it.
- **Agora App ID:** Camel has its own, `c68262b115c240649848cb77aa42c49e` (`appId` in `LiveCustomerCubit`, `agoraAppId` in `LiveSellerCubit`). Horses uses `30c4bd54785740a5a1aaeedd2564bce5` (since 2026-12-17); don't port it over.
- **Hard-coded colors in widgets:** none to map; Camel uses the same tan and brown as the Horses widgets.
- **Platform:** the FCM channel and topic are `camel_market` (channel name "Camel Channel"), and so is the manifest default channel. The app label is سوق الإبل in `AndroidManifest.xml` and `Info.plist`, and the camera/microphone/photo descriptions in `Info.plist` say الإبل. Android keeps `namespace = "com.onpoint.camel_market"` (the `MainActivity` package) and `applicationId = "com.onpoint.camal"` (spelled `camal`; changed from `com.onpoint.camel` on 2026-12-03, registered in Firebase as Android app `1:951650248469:android:e471a87e579fc5d7daeb1c`, which `google-services.json`, `firebase.json` and the Android options in `firebase_options.dart` use); iOS keeps the bundle ID `com.onpoint.camel` in `project.pbxproj`. `ios/Runner/AppDelegate.swift` configures Firebase by hand with the `camelmarket-a4d65` values from `firebase_options.dart` (`GoogleService-Info.plist` is not in the Xcode project). Keep Camel's `LaunchScreen.storyboard`, launcher icons and the `flutter_launcher_icons` block in `pubspec.yaml`.

### Gotchas

- `MyHttpOverrides` in `main.dart` accepts all TLS certificates globally.
- Many identifiers carry misspellings (`managment`, `storge`, `servise`, `quary`, `UserCaseState`, `subsecrebtion`, `custom_form_faild`). Match the existing names when importing; don't "fix" them piecemeal.
- Backend responses are inconsistent. The same field can arrive in snake case or camel case (`store_Name` / `storeName`), so response models read both. Values may also come back as `null` or as the text `"null"`. The store `storeName` sometimes holds the owner's phone number, so store screens show `fullName` instead: see `displayName` in `ShopDetailsData` and `ShopItem` (the phone is never taken from `storeName`).
