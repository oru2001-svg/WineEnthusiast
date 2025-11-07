import SwiftUI

struct WineListView: View {
    @EnvironmentObject private var store: WineStore
    @State private var showingAddSheet = false
    @State private var searchText = ""
    @State private var selectedTags: Set<String> = []

    private var allTags: [String] {
        Array(Set(store.wines.flatMap { $0.tags })).sorted()
    }

    private var filteredWines: [Wine] {
        store.winesFiltered(searchText: searchText, tags: selectedTags)
    }

    var body: some View {
        NavigationStack {
            List {
                if !allTags.isEmpty {
                    TagFilterView(allTags: allTags, selectedTags: $selectedTags)
                }

                ForEach(filteredWines) { wine in
                    NavigationLink(value: wine) {
                        WineRowView(wine: wine)
                    }
                }
                .onDelete(perform: deleteWines)
            }
            .navigationDestination(for: Wine.self) { wine in
                WineDetailView(wine: wine)
                    .environmentObject(store)
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Label("Add Wine", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("My Cellar")
            .sheet(isPresented: $showingAddSheet) {
                NavigationStack {
                    WineFormView()
                        .environmentObject(store)
                }
            }
        }
    }
}

private struct TagFilterView: View {
    let allTags: [String]
    @Binding var selectedTags: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Filter by Tags")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(allTags, id: \.self) { tag in
                        let isSelected = selectedTags.contains(tag)
                        Text(tag)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.1))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? Color.accentColor : Color.secondary, lineWidth: 1)
                            )
                            .onTapGesture {
                                if isSelected {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                            }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private extension WineListView {
    func deleteWines(at offsets: IndexSet) {
        let winesToDelete = offsets.map { filteredWines[$0] }
        store.deleteWines(winesToDelete)
    }
}

private struct WineRowView: View {
    let wine: Wine

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(wine.name)
                    .font(.headline)
                Text("\(wine.producer) • \(wine.vintage)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let rating = wine.rating {
                    Label("Rated \(rating)", systemImage: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("Qty: \(wine.quantity)")
                    .bold()
                if wine.isReadyToDrink {
                    Text(wine.isPastPeak ? "Past peak" : "Ready")
                        .font(.caption)
                        .foregroundStyle(wine.isPastPeak ? .red : .green)
                        .padding(4)
                        .background(
                            Capsule().fill((wine.isPastPeak ? Color.red : Color.green).opacity(0.15))
                        )
                }
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    NavigationStack {
        WineListView()
            .environmentObject(WineStore())
    }
}
