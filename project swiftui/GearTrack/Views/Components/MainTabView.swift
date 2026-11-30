import SwiftUI

/// Root authenticated container pairing the active tab view with GearTrack's custom bottom navigation bar.
struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var bindableState = appState

        ZStack(alignment: .bottom) {
            Group {
                switch appState.selectedTab {
                case .home:
                    DashboardView()
                case .gear:
                    GearListView()
                case .lockers:
                    LockerListView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomNavigationBar(selectedTab: $bindableState.selectedTab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
