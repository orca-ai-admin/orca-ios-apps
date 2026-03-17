import SwiftUI
import StoreKit

struct SettingsView: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(StoreViewModel.self)   private var storeVM
    @State private var showPaywall = false
    @State private var showTimePicker = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()
                settingsList
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(DS.Colors.textFaint)
                            .font(.system(size: 14))
                        Text("Settings")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textMain)
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView().environment(storeVM)
            }
            .sheet(isPresented: $showTimePicker) {
                TimePickerSheet().environment(vm)
            }
        }
    }

    private var settingsList: some View {
        List {
            // Subscription
            Section {
                if storeVM.isPremium {
                    HStack(spacing: DS.Space.sm) {
                        Image(systemName: "leaf.fill")
                            .foregroundStyle(DS.Colors.green)
                        Text("GratitudeLog Pro Active")
                            .font(DS.Fonts.subhead)
                            .foregroundStyle(DS.Colors.textMain)
                        Spacer()
                        Text("✓")
                            .foregroundStyle(DS.Colors.green)
                    }
                } else {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: DS.Space.sm) {
                            Image(systemName: "leaf.fill")
                                .foregroundStyle(DS.Colors.gold)
                            Text("Grow Your Garden — Upgrade to Pro")
                                .font(DS.Fonts.subhead)
                                .foregroundStyle(DS.Colors.gold)
                        }
                    }
                }
            } header: {
                Text("SUBSCRIPTION")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
                    .tracking(1)
            }
            .listRowBackground(DS.Colors.card)

            // Notifications
            Section {
                Toggle(isOn: Binding(
                    get: { vm.notificationEnabled },
                    set: { on in on ? vm.requestNotificationPermission() : vm.disableNotifications() }
                )) {
                    HStack(spacing: DS.Space.sm) {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(DS.Colors.amber)
                        Text("Evening Reminder")
                            .foregroundStyle(DS.Colors.textMain)
                    }
                }
                .tint(DS.Colors.gold)

                if vm.notificationEnabled {
                    Button {
                        showTimePicker = true
                    } label: {
                        HStack {
                            Text("Reminder Time")
                                .foregroundStyle(DS.Colors.textMain)
                            Spacer()
                            Text(formattedTime)
                                .foregroundStyle(DS.Colors.gold)
                        }
                    }
                }
            } header: {
                Text("NOTIFICATIONS")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
                    .tracking(1)
            } footer: {
                Text("\"Time to count your blessings\" — delivered each evening.")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
            }
            .listRowBackground(DS.Colors.card)

            // About
            Section {
                HStack {
                    Text("Version")
                        .foregroundStyle(DS.Colors.textMain)
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(DS.Colors.textFaint)
                }

                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/gratitudelog/privacy") {
                    Link(destination: url) {
                        HStack {
                            Text("Privacy Policy").foregroundStyle(DS.Colors.textMain)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 11))
                                .foregroundStyle(DS.Colors.textFaint)
                        }
                    }
                }

                if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/gratitudelog/terms") {
                    Link(destination: url) {
                        HStack {
                            Text("Terms of Use").foregroundStyle(DS.Colors.textMain)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 11))
                                .foregroundStyle(DS.Colors.textFaint)
                        }
                    }
                }

                Button {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                        SKStoreReviewController.requestReview(in: scene)
                    }
                } label: {
                    HStack(spacing: DS.Space.sm) {
                        Image(systemName: "star.fill").foregroundStyle(DS.Colors.gold)
                        Text("Rate GratitudeLog").foregroundStyle(DS.Colors.textMain)
                    }
                }
            } header: {
                Text("ABOUT")
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
                    .tracking(1)
            }
            .listRowBackground(DS.Colors.card)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private var formattedTime: String {
        var c = DateComponents(); c.hour = vm.notificationHour; c.minute = vm.notificationMinute
        let d = Calendar.current.date(from: c) ?? Date()
        let f = DateFormatter(); f.timeStyle = .short
        return f.string(from: d)
    }
}

// MARK: - Time Picker Sheet

private struct TimePickerSheet: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTime = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()
                DatePicker("Reminder Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .padding()
            }
            .navigationTitle("Reminder Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cal = Calendar.current
                        vm.notificationHour   = cal.component(.hour,   from: selectedTime)
                        vm.notificationMinute = cal.component(.minute, from: selectedTime)
                        vm.scheduleNotification()
                        dismiss()
                    }
                    .foregroundStyle(DS.Colors.gold)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textSub)
                }
            }
            .onAppear {
                var c = DateComponents()
                c.hour   = vm.notificationHour
                c.minute = vm.notificationMinute
                selectedTime = Calendar.current.date(from: c) ?? Date()
            }
        }
    }
}
