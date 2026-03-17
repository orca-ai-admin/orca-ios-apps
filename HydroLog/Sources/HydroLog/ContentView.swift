import SwiftUI
import SwiftData

struct ContentView: View {
    var storageWarning: Bool = false

    @Query private var profiles: [UserProfile]
    @State private var onboardingDone: Bool = false
    @State private var showStorageAlert: Bool = false

    var body: some View {
        Group {
            if let profile = profiles.first, profile.onboardingCompleted {
                MainTabView()
            } else if onboardingDone {
                MainTabView()
            } else {
                OnboardingView {
                    onboardingDone = true
                }
            }
        }
        .onAppear {
            if storageWarning { showStorageAlert = true }
        }
        .alert("Storage Issue", isPresented: $showStorageAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("HydroLog couldn't access your saved data and is running in temporary mode. Restart the app to resolve this.")
        }
    }
}
