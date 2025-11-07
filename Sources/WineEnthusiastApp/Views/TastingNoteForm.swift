import SwiftUI

struct TastingNoteForm: View {
    @EnvironmentObject private var store: WineStore
    @Environment(\.dismiss) private var dismiss

    let wine: Wine

    @State private var date = Date()
    @State private var rating: Int = 90
    @State private var appearance = ""
    @State private var aroma = ""
    @State private var palate = ""
    @State private var finish = ""
    @State private var mood = ""
    @State private var pairing = ""
    @State private var summary = ""

    var body: some View {
        Form {
            Section("Overview") {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Stepper(value: $rating, in: 70...100) {
                    HStack {
                        Label("Rating", systemImage: "star.fill")
                        Spacer()
                        Text("\(rating)")
                    }
                }
                TextField("Summary", text: $summary, axis: .vertical)
            }

            Section("Tasting Impressions") {
                TextField("Appearance", text: $appearance, axis: .vertical)
                TextField("Aroma", text: $aroma, axis: .vertical)
                TextField("Palate", text: $palate, axis: .vertical)
                TextField("Finish", text: $finish, axis: .vertical)
            }

            Section("Context") {
                TextField("Mood", text: $mood, axis: .vertical)
                TextField("Pairing", text: $pairing, axis: .vertical)
            }
        }
        .navigationTitle("New Tasting Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { saveNote() }
            }
        }
    }

    private func saveNote() {
        let note = TastingNote(
            date: date,
            rating: rating,
            appearance: appearance,
            aroma: aroma,
            palate: palate,
            finish: finish,
            mood: mood,
            pairing: pairing,
            summary: summary
        )
        store.addTastingNote(note, to: wine)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        TastingNoteForm(wine: SampleData.sampleWines[0])
            .environmentObject(WineStore())
    }
}
