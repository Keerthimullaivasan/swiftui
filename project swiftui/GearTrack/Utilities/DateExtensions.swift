import Foundation

extension Date {
    /// Full readable header date, e.g., "Friday, Nov 27".
    var formattedHeaderDate: String {
        formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }

    /// Medium localized date, e.g., "Nov 27, 2026".
    var formattedMediumDate: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    /// Compact numeric date for dense rows.
    var formattedShortDate: String {
        formatted(date: .numeric, time: .omitted)
    }

    /// Human-readable relative interval from now.
    var relativeDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
