import SwiftUI

struct EntryDetailView: View {
    let entry: GratitudeEntry
    @Environment(JournalViewModel.self) private var vm
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            DS.Colors.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: DS.Space.md) {
                    dateCard
                    gratitudeCard
                    if !entry.tags.isEmpty { tagsCard }
                    deleteButton
                    Color.clear.frame(height: DS.Space.xl)
                }
                .padding(.horizontal, DS.Space.lg)
                .padding(.top, DS.Space.md)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    // MARK: - Date / Mood Card

    private var dateCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
                    .font(DS.Fonts.journalTitle)
                    .foregroundStyle(DS.Colors.textMain)
                Text(entry.date.formatted(.dateTime.hour().minute()))
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
            }
            Spacer()
            VStack(spacing: 4) {
                Circle()
                    .fill(entry.mood.color)
                    .frame(width: 38, height: 38)
                Text(entry.mood.label)
                    .font(DS.Fonts.micro)
                    .foregroundStyle(entry.mood.color)
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Gratitude Items

    private var gratitudeCard: some View {
        VStack(spacing: 0) {
            ForEach(Array(entry.items.enumerated()), id: \.offset) { i, text in
                HStack(alignment: .top, spacing: DS.Space.md) {
                    ZStack {
                        Circle()
                            .fill(entry.gardenColor.opacity(0.18))
                            .frame(width: 28, height: 28)
                        Text("\(i + 1)")
                            .font(DS.Fonts.subhead)
                            .foregroundStyle(entry.gardenColor)
                    }
                    Text(text)
                        .font(DS.Fonts.journalEntry)
                        .foregroundStyle(DS.Colors.textMain)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                }
                .padding(.horizontal, DS.Space.md)
                .padding(.vertical, DS.Space.md)

                if i < entry.items.count - 1 {
                    Divider()
                        .background(DS.Colors.divider)
                        .padding(.leading, DS.Space.md)
                }
            }
        }
        .goldCard()
    }

    // MARK: - Tags

    private var tagsCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("Tagged as")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint)
                .textCase(.uppercase)
                .tracking(1)

            HStack(spacing: 8) {
                ForEach(entry.tags, id: \.self) { raw in
                    if let tag = GratitudeTag(rawValue: raw) {
                        tagPill(tag, selected: true, compact: false)
                    }
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Delete

    private var deleteButton: some View {
        Button(role: .destructive) {
            vm.deleteEntry(entry)
            dismiss()
        } label: {
            Label("Delete Entry", systemImage: "trash")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.rose.opacity(0.8))
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Space.md)
                .background(DS.Colors.rose.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .stroke(DS.Colors.rose.opacity(0.2), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        }
    }
}
