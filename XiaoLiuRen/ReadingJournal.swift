import Foundation

@MainActor
final class ReadingJournal: ObservableObject {
    @Published private(set) var readings: [DivinationReading] = []

    private let storageKey = "xiaoliuren.readings.v1"

    init() {
        load()
    }

    func save(_ reading: DivinationReading) {
        guard !readings.contains(reading) else { return }
        readings.insert(reading, at: 0)
        persist()
    }

    func delete(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            readings.remove(at: index)
        }
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        readings = (try? JSONDecoder().decode([DivinationReading].self, from: data)) ?? []
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(readings) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
