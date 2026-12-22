# Cadence

A quiet, native macOS subscription tracker built with **Swift**, **SwiftUI**, and **AppKit** (menu bar first, full desktop dashboard, local JSON storage, and native `UserNotifications`).

## Features

- **Menu Bar Indicators (4 States):** Normal calendar icon, Upcoming amber dot + count (3–7 days), Urgent soft-red pill (0–2 days), and Overdue critical pill.
- **Menu Bar Popover (`388px`):** Calm summary strip (`Active` / `Due soon` / `Monthly`), chronological upcoming renewals, and an **Urgent** focus view with inline `Review` and `Snooze` actions.
- **Desktop Dashboard:** Persistent `220px` sidebar with **Overview**, **All Subscriptions**, **Upcoming Renewals**, **Expired / Cancelled**, and **Settings**.
- **Analytics:** 6-month recurring expense trend bar chart, category distribution breakdown, upcoming alerts, and recent activity feed.
- **Full CRUD & History:** Add/Edit macOS sheet with auto-suggested brand logos, 6 billing frequencies (including custom day intervals), custom reminder timings, renewal history, cancel/reactivate, and delete confirmation.
- **Native Notifications:** `UNUserNotificationCenter` banners with `View details`, `Snooze`, and `Dismiss` actions.
- **Light & Dark Mode:** Follows exact Pine Teal (`#256A59` / `#5ED4B2`) design tokens with System / Light / Dark override.
- **Local-First Storage:** All data persists to `~/Library/Application Support/Cadence/subscriptions.json` — no cloud sync or telemetry.

## Build & Run

Requires macOS 14+ and Swift 5.9+ (Command Line Tools or Xcode).

```bash
# Build & package into build/Cadence.app
./scripts/build-app.sh debug   # or: release

# Launch the app
open build/Cadence.app

# Build a shareable drag-and-drop installer DMG (build/Cadence-1.4.2.dmg)
./scripts/build-dmg.sh
```

> **Sharing note:** Because the app is ad-hoc signed (not Apple-notarized), macOS Gatekeeper will block it on another Mac until the recipient either opens it via **System Settings → Privacy & Security → Open Anyway**, or runs:
> ```bash
> xattr -dr com.apple.quarantine /Applications/Cadence.app
> ```

> **Note for Command Line Tools (macOS 27.2):** `scripts/build-app.sh` automatically selects `MacOSX26.5.sdk` when `xcode-select` points to Command Line Tools, because the macOS 27.2 SDK's `SwiftUI` macro plugin (`SwiftUIMacros`) ships only with full Xcode.

## Keyboard Shortcuts

- `⌘N` — Add subscription
- `⌘,` — Settings
- `⌘1`–`⌘5` — Switch sidebar tabs
- `⌘W` — Close dashboard window (keeps running in the menu bar)
- `⌘Q` — Quit Cadence
