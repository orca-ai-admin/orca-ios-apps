import SwiftUI

// MARK: - TodayView

struct TodayView: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(StoreViewModel.self)   private var storeVM
    @State private var isEditing = false
    @State private var showEntrySheet = false
    @State private var headerIn = false

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        dateHeader
                            .opacity(headerIn ? 1 : 0)
                            .offset(y: headerIn ? 0 : 10)

                        streakRow

                        Divider()
                            .background(DS.Colors.divider)
                            .padding(.horizontal, DS.Space.lg)
                            .padding(.vertical, DS.Space.sm)

                        if vm.hasEntryToday && !isEditing {
                            todayCompletedCard
                        } else {
                            entryFormCard
                        }

                        Color.clear.frame(height: 120)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "sun.max.fill")
                            .foregroundStyle(DS.Colors.gold)
                            .font(.system(size: 15))
                        Text("GratitudeLog")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textMain)
                    }
                }
            }
            .sheet(isPresented: Binding(
                get: { vm.showingPaywall },
                set: { vm.showingPaywall = $0 }
            )) {
                PaywallView().environment(storeVM)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { headerIn = true }
        }
    }

    // MARK: - Date Header

    private var dateHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date().formatted(.dateTime.weekday(.wide)).uppercased())
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.gold)
                .tracking(2)

            Text(Date().formatted(.dateTime.month(.wide).day().year()))
                .font(DS.Fonts.journalLg)
                .foregroundStyle(DS.Colors.textMain)

            if vm.hasEntryToday {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(DS.Colors.green)
                        .font(.system(size: 13))
                    Text("Gratitude logged ✓")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.green)
                }
                .padding(.top, 2)
            } else {
                Text("What are you grateful for today?")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DS.Space.lg)
        .padding(.top, DS.Space.lg)
        .padding(.bottom, DS.Space.md)
    }

    // MARK: - Streak Row

    private var streakRow: some View {
        HStack(spacing: 0) {
            streakCell(value: vm.currentStreak,  label: "Streak",  symbol: "flame.fill")
            Rectangle().fill(DS.Colors.divider).frame(width: 1, height: 36)
            streakCell(value: vm.longestStreak,  label: "Best",    symbol: "trophy.fill")
            Rectangle().fill(DS.Colors.divider).frame(width: 1, height: 36)
            streakCell(value: vm.totalEntryCount, label: "Total",  symbol: "heart.fill")
        }
        .padding(.vertical, DS.Space.md)
        .padding(.horizontal, DS.Space.lg)
    }

    @ViewBuilder
    private func streakCell(value: Int, label: String, symbol: String) -> some View {
        VStack(spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 14))
                Text("\(value)")
                    .font(DS.Fonts.metricSm)
                    .foregroundStyle(DS.Colors.textMain)
                    .contentTransition(.numericText())
            }
            Text(label)
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Completed Card (read view)

    @ViewBuilder
    private var todayCompletedCard: some View {
        if let entry = vm.todayEntry {
            VStack(spacing: 0) {
                // Card header
                HStack {
                    Text(entry.mood.label)
                        .font(DS.Fonts.caption)
                        .foregroundStyle(entry.mood.color)
                    Spacer()
                    Button {
                        vm.loadTodayDraft()
                        isEditing = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.gold)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, DS.Space.lg)
                .padding(.top, DS.Space.md)
                .padding(.bottom, DS.Space.sm)

                // Tags if any
                if !entry.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(entry.tags, id: \.self) { rawTag in
                                if let tag = GratitudeTag(rawValue: rawTag) {
                                    tagPill(tag, selected: false, compact: true)
                                }
                            }
                        }
                        .padding(.horizontal, DS.Space.lg)
                    }
                    .padding(.bottom, DS.Space.sm)
                }

                Divider()
                    .background(DS.Colors.divider)
                    .padding(.horizontal, DS.Space.lg)

                // Gratitude items
                ForEach(Array(entry.items.enumerated()), id: \.offset) { i, text in
                    HStack(alignment: .top, spacing: DS.Space.md) {
                        Text("\(i + 1)")
                            .font(DS.Fonts.micro)
                            .foregroundStyle(DS.Colors.gold)
                            .frame(width: 18, alignment: .trailing)
                            .padding(.top, 3)

                        Text(text)
                            .font(DS.Fonts.journalEntry)
                            .foregroundStyle(DS.Colors.textMain)
                            .lineSpacing(5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, DS.Space.lg)
                    .padding(.vertical, DS.Space.md)

                    if i < entry.items.count - 1 {
                        Divider()
                            .background(DS.Colors.divider)
                            .padding(.leading, 56)
                    }
                }
                .padding(.bottom, DS.Space.sm)
            }
            .goldCard()
            .padding(.horizontal, DS.Space.lg)
            .padding(.top, DS.Space.sm)
            .transition(.opacity)
        }
    }

    // MARK: - Entry Form Card

    @ViewBuilder
    private var entryFormCard: some View {
        VStack(spacing: 0) {
            EntryFormContent(isEditing: $isEditing)
        }
        .goldCard()
        .padding(.horizontal, DS.Space.lg)
        .padding(.top, DS.Space.sm)
    }
}

