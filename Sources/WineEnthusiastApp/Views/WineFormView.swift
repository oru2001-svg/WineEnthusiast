import SwiftUI

struct WineFormView: View {
    @EnvironmentObject private var store: WineStore
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var producer: String
    @State private var varietal: String
    @State private var region: String
    @State private var vintage: Int
    @State private var purchaseDate: Date?
    @State private var purchasePrice: Double?
    @State private var quantity: Int
    @State private var cellarLocation: String
    @State private var tags: String
    @State private var personalNotes: String
    @State private var rating: Int?
    @State private var drinkFrom: Date?
    @State private var drinkBy: Date?

    private let wine: Wine?

    init(wine: Wine? = nil) {
        self._name = State(initialValue: wine?.name ?? "")
        self._producer = State(initialValue: wine?.producer ?? "")
        self._varietal = State(initialValue: wine?.varietal ?? "")
        self._region = State(initialValue: wine?.region ?? "")
        self._vintage = State(initialValue: wine?.vintage ?? Calendar.current.component(.year, from: Date()))
        self._purchaseDate = State(initialValue: wine?.purchaseDate)
        self._purchasePrice = State(initialValue: wine?.purchasePrice)
        self._quantity = State(initialValue: wine?.quantity ?? 1)
        self._cellarLocation = State(initialValue: wine?.cellarLocation ?? "")
        self._tags = State(initialValue: wine?.tags.joined(separator: ", ") ?? "")
        self._personalNotes = State(initialValue: wine?.personalNotes ?? "")
        self._rating = State(initialValue: wine?.rating)
        self._drinkFrom = State(initialValue: wine?.drinkingWindow.from)
        self._drinkBy = State(initialValue: wine?.drinkingWindow.to)
        self.wine = wine
    }

    var body: some View {
        Form {
            Section("Wine Details") {
                TextField("Name", text: $name)
                TextField("Producer", text: $producer)
                TextField("Varietal", text: $varietal)
                TextField("Region", text: $region)
                Stepper(value: $vintage, in: 1900...Calendar.current.component(.year, from: Date()) + 5) {
                    Text("Vintage: \(vintage)")
                }
                Stepper(value: $quantity, in: 0...300) {
                    Text("Quantity: \(quantity)")
                }
            }

            Section("Cellar & Notes") {
                TextField("Cellar Location", text: $cellarLocation)
                TextField("Tags (comma separated)", text: $tags)
                TextEditor(text: $personalNotes)
                    .frame(minHeight: 80)
                ratingPicker
            }

            Section("Purchase Info") {
                ToggleDatePicker(title: "Purchase Date", date: $purchaseDate)
                ToggleDecimalField(title: "Purchase Price", value: $purchasePrice)
            }

            Section("Ideal Drinking Window") {
                ToggleDatePicker(title: "Drink From", date: $drinkFrom)
                ToggleDatePicker(title: "Drink By", date: $drinkBy)
            }
        }
        .navigationTitle(wine == nil ? "Add Wine" : "Edit Wine")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { saveWine() }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private var ratingPicker: some View {
        Picker("Rating", selection: Binding(
            get: { rating ?? 0 },
            set: { rating = $0 == 0 ? nil : $0 }
        )) {
            Text("No rating").tag(0)
            ForEach(80...100, id: \.self) { value in
                Text("\(value)").tag(value)
            }
        }
    }

    private func saveWine() {
        var updatedWine = Wine(
            id: wine?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            producer: producer.trimmingCharacters(in: .whitespacesAndNewlines),
            varietal: varietal.trimmingCharacters(in: .whitespacesAndNewlines),
            region: region.trimmingCharacters(in: .whitespacesAndNewlines),
            vintage: vintage,
            purchaseDate: purchaseDate,
            purchasePrice: purchasePrice,
            quantity: quantity,
            cellarLocation: cellarLocation.trimmingCharacters(in: .whitespacesAndNewlines),
            tags: tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty },
            personalNotes: personalNotes,
            rating: rating,
            drinkingWindow: Wine.DrinkingWindow(from: drinkFrom, to: drinkBy),
            tastingNotes: wine?.tastingNotes ?? []
        )

        if let existingWine = wine {
            updatedWine.tastingNotes = existingWine.tastingNotes
            store.updateWine(updatedWine)
        } else {
            store.addWine(updatedWine)
        }

        dismiss()
    }
}

private struct ToggleDatePicker: View {
    let title: String
    @Binding var date: Date?

    @State private var isEnabled: Bool

    init(title: String, date: Binding<Date?>) {
        self.title = title
        self._date = date
        self._isEnabled = State(initialValue: date.wrappedValue != nil)
    }

    var body: some View {
        VStack(alignment: .leading) {
            Toggle(isOn: $isEnabled) {
                Text(title)
            }
            if isEnabled {
                DatePicker("", selection: Binding(
                    get: { date ?? Date() },
                    set: { date = $0 }
                ), displayedComponents: .date)
                .labelsHidden()
            } else {
                date = nil
            }
        }
    }
}

private struct ToggleDecimalField: View {
    let title: String
    @Binding var value: Double?

    @State private var isEnabled: Bool
    @State private var textValue: String

    init(title: String, value: Binding<Double?>) {
        self.title = title
        self._value = value
        self._isEnabled = State(initialValue: value.wrappedValue != nil)
        self._textValue = State(initialValue: value.wrappedValue.map { String($0) } ?? "")
    }

    var body: some View {
        VStack(alignment: .leading) {
            Toggle(isOn: $isEnabled) {
                Text(title)
            }
            if isEnabled {
                TextField("Amount", text: $textValue)
                    .keyboardType(.decimalPad)
                    .onChange(of: textValue) { newValue in
                        value = Double(newValue.replacingOccurrences(of: ",", with: "."))
                    }
            } else {
                value = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        WineFormView(wine: SampleData.sampleWines[0])
            .environmentObject(WineStore())
    }
}
