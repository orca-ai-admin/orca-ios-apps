import SwiftUI

// MARK: - SF Symbol Picker
// Curated list of icons relevant to habits and productivity

struct SFSymbolPickerView: View {
    @Binding var selected: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private let symbols: [String] = [
        // Body / health
        "figure.walk", "figure.run", "figure.hiking", "figure.yoga",
        "figure.strengthtraining.traditional", "figure.pool.swim",
        "heart.fill", "lungs.fill", "brain.head.profile",
        // Food / drink
        "fork.knife", "cup.and.saucer.fill", "drop.fill",
        "carrot.fill", "leaf.fill",
        // Mind
        "book.fill", "text.book.closed.fill", "pencil", "pencil.and.outline",
        "note.text", "doc.text.fill", "newspaper.fill",
        // Productivity
        "checkmark.circle.fill", "star.fill", "bolt.fill",
        "target", "flag.fill", "trophy.fill",
        "clock.fill", "alarm.fill", "timer",
        // Life
        "moon.fill", "sun.max.fill", "sunrise.fill", "sunset.fill",
        "bed.double.fill", "house.fill",
        "music.note", "headphones", "guitars.fill",
        "camera.fill", "photo.fill",
        // Nature
        "tree.fill", "mountain.2.fill", "cloud.sun.fill",
        // Finance
        "dollarsign.circle.fill", "chart.line.uptrend.xyaxis",
        "creditcard.fill",
        // Tech
        "iphone", "laptopcomputer", "desktopcomputer",
        "wifi", "lock.shield.fill",
        // Social
        "person.fill", "person.2.fill", "message.fill",
        "phone.fill", "envelope.fill",
        // Misc
        "sparkles", "flame.fill", "lightbulb.fill",
        "link", "link.circle.fill",
        "arrow.triangle.2.circlepath",
        "circle.grid.3x3.fill",
        "waveform", "chart.bar.fill",
        "pills.fill", "cross.case.fill",
    ]

    private var filtered: [String] {
        if searchText.isEmpty { return symbols }
        return symbols.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    private let columns = Array(repeating: GridItem(.flexible()), count: 6)

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(DS.Colors.textMuted)
                    TextField("Search icons…", text: $searchText)
                        .foregroundStyle(DS.Colors.textPrimary)
                        .tint(DS.Colors.accent)
                }
                .padding(DS.Spacing.sm)
                .background(DS.Colors.surface)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.sm))
                .padding(.horizontal, DS.Spacing.md)
                .padding(.vertical, DS.Spacing.sm)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: DS.Spacing.sm) {
                        ForEach(filtered, id: \.self) { sym in
                            Button {
                                Haptics.impact(.light)
                                selected = sym
                                dismiss()
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                                        .fill(selected == sym
                                              ? DS.Colors.accent.opacity(0.2)
                                              : DS.Colors.surface)
                                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                                        .stroke(selected == sym
                                                ? DS.Colors.accent
                                                : DS.Colors.border, lineWidth: 1)
                                    Image(systemName: sym)
                                        .font(.system(size: 20))
                                        .foregroundStyle(selected == sym
                                                         ? DS.Colors.accent
                                                         : DS.Colors.textSecondary)
                                }
                                .frame(height: 52)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.bottom, DS.Spacing.xl)
                }
            }
            .background(DS.Colors.background)
            .navigationTitle("Choose Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }
        }
    }
}
