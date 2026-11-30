# GearTrack – Sports Gear & Locker Equipment Tracker

**GearTrack** is a native iOS 17+ mobile application built with **Swift**, **SwiftUI**, **SwiftData**, and **LocalAuthentication** following strict **MVVM (Model–View–ViewModel)** architecture. Designed for iPhone (Portrait orientation), it enables coaches, athletes, and equipment managers to track sports gear readiness, storage lockers, maintenance notes, and condition statuses locally on-device.

---

## Key Features

1. **Biometric & Manual Authentication (`LoginView`, `BiometricLoginView`, `BiometricService`)**
   - Uses Apple's `LocalAuthentication` (`LAContext`) to check device biometry availability (`Face ID` / `Touch ID`) and evaluate `.deviceOwnerAuthenticationWithBiometrics`.
   - Surfaces real `LAError` states (not enrolled, locked out, cancelled, passcode not set, unavailable).
   - Includes validated email/password fallback and quick-fill demo credentials (`coach@geartrack.app` / `GearTrack123`).
   - Supports logout and biometric toggle in Profile settings.

2. **Dynamic Dashboard (`DashboardView`, `GearStatisticsCard`, `RecentGearView`, `MaintenanceSummaryView`)**
   - Branded header with `GearLogo`, welcome greeting, live date, interactive Equipment Alerts bell sheet, and quick profile shortcut.
   - Four real-time statistics cards computed from SwiftData: **Total Gear Items**, **Ready to Use**, **Needs Maintenance**, and **Loaned Out** (tapping jumps directly to the filtered Gear list).
   - Quick Actions: **Add New Gear**, **View All Gear**, and **Manage Lockers**.
   - **Recently Added Gear** horizontal feed and **Maintenance Required** alert list.

3. **Equipment Inventory Management (`GearListView`, `AddGearView`, `GearDetailView`, `EditGearView`, `GearRowView`)**
   - List and Grid layout toggle using reusable `GearRowView` and `GearCard` components.
   - Sorting options: **Recently Added**, **Name A–Z**, and **Purchase Date**.
   - Complete CRUD with field validation (empty equipment name, missing sport category, missing storage location/locker number), `PhotosPicker` image selection with automatic JPEG compression, and delete confirmation alerts.

4. **Dynamic Search & Filtering (`SearchFilterView`, `SearchViewModel`)**
   - Real-time search across equipment name, brand, storage location, and locker number.
   - Filter chips for **All Categories**, **Cricket**, **Football**, **Tennis**, **Cycling**, **Gym**, plus **Ready**, **Needs Repair**, **Loaned Out**, and **Clear Filters**.

5. **Condition Status Tracking (`GearCondition`, `ConditionBadge`)**
   - Tracks **Ready** (Green), **Needs Repair** (Red), and **Loaned Out** (Orange).
   - Updates Dashboard metrics and Maintenance Alerts immediately upon explicit user action.

6. **Locker Management (`LockerListView`, `LockerDetailView`, `LockerViewModel`)**
   - Displays all storage lockers with locker name, locker number, zone, capacity progress bar, item count, and empty locker states.
   - Create lockers, update locker locations (automatically keeping connected gear records synchronized), assign equipment to lockers, and unassign gear safely.

7. **Profile & Settings (`ProfileView`)**
   - Displays user name, email, role badge, initials avatar, inventory snapshot, biometric login toggle, profile editing, app version, and logout confirmation.

8. **Local Data Persistence (`StorageService`, SwiftData)**
   - Uses `SwiftData` (`SportsGear` and `LockerLocation` models with relational integrity) and `UserDefaults` for user profile and biometric preferences.
   - Seeds sample lockers and equipment only on first launch (`geartrack.data.seeded_v1`); all user edits and deletions persist across restarts.

---

## Project Architecture (MVVM)

```text
GearTrack/
├── GearTrack.xcodeproj/              # Xcode project, workspace, and shared scheme
├── Info.plist                        # Portrait-only iPhone config + NSFaceIDUsageDescription
├── README.md                         # Documentation & setup guide
├── App/
│   ├── GearTrackApp.swift            # @main entry point & SwiftData ModelContainer
│   └── AppState.swift                # Observable session, active tab, and filter routing
├── Models/
│   ├── User.swift                    # User profile model
│   ├── SportsGear.swift              # @Model equipment entity
│   ├── SportCategory.swift           # Cricket, Football, Tennis, Cycling, Gym
│   ├── GearCondition.swift           # Ready, Needs Repair, Loaned Out
│   └── LockerLocation.swift          # @Model locker entity with gear relationship
├── ViewModels/
│   ├── AuthenticationViewModel.swift # Credential validation, biometrics, logout
│   ├── DashboardViewModel.swift      # Live statistics & maintenance/loan summaries
│   ├── GearViewModel.swift           # Sorting, CRUD coordination, delete alerts
│   ├── SearchViewModel.swift         # Live keyword, sport, and condition filtering
│   └── LockerViewModel.swift         # Locker CRUD & equipment assignment
├── Services/
│   ├── BiometricService.swift        # Real Apple LocalAuthentication wrapper
│   ├── StorageService.swift          # SwiftData container, UserDefaults, image compression, seeding
│   └── GearManagementService.swift   # Validation, CRUD, locker sync, statistics logic
├── Views/
│   ├── Authentication/               # LoginView, BiometricLoginView
│   ├── Dashboard/                    # DashboardView, GearStatisticsCard, RecentGearView, MaintenanceSummaryView
│   ├── Gear/                         # GearListView, AddGearView, GearDetailView, EditGearView, GearRowView
│   ├── Search/                       # SearchFilterView
│   ├── Locker/                       # LockerListView, LockerDetailView
│   ├── Profile/                      # ProfileView
│   └── Components/                   # CustomButton, CustomTextField, ConditionBadge, GearCard,
│                                     # GearThumbnailView, GearFormContent, EmptyStateView,
│                                     # BottomNavigationBar, MainTabView
├── Resources/
│   └── Assets.xcassets/              # AppIcon (1024x1024), GearLogo, AccentColor,
│                                     # thumb_cricket, thumb_football, thumb_tennis, thumb_cycling, thumb_gym
└── Utilities/
    ├── AppColors.swift               # Deep Navy (#0B1D3A), Electric Blue (#1E88E5), Lime Green (#84CC16)
    ├── AppConstants.swift            # Layout tokens, validation limits, storage keys, demo credentials
    └── DateExtensions.swift          # Header, medium, short, and relative date helpers
```

---

## Setup & Execution Instructions

> **Environment Note:** This project was authored and packaged on Windows. Native iOS compilation (`SwiftUI`, `SwiftData`, `LocalAuthentication`) and iOS Simulator / device execution require **macOS** with **Xcode 15.0 or newer**.

1. Extract `GearTrack_Project.zip` on a Mac.
2. Open `GearTrack/GearTrack.xcodeproj` in **Xcode 15+** (macOS).
3. Select the **GearTrack** scheme and an **iPhone** destination (iOS 17.0+ Simulator or physical iPhone).
4. Press **Cmd + R** (`Product > Run`) to build and launch the app.
5. **Testing Biometrics on Simulator:**
   - In the iOS Simulator menu bar, select **Features > Face ID > Enrolled**.
   - Tap **Sign In with Face ID** on `LoginView`, then trigger **Features > Face ID > Matching Face** (or **Non-matching Face** to test failure handling).
6. **Testing Manual Login:**
   - Tap **Use Demo** on the login screen (or enter `coach@geartrack.app` / `GearTrack123`) and tap **Sign In**.
