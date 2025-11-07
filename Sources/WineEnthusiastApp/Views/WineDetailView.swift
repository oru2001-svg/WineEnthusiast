import SwiftUI

struct WineDetailView: View {
    @EnvironmentObject private var store: WineStore
    @State private var showingEditSheet = false
    @State private var showingTastingSheet = false

    let wine: Wine

    private var currentWine: Wine {
        store.wines.first(where: { $0.id == wine.id }) ?? wine
    }

    private var formattedPrice: String {
        guard let price = currentWine.purchasePrice else { return "—" }
        return price.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    private var formattedDrinkingWindow: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let start = currentWine.drinkingWindow.from.map { formatter.string(from: $0) } ?? "Anytime"
        let end = currentWine.drinkingWindow.to.map { formatter.string(from: $0) } ?? "No limit"
        return "\(start) → \(end)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerSection
                Divider()
                cellarSection
                Divider()
                tastingNotesSection
            }
            .padding()
        }
        .navigationTitle(currentWine.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    showingTastingSheet = true
                } label: {
                    Label("Add Note", systemImage: "square.and.pencil")
                }

                Button {
                    showingEditSheet = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                WineFormView(wine: currentWine)
                    .environmentObject(store)
            }
        }
        .sheet(isPresented: $showingTastingSheet) {
            NavigationStack {
                TastingNoteForm(wine: currentWine)
                    .environmentObject(store)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(currentWine.producer) • \(currentWine.vintage)")
                .font(.title3)
                .fontWeight(.semibold)
            Text(currentWine.region)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(currentWine.varietal)
                .font(.headline)
            HStack(spacing: 16) {
                VStack(alignment: .leading) {
                    Text("Quantity")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Stepper(value: bindingForQuantity(), in: 0...240) {
                        Text("\(currentWine.quantity) bottles")
                    }
                }
                VStack(alignment: .leading) {
                    Text("Purchase Price")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(formattedPrice)
                }
            }
            if let rating = currentWine.rating {
                Label("My Rating: \(rating)", systemImage: "star.fill")
                    .foregroundStyle(.yellow)
            }
            if !currentWine.tags.isEmpty {
                FlowLayout(tags: currentWine.tags)
            }
        }
    }

    private var cellarSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cellar Notes")
                .font(.title3)
                .fontWeight(.semibold)
            labeledRow(title: "Storage", value: currentWine.cellarLocation.isEmpty ? "—" : currentWine.cellarLocation)
            labeledRow(title: "Drinking Window", value: formattedDrinkingWindow)
            labeledRow(title: "Personal Notes", value: currentWine.personalNotes.isEmpty ? "Tap edit to add your impressions." : currentWine.personalNotes)
        }
    }

    private var tastingNotesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Tasting Notes")
                    .font(.title3)
                    .fontWeight(.semibold)
                Spacer()
                if let average = currentWine.averageTastingRating {
                    Label(average.formatted(.number.precision(.fractionLength(1))), systemImage: "star")
                        .foregroundStyle(.yellow)
                        .font(.subheadline)
                }
            }

            if currentWine.tastingNotes.isEmpty {
                ContentUnavailableView("No notes yet", systemImage: "square.and.pencil", description: Text("Record how the wine is evolving over time."))
            } else {
                ForEach(currentWine.tastingNotes) { note in
                    TastingNoteCard(note: note)
                        .contextMenu {
                            Button(role: .destructive) {
                                delete(note: note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
        }
    }

    private func delete(note: TastingNote) {
        guard let index = currentWine.tastingNotes.firstIndex(of: note) else { return }
        store.deleteTastingNotes(at: IndexSet(integer: index), from: currentWine)
    }

    private func bindingForQuantity() -> Binding<Int> {
        Binding(
            get: { currentWine.quantity },
            set: { newValue in
                let delta = newValue - currentWine.quantity
                store.adjustQuantity(for: currentWine, delta: delta)
            }
        )
    }

    private func labeledRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }
}

private struct FlowLayout: View {
    let tags: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 8)], spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.accentColor.opacity(0.15)))
            }
        }
    }
}

private struct TastingNoteCard: View {
    let note: TastingNote

    private var formattedDate: String {
        note.date.formatted(date: .abbreviated, time: .omitted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(formattedDate)
                    .font(.headline)
                Spacer()
                if let rating = note.rating {
                    Label("\(rating)", systemImage: "star.fill")
                        .foregroundStyle(.yellow)
                }
            }
            if !note.summary.isEmpty {
                Text(note.summary)
                    .font(.body)
            }
            gridRow(title: "Appearance", value: note.appearance)
            gridRow(title: "Aroma", value: note.aroma)
            gridRow(title: "Palate", value: note.palate)
            gridRow(title: "Finish", value: note.finish)
            if !note.pairing.isEmpty {
                gridRow(title: "Pairing", value: note.pairing)
            }
            if !note.mood.isEmpty {
                gridRow(title: "Mood", value: note.mood)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.secondarySystemBackground)))
    }

    private func gridRow(title: String, value: String) -> some View {
        guard !value.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
            }
        )
    }
}

#Preview {
    NavigationStack {
        WineDetailView(wine: SampleData.sampleWines[0])
            .environmentObject(WineStore())
    }
}