// MARK: - Entry Form Content

struct EntryFormContent: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(StoreViewModel.self)   private var storeVM
    @Binding var isEditing: Bool
    @FocusState private var focused: Int?

    var body: some View {
        @Bindable var bvm = vm

        VStack(spacing: 0) {
            // Prompt header
            VStack(alignment: .leading, spacing: 4) {
                Text("What are you grateful for?")
                    .font(DS.Fonts.journalTitle)
                    .foregroundStyle(DS.Colors.textMain)
                Text("Write three things, big or small.")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, DS.Space.lg)
            .padding(.top, DS.Space.lg)
            .padding(.bottom, DS.Space.md)

            Divider().background(DS.Colors.divider).padding(.horizontal, DS.Space.lg)

            // Three gratitude fields
            gratitudeField(number: 1, placeholder: "Something I'm thankful for…",
                           text: $bvm.draftItem1, focusTag: 1)
            Divider().background(DS.Colors.divider).padding(.leading, 54)
            gratitudeField(number: 2, placeholder: "A person or moment…",
                           text: $bvm.draftItem2, focusTag: 2)
            Divider().background(DS.Colors.divider).padding(.leading, 54)
            gratitudeField(number: 3, placeholder: "Something simple but true…",
                           text: $bvm.draftItem3, focusTag: 3)

            Divider().background(DS.Colors.divider).padding(.horizontal, DS.Space.lg)

            // Mood picker
            VStack(alignment: .leading, spacing: DS.Space.sm) {
                Text("How are you feeling?")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
                    .padding(.horizontal, DS.Space.lg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Mood.allCases, id: \.self) { mood in
                            moodPill(mood, selected: bvm.draftMood == mood)
                                .onTapGesture { bvm.draftMood = mood }
                        }
                    }
                    .padding(.horizontal, DS.Space.lg)
                }
            }
            .padding(.vertical, DS.Space.sm)

            Divider().background(DS.Colors.divider).padding(.horizontal, DS.Space.lg)

            // Tag picker
            VStack(alignment: .leading, spacing: DS.Space.sm) {
                Text("What kind of gratitude?")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
                    .padding(.horizontal, DS.Space.lg)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GratitudeTag.allCases, id: \.self) { tag in
                            tagPill(tag,
                                    selected: bvm.draftTags.contains(tag.rawValue),
                                    compact: false)
                                .onTapGesture {
                                    if bvm.draftTags.contains(tag.rawValue) {
                                        bvm.draftTags.remove(tag.rawValue)
                                    } else {
                                        bvm.draftTags.insert(tag.rawValue)
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, DS.Space.lg)
                }
            }
            .padding(.vertical, DS.Space.sm)

            // Free limit warning
            if !storeVM.isPremium && vm.isAtFreeLimit {
                freeWarning
            }

            // Action buttons
            actionButtons
        }
    }

    @ViewBuilder
    private func gratitudeField(number: Int, placeholder: String,
                                text: Binding<String>, focusTag: Int) -> some View {
        HStack(alignment: .top, spacing: DS.Space.md) {
            Text("\(number)")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.gold.opacity(0.7))
                .frame(width: 18, alignment: .trailing)
                .padding(.top, 21)

            TextField(placeholder, text: text, axis: .vertical)
                .font(DS.Fonts.journalEntry)
                .foregroundStyle(DS.Colors.textMain)
                .tint(DS.Colors.gold)
                .lineSpacing(5)
                .lineLimit(2...5)
                .padding(.vertical, DS.Space.md)
                .focused($focused, equals: focusTag)
        }
        .padding(.leading, DS.Space.lg)
        .padding(.trailing, DS.Space.md)
    }

    private var freeWarning: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.fill")
                .font(.system(size: 12))
                .foregroundStyle(DS.Colors.amber)
            Text("You've reached the free limit. Upgrade to keep growing your garden.")
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.amber)
        }
        .padding(.horizontal, DS.Space.lg)
        .padding(.vertical, DS.Space.sm)
    }

    private var actionButtons: some View {
        HStack(spacing: DS.Space.sm) {
            if isEditing {
                Button {
                    focused = nil
                    vm.clearDraftPublic()
                    isEditing = false
                } label: {
                    Text("Cancel").ghostCTAButton()
                }
                .buttonStyle(.plain)
            }

            Button {
                focused = nil
                vm.saveEntry(isPremium: storeVM.isPremium)
                isEditing = false
            } label: {
                Text(isEditing ? "Update Entry" : "Save Entry")
                    .goldCTAButton()
                    .opacity(vm.draftItem1.isEmpty && vm.draftItem2.isEmpty && vm.draftItem3.isEmpty ? 0.4 : 1)
            }
            .buttonStyle(.plain)
            .disabled(vm.draftItem1.isEmpty && vm.draftItem2.isEmpty && vm.draftItem3.isEmpty)
        }
        .padding(.horizontal, DS.Space.lg)
        .padding(.vertical, DS.Space.md)
    }
}

