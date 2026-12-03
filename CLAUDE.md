# RDPMS App — project instructions

Flutter **mobile app (Android + iOS only)** for the **RDPMS Application** — the Remote Diagnostic and Predictive Maintenance System for Indian Railways signalling. It follows RDSO/SPN/257/2025 v2.0.

## Platform scope
- **Target platforms: Android and iOS only.** Web, Windows, macOS and Linux are out of scope for this project.
- Follow **Annex G (mobile UI)**. Use Annex E (desktop/web UI) only as a reference for fields and behaviour, not for layout.
- Don't add web-only or desktop-only packages, code or `kIsWeb` branches. Choose plugins that support Android and iOS.
- Test and build only for Android and iOS (`flutter run -d <android/ios device>`, `flutter build apk` / `flutter build ios`).

## UI design
All app UI must follow the **RDPMS UI Screens** design canvas: https://claude.ai/artifact/X56dT57ouhDqQdnN5Y8fhY#artboard-3ebcaafec561
- Before building or changing a screen, open its mobile design (M01–M22, plus the shared `MobileTabBar`) and match the layout, colours, typography and components. The web designs (W01–W24) are a reference for fields only. Admin: M20 (mobile), W21–W22 (web, fields only).
- Screens with no design on the canvas (Forgot User ID, Forgot password) follow the style of M01/M02.
- Theme: IBM Plex Sans for UI text, IBM Plex Mono for numbers and codes; navy app bar `#13294B`; primary `#1F5FBF`; screen background `#F3F5F8`; text `#1A2233`; white cards with border `#D9DEE6` and radius 12; status colours Normal `#1B7A43`, Predicted `#D98A1C`, Failed `#B3261E`; line icons, no emoji.
- Keep these values in `lib/core/theme/`. Don't hard-code colours in widgets.

### Spacing and form text (use on every new or changed screen)
- **Padding is 15 everywhere**: screen content and card insides use `AppSpacing.screen` / `AppSpacing.card` (`lib/core/theme/app_spacing.dart`), or `AppSpacing.screenPadding` / `AppSpacing.cardPadding`. Don't hard-code screen or card padding.
- **Form label and hint text is 14**: use `AppTextStyles` (`lib/core/theme/app_text_styles.dart`): `fieldLabel` for labels above a field, `inputLabel` / `fieldHint` inside a field. The theme's `InputDecorationTheme` already applies 14 to every field — don't override it per field.
- Use the shared widgets in `lib/core/widgets/`:
  - `ScreenPadding` — standard padding around a screen's content (`horizontalOnly` for left/right only).
  - `AppCard` — themed white card with the standard inner padding (optional `onTap`, `margin`).
  - `LabeledField` — label above a form field.
  - `GradientButton` — the primary action button (Sign in, Submit, Save, Verify, Activate…) with the blue gradient. Use it for every main action instead of `ElevatedButton` / `FilledButton` (options: `icon` after the label, `leadingIcon` before it, `loading`). Secondary actions (Cancel, Clear, date pickers, Logout) stay as `TextButton` / `OutlinedButton`.
- Small spacing (button, chip and badge padding, gaps between items, text-field content padding) isn't covered by these rules.
- To change a size, change it only in `AppSpacing` / `AppTextStyles`.

### App bars
- **Bottom-bar tab pages** (Dashboard, Alerts, Telemetry, Health, Equipment Room) use `RdpmsAppBar` (`lib/core/widgets/rdpms_app_bar.dart`). It shows the Menu button inside a tab and a Back button automatically when the same page is opened full screen.
- **Every other screen** (OTP, Register, Reset password, details, side-menu pages) uses the common themed `AppBar` (navy, white title from `AppTheme`) — don't style app bars per screen. Sign-in flow screens put a Back arrow in `leading` that goes to Login (`context.go(RouteNames.login)`) when there's nothing to pop.
- Screens without an `AppBar` but with a dark area under the status bar (Splash, Login) wrap the `Scaffold` in `AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light)` so the status-bar icons stay white.

