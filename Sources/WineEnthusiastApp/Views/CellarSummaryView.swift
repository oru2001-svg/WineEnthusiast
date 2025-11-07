import Charts
import SwiftUI

struct CellarSummaryView: View {
    @EnvironmentObject private var store: WineStore

    private var totalBottles: Int {
        store.wines.reduce(0) { $0 + $1.quantity }
    }

    private var totalInvested: Double {
        store.wines.compactMap { wine in
            guard let price = wine.purchasePrice else { return nil }
            return price * Double(wine.quantity)
        }.reduce(0, +)
    }

    private var readyToDrink: Int {
        store.wines.filter { $0.isReadyToDrink && !$0.isPastPeak }.reduce(0) { $0 + $1.quantity }
    }

    private var pastPeak: Int {
        store.wines.filter(\.isPastPeak).reduce(0) { $0 + $1.quantity }
    }

    private var regionsBreakdown: [RegionBreakdown] {
        let grouped = Dictionary(grouping: store.wines, by: { $0.region })
        return grouped.map { key, wines in
            let count = wines.reduce(0) { $0 + $1.quantity }
            return RegionBreakdown(region: key, bottles: count)
        }
        .sorted { $0.bottles > $1.bottles }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Cellar Snapshot")
                        .font(.largeTitle)
                        .bold()
                        .padding(.horizontal)

                    metricsGrid
                    readinessSection
                    regionChartSection
                }
                .padding(.bottom)
            }
        }
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 16)], spacing: 16) {
            MetricCard(title: "Total Bottles", value: "\(totalBottles)", systemImage: "wineglass")
            MetricCard(title: "Ready to Drink", value: "\(readyToDrink)", systemImage: "sparkles", tint: .green)
            MetricCard(title: "Past Peak", value: "\(pastPeak)", systemImage: "calendar.badge.exclamationmark", tint: .red)
            MetricCard(title: "Invested", value: totalInvested.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")), systemImage: "dollarsign.circle")
        }
        .padding(.horizontal)
    }

    private var readinessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Drinking Windows")
                .font(.title2)
                .bold()
            if store.wines.isEmpty {
                ContentUnavailableView("No wines", systemImage: "wineglass", description: Text("Add wines to see readiness insights."))
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ProgressView(value: Double(readyToDrink), total: Double(max(totalBottles, 1))) {
                        Text("Ready vs Total")
                    } currentValueLabel: {
                        Text("\(readyToDrink) of \(totalBottles)")
                    }
                    if pastPeak > 0 {
                        Text("\(pastPeak) bottles might be past their peak. Consider opening them soon!")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .padding(.horizontal)
    }

    private var regionChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By Region")
                .font(.title2)
                .bold()
            if regionsBreakdown.isEmpty {
                ContentUnavailableView("No data", systemImage: "globe", description: Text("Add wines with a region to see the distribution."))
            } else {
                Chart(regionsBreakdown.prefix(8)) { breakdown in
                    BarMark(
                        x: .value("Bottles", breakdown.bottles),
                        y: .value("Region", breakdown.region)
                    )
                    .annotation(position: .trailing) {
                        Text("\(breakdown.bottles)")
                            .font(.caption)
                    }
                }
                .frame(minHeight: 260)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .padding(.horizontal)
        .padding(.bottom)
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(tint)
            Text(value)
                .font(.title)
                .bold()
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
    }
}

private struct RegionBreakdown: Identifiable {
    let id = UUID()
    let region: String
    let bottles: Int
}

#Preview {
    CellarSummaryView()
        .environmentObject(WineStore())
}