// MARK: - Shared Pill Helpers (module-level)

func moodPill(_ mood: Mood, selected: Bool) -> some View {
    HStack(spacing: 5) {
        Circle().fill(mood.color).frame(width: 10, height: 10)
        Text(mood.label)
            .font(selected ? DS.Fonts.subhead : DS.Fonts.caption)
            .foregroundStyle(selected ? mood.color : DS.Colors.textSub)
    }
    .padding(.horizontal, 14)
    .padding(.vertical, 8)
    .background(selected ? mood.color.opacity(0.15) : DS.Colors.cardBright)
    .overlay(
        Capsule().stroke(selected ? mood.color : Color.clear, lineWidth: 1.5)
    )
    .clipShape(Capsule())
}

func tagPill(_ tag: GratitudeTag, selected: Bool, compact: Bool) -> some View {
    HStack(spacing: compact ? 4 : 5) {
        Circle().fill(tag.gardenColor).frame(width: compact ? 8 : 10, height: compact ? 8 : 10)
        if !compact {
            Text(tag.label)
                .font(selected ? DS.Fonts.subhead : DS.Fonts.caption)
                .foregroundStyle(selected ? tag.gardenColor : DS.Colors.textSub)
        }
    }
    .padding(.horizontal, compact ? 10 : 14)
    .padding(.vertical, compact ? 5 : 8)
    .background(selected ? tag.gardenColor.opacity(0.18) : DS.Colors.cardBright)
    .overlay(
        Capsule().stroke(selected ? tag.gardenColor : Color.clear, lineWidth: 1.5)
    )
    .clipShape(Capsule())
}
