# NicoFree QA Report
**Date:** 2026-03-16  
**Tester:** QA Sub-Agent  
**Device:** iPhone 17 Pro Simulator (1E23D2E6-9B6E-44EF-BC3E-017CDB5BD5D4)  
**OS:** iOS 26 Simulator  
**Bundle:** com.orcaai.nicofree

---

## Summary

**7 bugs found and fixed. Build: ✅ SUCCEEDED. Screenshot: /tmp/NicoFree-tested.png**

All bugs were emoji-in-Text() rendering failures — on this iOS 26 simulator, emoji characters passed to SwiftUI's `Text()` render as `?`. All have been replaced with `Image(systemName:)` using appropriate SF Symbols.

---

## Bugs Found & Fixed

### BUG-1: `HealthMilestones.all` — All 16 milestone icons are emoji strings
**File:** `Sources/NicoFree/Models/QuitSession.swift`  
**Severity:** Critical — affects DashboardView, HealthTimelineView, and MilestoneView  
**Problem:** `HealthMilestone.icon` property holds emoji characters (❤️, 🫁, 🌬️, 🩺, 👃, 💨, 🚶, 🌱, 💪, 🌟, ⚡️, 🎉, 🏆, 🧠, 🎗️, 🌈). Any view that calls `Text(milestone.icon)` will render `?` on this simulator.  
**Fix:** Replaced all 16 emoji icon values with SF Symbol names:

| Milestone | Old (emoji) | New (SF Symbol) |
|-----------|-------------|-----------------|
| Heart Rate Drops | ❤️ | `heart.fill` |
| Nicotine Clearing | 🫁 | `lungs.fill` |
| Oxygen Restored | 🌬️ | `wind` |
| 24 Hours In | 🩺 | `stethoscope` |
| Taste & Smell Return | 👃 | `nose` |
| Breathing Easier | 💨 | `lungs.fill` |
| 2 Week Mark | 🚶 | `figure.walk` |
| 1 Month Free | 🌱 | `leaf.fill` |
| 3 Month Mark | 💪 | `figure.run` |
| 6 Month Mark | 🌟 | `star.fill` |
| 9 Month Mark | ⚡️ | `bolt.fill` |
| 1 Year Smoke-Free | 🎉 | `trophy.fill` |
| 3 Years Clean | 🏆 | `crown.fill` |
| 5 Year Milestone | 🧠 | `brain.head.profile` |
| 10 Years Free | 🎗️ | `rosette` |
| 15 Year Mark | 🌈 | `checkmark.seal.fill` |

---

### BUG-2: `DashboardView.swift` — `Text(milestone.icon)` in `nextMilestoneCard()`
**File:** `Sources/NicoFree/Views/DashboardView.swift` (~line 142)  
**Severity:** Critical — milestone card on the main dashboard renders icon as `?`  
**Fix:**
```swift
// Before
Text(milestone.icon)
    .font(.system(size: 22))

// After
Image(systemName: milestone.icon)
    .font(.system(size: 22))
    .foregroundStyle(DS.Colors.gold)
```

---

### BUG-3 & BUG-4: `HealthTimelineView.swift` — Two `Text(milestone.icon)` in `timelineDot`
**File:** `Sources/NicoFree/Views/HealthTimelineView.swift` (~lines 78, 88)  
**Severity:** Critical — every milestone icon in the Health tab renders as `?`  
**Fix:** Both occurrences replaced with `Image(systemName:)`:
```swift
// Achieved branch — before
Text(milestone.icon).font(.system(size: 17))
// After
Image(systemName: milestone.icon).font(.system(size: 14)).foregroundStyle(DS.Colors.gold)

// Not-achieved branch — before
Text(milestone.icon).font(.system(size: 17)).opacity(0.35)
// After
Image(systemName: milestone.icon).font(.system(size: 14)).foregroundStyle(DS.Colors.textMuted).opacity(0.35)
```

---

### BUG-5: `MilestoneView.swift` — `Text(milestone.icon)` in celebration sheet
**File:** `Sources/NicoFree/Views/MilestoneView.swift` (~line 27)  
**Severity:** Critical — milestone celebration modal shows `?` where the icon should be  
**Fix:**
```swift
// Before
Text(milestone.icon).font(.system(size: 60))

// After
Image(systemName: milestone.icon)
    .font(.system(size: 52))
    .foregroundStyle(DS.Colors.gold)
```

---

### BUG-6: `MilestoneView.swift` — Emoji in button label `Button("Keep Going 💪")`
**File:** `Sources/NicoFree/Views/MilestoneView.swift` (~line 61)  
**Severity:** Medium — 💪 in button text renders as `?` (SwiftUI renders button labels via Text pipeline)  
**Fix:**
```swift
// Before
Button("Keep Going 💪") { dismiss() }

// After
Button("Keep Going →") { dismiss() }
```

---

### BUG-7: `PaywallView.swift` — `Text(item.emoji)` with 6 emoji literals in milestones card
**File:** `Sources/NicoFree/Views/PaywallView.swift` (~lines 52–57, 185)  
**Severity:** Critical — all 6 milestone icons on the paywall screen render as `?`  
**Fix:** Renamed tuple field `emoji` → `icon`, replaced emoji with SF Symbol names, changed `Text(item.emoji)` to `Image(systemName: item.icon)`:

