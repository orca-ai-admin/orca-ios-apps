import SwiftUI

struct HistoryView: View {
    @Environment(JournalViewModel.self) private var vm
    @State private var searchText = ""
    @State private var appeared = false

    private var filtered: [GratitudeEntry] {
        guard !searchText.isEmpty else { return vm.allEntries }
        return vm.allEntries.filter {
            $0.items.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    private var grouped: [(key: String, entries: [GratitudeEntry])] {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        let dict = Dictionary(grouping: filtered) { entry -> String in
            let comps = cal.dateComponents([.year, .month], from: entry.date)
            let d = cal.date(from: comps) ?? entry.date
            return fmt.string(from: d)
        }
        return dict.sorted { a, b in
            guard let da = fmt.date(from: a.key), let db = fmt.date(from: b.key) else { return a.key > b.key }
            return da > db
        }.map { (key: $0.key, entries: $0.value) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                if filtered.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(Array(grouped.enumerated()), id: \.element.key) { idx, group in
                            Section {
                                ForEach(group.entries, id: \.id) { entry in
                                    NavigationLink {
                                        EntryDetailView(entry: entry).environment(vm)
                                    } label: {
                                        EntryRow(entry: entry)
                                    }
                                    .listRowBackground(DS.Colors.card)
                                }
                                .onDelete { offsets in
                                    offsets.forEach { vm.deleteEntry(group.entries[$0]) }
                                }
                            } header: {
                                Text(group.key)
                                    .font(DS.Fonts.caption)
                                    .foregroundStyle(DS.Colors.gold)
                                    .textCase(.uppercase)
                                    .tracking(1)
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 16)
                            .animation(.easeOut(duration: 0.4).delay(Double(min(idx, 6)) * 0.06), value: appeared)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .onAppear { withAnimation { appeared = true } }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "book.fill")
                            .foregroundStyle(DS.Colors.gold)
                            .font(.system(size: 14))
                        Text("History")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textMain)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search entries…")
        }
    }

    private var emptyState: some View {
        VStack(spacing: DS.Space.md) {
            Image(systemName: searchText.isEmpty ? "leaf.fill" : "magnifyingglass")
                .font(.system(size: 56))

            Text(searchText.isEmpty ? "Your story starts here" : "No results")
                .font(DS.Fonts.title)
                .foregroundStyle(DS.Colors.textMain)

            Text(searchText.isEmpty
                 ? "Every entry you write becomes part of your garden. Start today."
                 : "Try different search terms.")
                .font(DS.Fonts.journalEntry)
                .foregroundStyle(DS.Colors.textFaint)
                .multilineTextAlignment(.center)
                .padding(.horizontal, DS.Space.xxl)
                .lineSpacing(4)
        }
    }
}

// MARK: - EntryRow

private struct EntryRow: View {
    let entry: GratitudeEntry

    var body: some View {
        HStack(spacing: DS.Space.md) {
            // Garden color dot
            Circle()
                .fill(entry.gardenColor.opacity(0.85))
                .frame(width: 10, height: 10)
                .shadow(color: entry.gardenColor.opacity(0.6), radius: 3)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(entry.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textMain)
                    Spacer()
                    Circle()
                        .fill(entry.mood.color)
                        .frame(width: 14, height: 14)
                }

                if let first = entry.items.first {
                    Text(first)
                        .font(DS.Fonts.journalEntry)
                        .foregroundStyle(DS.Colors.textSub)
                        .lineLimit(1)
                        .lineSpacing(3)
                }

                HStack(spacing: 4) {
                    Text("\(entry.items.count) gratitude\(entry.items.count == 1 ? "" : "s")")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.textFaint)

                    if !entry.tags.isEmpty {
                        Text("·")
                            .font(DS.Fonts.micro)
                            .foregroundStyle(DS.Colors.textFaint)
                        Text(entry.tags.prefix(2).compactMap { GratitudeTag(rawValue: $0)?.label }.joined(separator: ", "))
                            .font(DS.Fonts.micro)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
