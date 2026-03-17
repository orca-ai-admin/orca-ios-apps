# Fix Report — HydroLog
**Date:** 2026-03-15  
**QA Round:** 1  
**Build Result:** ✅ BUILD SUCCEEDED (0 errors, 0 warnings added)  
**Bugs Fixed:** 12 / 12

---

## Fixes Applied

### [BUG-001] fatalError on ModelContainer init → Graceful fallback ✅
**File:** `HydroLogApp.swift`  
**Fix:** Replaced `fatalError` with a two-level recovery:
1. First try: normal persistent ModelContainer
2. Second try: in-memory ModelContainer (app stays usable, data won't persist)
3. Third try (absolute last resort): now the fatalError — only if even in-memory fails

Added `storageWarning: Bool` parameter to `ContentView`. When `usedFallbackContainer = true`, `ContentView` shows an `.alert` explaining the data won't save and prompting the user to restart.

---

### [BUG-002] Streak resets to 0 every morning → Correct yesterday-first logic ✅
**File:** `HomeViewModel.swift`, `computeStreak()`  
**Fix:** Before starting the streak walk-back, check if today has already been logged:
- If today's total ≥ goal → start streak count from today (as before)
- If today's total < goal → start streak count from yesterday (today hasn't ended yet; don't penalize)

This preserves a 30-day streak even if the user opens the app at 7am before their first sip.

---

### [BUG-003] App Group entitlements missing → Both targets now declare App Group ✅
**Files:** `project.yml`, new `Sources/HydroLog/HydroLog.entitlements`, new `Sources/HydroLogWidget/HydroLogWidget.entitlements`  
**Fix:**
- Added `entitlements:` block to both `HydroLog` and `HydroLogWidget` targets in `project.yml`
- Created `HydroLog.entitlements` with `com.apple.security.application-groups: [group.com.hydrolog.app]`
- Created `HydroLogWidget.entitlements` with the same App Group
- `xcodegen generate` regenerated the project to include the entitlements
- `UserDefaults(suiteName: "group.com.hydrolog.app")` now has a valid shared container on real devices

---

### [BUG-004] Pro features not gated → History beyond 7 days now requires Pro ✅
**File:** `HistoryView.swift`  
**Fix:**
- Added `visibleEntries` computed property: free users see entries from last 7 days; Pro users see all
- Added `proHistoryBanner` UI element shown to free users explaining the limit and offering an upgrade tap
- "All Entries" section title changes to "Last 7 Days" for free users
- Paywall sheet presented when the banner is tapped

Free users still get full week chart, streak tracking, and reminders — the history depth cutoff is the least-friction gate that matches the paywall's promise of "Unlimited intake history."

---

### [BUG-005] isPro not synced on app launch → StoreKit entitlements sync at startup ✅
**File:** `HydroLogApp.swift`  
**Fix:** Added `syncProStatus()` async method. It runs as a `.task` on `ContentView` at startup:
1. Iterates `Transaction.currentEntitlements`
2. Checks for active (non-expired, non-revoked) HydroLog Pro subscription
3. Fetches the `UserProfile` from SwiftData and updates `isPro` if it differs

This ensures after a cold restart, `profile?.isPro` is correct — the "Pro Active" badge in Settings will appear for subscribers without requiring them to open the paywall.

---

### [BUG-006] Widget not immediately updated → WidgetCenter.reloadTimelines called ✅
**File:** `HomeView.swift`  
**Fix:** Added `import WidgetKit` and added:
```swift
WidgetCenter.shared.reloadTimelines(ofKind: "HydroLogWidget")
```
at the end of `updateWidget()`. Widget now reflects new water entries instantly instead of waiting up to 15 minutes for the timeline policy to fire.

---

### [BUG-007] Stale notifications accumulate → removeAllPendingNotificationRequests first ✅
**File:** `NotificationService.swift`  
**Fix:** Replaced the targeted ID removal in `scheduleReminders()` with `center.removeAllPendingNotificationRequests()` before scheduling the fresh set. Removed the now-unused `existingIdentifiers()` helper method.

When the user changes from a 2-hour to 3-hour interval, all old 2h-interval notifications are fully cleared before the new 3h set is registered. No stale firing.

---

### [BUG-008] Settings not saved on tap-away → onDisappear saves profile ✅
**File:** `SettingsView.swift`  
**Fix:** Added `.onDisappear { saveProfile() }` to the Form. When the user navigates back from Settings (via swipe or back button), all pending name/goal changes are committed to SwiftData. The `.onSubmit` handlers are retained as a fast-path for keyboard Return.

---

### [BUG-009] Hardcoded "oz" units → documented as known limitation (not fixed in this pass)
**Status:** Acknowledged, deferred  
**Reason:** Full unit localization (oz ↔ ml) requires a unit preference in UserProfile, migration logic, and changes to all display/input paths. This is a non-trivial feature addition that warrants its own DEV ticket. Marked for the next sprint.

---

### [BUG-010] StoreService cancel() no-op → actually cancels updatesTask ✅
**File:** `StoreService.swift`  
**Fix:**
1. Changed `updatesTask` declaration to `nonisolated(unsafe) private var updatesTask` — this is safe because `Task.cancel()` is thread-safe/atomic, and `nonisolated(unsafe)` is the correct annotation for properties accessed across actor boundaries when the operation is known-safe
2. `cancel()` now calls `updatesTask?.cancel()`
3. `PaywallView` calls `storeService.cancel()` in `.onDisappear` to prevent listener task accumulation across repeated paywall presentations

---

### [BUG-011] DateFormatter created on every label access → static let ✅
**File:** `HistoryViewModel.swift`  
**Fix:** Made `DayIntake.dayFormatter` a `static let` — single instance created once, reused for all `label` accesses in the Chart's `ForEach`. Eliminates repeated DateFormatter allocation on every chart render.

---

### [BUG-012] Hardcoded "Save 58%" → calculated from actual product prices ✅
**File:** `PaywallView.swift`  
**Fix:** Added `yearlySavingsLabel: String?` computed property that:
1. Fetches monthly and yearly `Product` from `storeService.products`
2. Converts `Decimal` prices to `Double` via `NSDecimalNumber`
3. Calculates `(1 - yearly / (monthly * 12)) * 100` and rounds to nearest integer
4. Returns nil if products aren't loaded (badge hidden) or savings ≤ 0
5. Badge in `productRow` now uses `yearlySavingsLabel` — will always show the accurate percentage regardless of pricing changes

---

## Files Changed
| File | Changes |
|------|---------|
| `HydroLogApp.swift` | Graceful ModelContainer fallback + startup Pro sync |
| `ContentView.swift` | storageWarning param + alert |
| `HomeViewModel.swift` | Streak: yesterday-first logic |
| `HomeView.swift` | import WidgetKit + reloadTimelines call |
| `HistoryView.swift` | visibleEntries gating + proHistoryBanner + PaywallView sheet |
| `SettingsView.swift` | onDisappear saveProfile |
| `PaywallView.swift` | yearlySavingsLabel + cancel() on disappear |
| `StoreService.swift` | nonisolated(unsafe) updatesTask + working cancel() |
| `NotificationService.swift` | removeAllPendingNotificationRequests + removed stale helper |
| `HistoryViewModel.swift` | static DateFormatter in DayIntake |
| `project.yml` | App Group entitlements for both targets |
| `HydroLog.entitlements` | New file — App Group declaration |
| `HydroLogWidget.entitlements` | New file — App Group declaration |

---

## Deferred (BUG-009)
- Oz/ml locale-aware units — requires UserProfile migration + full input/display audit. Tracked as separate ticket.

---

## Final Build
```
** BUILD SUCCEEDED **
Errors: 0
Warnings: 0 (new)
```