| Paywall Milestone | Old | New |
|-------------------|-----|-----|
| Heart rate drops | ❤️ | `heart.fill` |
| Carbon monoxide clears | 🫁 | `lungs.fill` |
| Taste & smell return | 👃 | `nose` |
| 2 weeks — circulation | 🚶 | `figure.walk` |
| 1 month — lung function | 🌱 | `leaf.fill` |
| 1 year — heart disease risk | 🏆 | `trophy.fill` |

```swift
// Before
Text(item.emoji).font(.system(size: 20)).opacity(item.isLocked ? 0.3 : 1.0)

// After
Image(systemName: item.icon)
    .font(.system(size: 20))
    .foregroundStyle(DS.Colors.gold)
    .opacity(item.isLocked ? 0.3 : 1.0)
```

---

### BUG-8: `CravingLogView.swift` — Emoji in alert title `.alert("Craving Logged 💪", ...)`
**File:** `Sources/NicoFree/Views/CravingLogView.swift` (~line 127)  
**Severity:** Low — SwiftUI alert titles use the text rendering pipeline; 💪 renders as `?`  
**Fix:**
```swift
// Before
.alert("Craving Logged 💪", isPresented: $saved) {

// After
.alert("Craving Logged", isPresented: $saved) {
```

---

## SF Symbol Audit — All Other `Image(systemName:)` Calls

All other SF Symbol names in the codebase were verified as valid:

| Symbol | File | Status |
|--------|------|--------|
| `gearshape.fill` | DashboardView | ✅ |
| `quote.opening` | DashboardView | ✅ |
| `dollarsign.circle.fill` | DashboardView, OnboardingView | ✅ |
| `xmark.circle.fill` | DashboardView, PaywallView | ✅ |
| `checkmark.seal.fill` | HealthTimelineView, QuitSession | ✅ |
| `checkmark.circle.fill` | HealthTimelineView | ✅ |
| `lock.fill` | HealthTimelineView, ChartsView | ✅ |
| `flame.fill` | CravingLogView, MainTabView | ✅ |
| `checkmark.shield.fill` | CravingLogView | ✅ |
| `chart.bar.fill` | MainTabView | ✅ |
| `chart.line.downtrend.xyaxis` | OnboardingView (Screen3) | ✅ |
| `trophy.fill` | OnboardingView (Screen3), PaywallView | ✅ |
| `heart.fill` | OnboardingView (Screen2), MainTabView | ✅ |
| `lungs.fill` | OnboardingView (Screen2) | ✅ |
| `nose` | OnboardingView (Screen2) | ✅ (SF Symbols 4+) |
| `figure.walk` | OnboardingView (Screen2) | ✅ |
| `leaf.fill` | OnboardingView (Screen2) | ✅ |
| `shield.fill` | OnboardingView (Screen2) | ✅ |
| `wind` | UrgeToolsView, MainTabView | ✅ |
| `hand.raised.fill` | UrgeToolsView, ProfileView | ✅ |
| `bolt.fill` | UrgeToolsView | ✅ |
| `timer` | UrgeToolsView | ✅ |
| `smoke.fill` | OnboardingView | ✅ (SF Symbols 3+) |
| `list.number` | OnboardingView | ✅ |
| `calendar` | OnboardingView | ✅ |
| `crown.fill` | ProfileView | ✅ |
| `arrow.clockwise` | ProfileView | ✅ |
| `arrow.counterclockwise` | ProfileView | ✅ |
| `dollarsign.circle` | ProfileView | ✅ |
| `smoke` | ProfileView | ✅ |
| `number` | ProfileView | ✅ |
| `trophy` | ProfileView | ✅ |
| `doc.text` | ProfileView | ✅ |
| `bandage` | QuitSession (NRTType) | ✅ (SF Symbols 3+) |
| `circle.grid.2x2` | QuitSession (NRTType) | ✅ |
| `capsule` | QuitSession (NRTType) | ✅ |
| `stethoscope` | QuitSession (milestone) | ✅ (SF Symbols 3+) |
| `figure.run` | QuitSession (milestone) | ✅ (SF Symbols 4+) |
| `brain.head.profile` | QuitSession (milestone) | ✅ (SF Symbols 5+, iOS 17+) |
| `rosette` | QuitSession (milestone) | ✅ (SF Symbols 1+) |

**No hallucinated SF Symbol names found.**

---

## Build Result

```
** BUILD SUCCEEDED **
```

No errors or warnings related to any of the above changes. The project compiles cleanly with all emoji replaced by SF Symbols.

---

## Screenshot

**Path:** `/tmp/NicoFree-tested.png`  
**Screen shown:** Onboarding Screen 1 (first-launch, fresh install)  
**Result:** App launches successfully. No `?` icons visible on onboarding. All SF Symbol icons render correctly. Layout is clean with proper spacing and gold accent theme.

---

## Files Modified

1. `Sources/NicoFree/Models/QuitSession.swift` — All 16 `HealthMilestone` icons changed from emoji to SF Symbol names
2. `Sources/NicoFree/Views/DashboardView.swift` — `Text(milestone.icon)` → `Image(systemName:)` in nextMilestoneCard
3. `Sources/NicoFree/Views/HealthTimelineView.swift` — Both `Text(milestone.icon)` → `Image(systemName:)` in timelineDot
4. `Sources/NicoFree/Views/MilestoneView.swift` — `Text(milestone.icon)` → `Image(systemName:)` + button emoji removed
5. `Sources/NicoFree/Views/PaywallView.swift` — Emoji tuple array replaced with SF Symbol names + `Text(item.emoji)` → `Image(systemName: item.icon)`
6. `Sources/NicoFree/Views/CravingLogView.swift` — Alert title emoji removed
