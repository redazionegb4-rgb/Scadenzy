import Foundation

struct Deadline: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var category: String
    var amount: Double
    var currencyCode: String = "EUR"
    var dueDate: Date
    var renewal: RenewalFrequency
    var reminderDays: [Int]
    var notes: String
    var isActive: Bool = true
}

enum RenewalFrequency: String, Codable, CaseIterable, Identifiable {
    case once = "Una volta"
    case monthly = "Mensile"
    case quarterly = "Trimestrale"
    case semiannual = "Semestrale"
    case yearly = "Annuale"

    var id: String { rawValue }
}
