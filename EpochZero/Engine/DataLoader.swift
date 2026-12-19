import Foundation

enum DataLoader {
    static func loadHistoricalEvents() -> [HistoricalEvent] {
        guard let url = Bundle.main.url(forResource: "historical_events", withExtension: "json") else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([HistoricalEvent].self, from: data)
        } catch {
            print("Failed to decode historical_events.json: \(error)")
            return []
        }
    }
}
