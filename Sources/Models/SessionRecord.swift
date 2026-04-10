import Foundation

struct SessionRecord: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let usagePercent: Double

    init(id: UUID = UUID(), timestamp: Date = Date(), usagePercent: Double) {
        self.id = id
        self.timestamp = timestamp
        self.usagePercent = usagePercent
    }
}