## Navigation (go_router, `lib/core/routes/`)
- **Start-up:** Splash waits `AppConstants.splashMinDuration`, then opens Dashboard if an access token is saved (`LocalStorage.hasToken`), otherwise Login. `App` also sends `CurrentUserRequested` to `AuthBloc`, which restores the user saved at the last sign-in so their role is known after a restart.
- **Sign-in:** Login (user id + password) → on success the user (`UserData`, no password) is saved under `AppConstants.userKey` → OTP page → on a correct OTP the access token is saved to secure storage (`flutter_secure_storage`, Keychain / Keystore) via `LocalStorage` (`lib/core/storage/token_storage.dart`, which `ApiClient` reads; the device key is kept there too), the profile is reloaded → Dashboard. Logout clears the token and the saved user. Auto-login is only allowed after OTP (§11.7).
- **Recovery (no spec clause — app design):** Login has "Forgot User ID?" (registered mobile → OTP → account details → Sign in) and "Forgot password?" (User ID → OTP → new password).
- **Bottom bar:** shown only on the five tab pages (`HomeShell`, `StatefulShellRoute`). Android Back on any tab other than Dashboard goes to Dashboard; Back on Dashboard shows the "Exit app?" dialog.
- **Details and other screens open full screen, without the bottom bar:** register them with `parentNavigatorKey: _rootKey` and open them with `context.push(...)`, so Back returns to the screen they were opened from. Examples: `/alert-detail/:id` and the side-menu pages. Don't nest detail routes inside a tab branch.
- Use `context.go(...)` only to switch to a tab or to replace the stack (Splash → Login/Dashboard, Login → OTP, Logout → Login).
- Dashboard shortcuts switch tabs with `context.go(...)`: RDPMS health Sensors / IoT cards → Health tab (index 3). Signalling asset cards are not tappable. The Dashboard has no "Latest pending alerts" list (removed 02-12-2026); alerts are on the Alerts tab.

## Always check the requirements first
Before adding or changing any feature, read the relevant part of **`docs/RDPMS_REQUIREMENTS.md`**. It covers every requirement in the signed spec (`Approved RDPMS SPN 31_12_25 signed.pdf`). Start with section 0, which lists what this app must do.
- The signed PDF is the source of truth. If `RDPMS_REQUIREMENTS.md` and the PDF disagree, follow the PDF and fix the doc.
- Use the standard nomenclature codes exactly as written in the spec: `asset_type_code`, `asset_number_code`, `cause_code`, `alert_type_code` ("Failure"/"Predictive"), `alert_feedback_code` (T/PT/F/M), `alert_status_code` (pending/cleared), zone/division/station codes.
  - Copy codes character for character: parameter codes have no underscores and **no space after the V/I/T/R prefix** (`VIPS 110 DC`, `VPT NWKR`, `IPT N`, `TPT N`, `VTC TR`, `IBALST`, `RRAIL`, `ISIG DG`, `ELDCH1` — never `V PT NWKR`), hyphens are plain ASCII `-`, and spec misspellings stay (`UNKOWN`, `ENERIZATION`, `IPS DC_DC BLOCK LINE DN VOLT LOW`, `VIPS TR-2 1110 AC`).
  - `IPS 110 AC Sig-1 VOLT FAIL` (Annex C p.96) wraps across a line in the PDF (`Sig-` / `1 VOLT FAIL`); read it as `Sig-1`, same as the predictive `IPS 110 AC Sig-1 VOLT LOW` (p.93), until checked on the printed page.
  - `para_id` = `asset_type_id` · `asset_number_id` · `parameter_type_id` · `parameter_representation_id`, one hex byte each (Annex A p.35, p.43). Parameter type ids: A DC 00, mA DC 01, A AC 10, mA AC 11, V DC 20, V AC 30, Digital 40, °C 50, %RH 51, Ohm 80, s 90 (p.41–42).
  - Parameter limits have three values: **Max safe**, Min safe, Min fail (`__` = not required, `*` = set by Zonal Railway) (Annex A p.43). Show all three.
  - Digital values: `prv` 00 = DN, 01 = UP (p.59). Health codes are shown as the exact strings "Sensor Faulty"/"Sensor Healthy", "IoT Faulty"/"IoT Healthy", "Station gateway Faulty"/"Station gateway Healthy", "Network Faulty"/"Network Healthy" + `net_des` (p.60–62).
  - Use the Annex A asset type names as printed (e.g. "Single Section Axle Counter - CEL", "Electrical Level Crossing Gate"), not short forms (p.38–40).
  - Treat `cause_code` as a string, not a closed enum: vendors may add new cause codes with Zonal Railway approval. Show `cause_detail` (readable text) where the alert gives it.
