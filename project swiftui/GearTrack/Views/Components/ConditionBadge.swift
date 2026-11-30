import SwiftUI

/// Color-coded capsule badge showing equipment condition status (Ready, Needs Repair, Loaned Out).
struct ConditionBadge: View {
    let condition: GearCondition
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: condition.sfSymbol)
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
            Text(condition.displayName)
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
        }
        .foregroundStyle(condition.badgeColor)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 5)
        .background(condition.backgroundTint)
        .clipShape(Capsule())
    }
}
