

import Foundation

/// A simple model describing a reminder offset relative to a due date.
/// For example, `qtdDays = 0` means the same day, `1` means one day before.
struct RemindMe: Identifiable, Codable, Hashable {
    /// A human-readable name for the reminder option (e.g., \"Mesmo dia\", \"1 dia antes\").
    var name: String
    /// The number of days before the target date to remind.
    var qtdDays: Int

    /// A stable identifier derived from the properties.
    var id: String { "\(name)#\(qtdDays)" }

    /// Common presets that can be used by views.
    static let presets: [RemindMe] = [
        RemindMe(name: "Mesmo dia", qtdDays: 0),
        RemindMe(name: "1 dia antes", qtdDays: 1),
        RemindMe(name: "2 dias antes", qtdDays: 2),
        RemindMe(name: "1 semana antes", qtdDays: 7)
    ]
}