- Every duration, interval and % in the spec (feedback windows, repeat/escalation times, maintenance-mode reminders, 15-day average, ±2 %, 20 ms…) is a default the Zonal Railway can change (Annex D §17, "No time limit" allowed). Don't hard-code them in logic.
  - Besides the 23 Annex D §17 values, these are also "configurable from the Application": point/ELB capture rate 20 ms (§4.3.1, §5.8.1), IoT scan interval ≤ 20 ms (§5.7), ±2 % change for analog values (§5.8.1), parameter packet 5 s and health packet 30 min (Annex A p.59–60, Annex B 1.1.7–1.1.8), and the Annex C deviation % (LD/HD) and check durations.
- Screens, filters and table columns follow Annex E (desktop) and Annex G (mobile).
- Login is OTP + device binding (§11.7). One account = one mobile no / email id; one mobile and one desktop per user, Zonal Railway may allow more (§11.8).
- If a change conflicts with the spec, say so before implementing it.

### Spec points checked against the PDF (all 215 pages, 27-11-2026)
These apply to every screen; the page numbers point into the signed PDF.
- **Filter UI (design M04):** pages use `SearchFilterBar` + the Search sheet (`lib/core/widgets/search_filter_sheet.dart`), the `SearchFilter` / `Pick` model (`search_filter.dart`) and the shared fields in `filter_fields.dart` (Alert type, Asset type, Asset number, Cause, Alert status, Alert feedback). Filters per page follow the web designs (W03–W19). Offer "-----" (`allowCombined`, `stationsCombined`) only where results are grouped into totals. The old `FilterBar` stays only on pages not moved yet.
- **Filters (Annex E §5, p.159–160):** one or more values can be selected (multi-select); "All" = every item listed individually; "-----" = all items added together, and the table shows "----" in that column; results appear only after the Search icon is tapped; right-hand filters list only values that fit the left-hand choices; date filters are From date + From time / To date + To time.
- **View options (Annex E):** Alert Summary, Health Summary, Equipment Room History, Asset Detail, Performance: Table / Pie / Bar / Graph. Telemetry Live: Table / Graph / **Circuit** (§11.9: parameters must also be shown in circuit form). Health Live and Equipment Room Live: Table / Pictorial.
- **Annex G headers (p.211–215):** Maintenance mode, RDPMS Health Live, Equipment Room Live and Performance show a "Zone XYZ / Division ABC" header above the table.
- **Annex G wording (p.209–210):** Dashboard cards use Normal / Failed / Predicted. Alert Live cards show the date as `DD-MM-YYYY HH:mm` (e.g. `02-12-2022 19:34`) and buttons Ack · T · PT · F · M. The spec also lists a Remark button; the app leaves it out (decided 30-11-2026) because remarks are entered, and required, in the T/PT/F/M feedback sheet. Ack is a pill (filled primary, then green "Acked"), unlike the round feedback buttons.
- **Rectification placeholder:** `rectification_date_time` is `"-----"` when not rectified (Annex D §10, p.153). Annex E §7.1/§7.2 write `"---"` for the Alert Live / History tables — the spec is inconsistent; use `"-----"` for the field value.
- **Alert History columns (Annex E p.168):** Sr, Zone, Division, Station, Alert Type, Asset Type, Asset Number, Alert status, Cause, Alert Feedback, Incidence D&T, Rectification D&T, Incidence Duration, Alert feedback D&T, Maintainer Name, Designation, Mobile, Remarks. Filters: Zone, Division, Station, Alert type, Asset Type, Asset number, Cause, Alert Feedback, From/To date & time.
- **Alert Summary (Annex E p.169):** same filters without Alert Feedback; columns Total, True, Partially True, % (T+PT)/Total; cleared alerts only.
- **PT feedback (Annex E §7.1, p.160):** the drop-down lists **all** causes (of the alert's asset type and alert type) so the correct one can be picked, plus text remarks.
- **JE/SSE and vendor (Annex D §6–7, Annex E §7.1, §7.4 note):** Alert Live for JE/SSE shows PT/F given by the maintainer for modification; JE/SSE can modify feedback and remarks with own remarks; F/PT go to the vendor for remarks within a configurable time; an icon shows vendor comments and SSE review. (Built as the PT / F review tab for JE/SSE — see Roles; vendor remark entry not built yet.)
- **Analysis by source (§13.8, p.27):** predictive alerts from threshold logics (Annex C) and from AI/ML models must be analysable separately.
- **Live updates (§11.3, Annex D §18):** an event should reach the app normally within 1 minute — live pages must refresh or receive push.
- **In-app manuals (§18.3, p.32):** training manual, video tutorial, installation & commissioning and troubleshooting manuals must be reachable inside the app.
- **Security (§2.5, §11.16):** detect and notify unauthorised access / unknown login attempts; app must pass STQC "safe to host" (OWASP Top 10) — no demo OTPs or test data visible in release builds, tokens in secure storage, sign out on 401.
- **Annex F "Vendor Name" column** belongs to the common-dashboard APIs only; the app's own report pages (Annex E) don't need it.

## Roles and permissions (§11.6, Annex E §1, Annex D §5–§7)
- `UserRole` and its permission checks live in `lib/core/auth/user_role.dart`. The role comes from the login response (`User.role`, parsed with `UserRole.fromCode`); unknown or signed-out = `guest` (least access).
- In widgets, read the role with `context.watchRole()` / the user with `context.watchUser()` (`features/auth/presentation/bloc/auth_context.dart`). Don't read `MockData.userRole` for access decisions.
- Rules — check the permission getter, not the role name:

  | Permission | HQ | Division | Station | Guest |
  |---|---|---|---|---|
  | Live monitoring (Dashboard, Alert Live, Telemetry/Health/Equipment Live) | ✓ | ✓ | ✓ | ✓ |
  | `canViewReports` — History/Summary tabs, Asset, Performance | ✓ | ✓ | ✓ | – |
  | `canControl` — Ack, T/PT/F/M feedback, remarks, activate / clear maintenance mode | – | – | ✓ | – |
  | `canViewMaintenance` — Maintenance mode tab (HQ / Division read-only: active modes only, no Activate / Clear) | ✓ | ✓ | ✓ | – |
  | `UserRole.isFeedbackReviewer` / `context.watchCanReviewFeedback()` — PT / F review tab, JE/SSE final feedback (Station users with designation JE / SE / SSE, e.g. "SSE/Sig") | – | – | JE/SSE only | – |
  | `canOpenAdmin` — Admin page (create / edit / disable users, approve devices, configuration, audit log) | ✓ | ✓ | – | – |
  | `canEnterActualFailures` — Performance → Actual Failure entry | ✓ | ✓ | ✓ | – |

- **Admin page** has three tabs — keep all three: **Users** (M20), **Configuration** (all 23 Annex D §17 parameters; "No time limit" allowed; editable by every user with Admin access — HQ and Division (`AdminScope.canEditConfig` = `UserRole.canOpenAdmin`); every change is written to the audit log) and **Audit log** (Annex D §19; filter Blocked / Warned / Logged).
- **Admin page scope** (`AdminScope`): HQ sees its zone and can create HQ, Division, Station and Guest users; Division sees its division and can create Division, Station and Guest users. Edit / Disable only users of a role the admin can create, never their own account. Create user fields depend on the role (HQ: zone · Division: + division · Station: + station · Guest: + division area, organisation, valid-until).

- Hide what a role can't use (Annex E §1: "UI filtered to show only relevant icons"). When only one tab of a page is left, drop the tab bar. Pages a role must not open also guard themselves (see `AdminPage`).
- Spec gaps, decided for this app: the spec mentions "Admin" (Annex D §17, §19, Annex E §13) but defines only HQ / Division / Station / Guest. **"Admin" is not a separate role**: it means HQ and Division users using the Admin page, because they "assign users" (§11.6). There is no `UserRole.admin`; an old `"Admin"` role text from the API is read as HQ. "Control functions" = feedback, remarks, maintenance mode. **JE/SSE are Station-level users** identified by designation (JE / SE / SSE); they get the **PT / F review** tab in Alerts (layout: W08 fields in mobile card style): stages Awaiting vendor → Awaiting JE/SSE review → Closed; JE/SSE gives the final T/PT/F/M with remarks, which becomes `RdpmsAlert.effectiveFeedback` (used by History and Summary, Annex D §6, §8). Not built yet: vendor remark entry (vendor has no app role), and the §17 #4–#7 time windows.
- **Jurisdiction** (`lib/core/auth/jurisdiction.dart`, Annex G note 2): `App` provides the signed-in user's `Jurisdiction` (HQ: zone · Division: zone + division · Station: zone + division + station · Guest: zone + division) through `JurisdictionScope`; read it with `Jurisdiction.of(context)`. `FilterBar` offers only places inside the jurisdiction and reports the jurisdiction filter on first build. **Filters are never locked or hidden**: a level fixed by the jurisdiction stays an open drop-down that lists only the user's own value, without "All" (decided 01-12-2026). **Every filter field is a drop-down, never chips**; fields that allow several values use the multi-select drop-down in the Search sheet (check boxes, Annex E §5). Any other Zone / Division / Station picker or list must filter with `jurisdiction.allowsStation(sc)` — never list `MockData.zones` / `MockData.assets` stations unfiltered.
- **Mock users** (`LoginResponseModel.mockUsers`, password `Test@123`, OTP `123456`): `HQ001` Head Quarter · `DIV001` Division · `EMP001` Station (ESM) · `SSE001` Station (SSE/Sig, sees PT / F review) · `GUEST001` Guest. Wrong id/password → "Invalid User ID or password".

## API errors
- `ApiClient` turns every Dio error into a `NetworkException` / `ServerException` with a real cause (wrong host, refused, timeout, 4xx/5xx). Repositories map them to `Failure`s and also catch parse errors, so the UI never hangs.
- Show error text through `ErrorMessages.pick(detail, generic)` (`lib/core/error/error_messages.dart`): technical detail in debug builds, a generic message in release. Messages the server sends on purpose (e.g. "Invalid password") are shown in every build.

## Architecture
Clean Architecture + BLoC, organised by feature:
- `lib/core/` — auth (`UserRole`), constants, error (exceptions/failures/`ErrorMessages`), network (Dio `ApiClient`, endpoints), routes (go_router), storage, theme, usecase base, utils, shared widgets, mock data (`lib/core/mock/` — UI-only data until each API is connected).
- `lib/features/<feature>/{data,domain,presentation}` — data: datasources, models, repository impl; domain: entities, abstract repositories, use cases; presentation: bloc, pages, widgets.
- **Bloc only, no Cubits.** One file set per screen in `presentation/bloc/`: `<name>_bloc.dart` + `<name>_event.dart` + `<name>_state.dart` (event and state are `part of` the bloc). Every API call starts from an event the UI adds; the UI changes only from the state. Events are a `sealed` Equatable class; the state is one Equatable class with a `BlocStatus status` (`lib/core/bloc/bloc_status.dart`), the data, `error` and `copyWith`. Commands (Ack, feedback, save…) put their result in the state (`actionStatus` / `actionError`) and the page reacts with `BlocListener` — never return a result to the widget. Template: `features/dashboard/presentation/bloc/`.
- Dependency rule: presentation → domain ← data. BLoCs call only use cases. Repositories return `Either<Failure, T>` (fpdart).
- Register every new class in `lib/injection_container.dart` (get_it).

## Tests
- **Don't write, update or run tests.** Focus only on app code in `lib/`. Don't add or change files under `test/`, and don't run `flutter test`, unless the user asks for it.

## Commands
- `flutter analyze` — must report no issues in `lib/`
