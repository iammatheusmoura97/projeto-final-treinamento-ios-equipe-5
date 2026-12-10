import SwiftUI

import Foundation

public enum SubscriptionStatus: String, CaseIterable, Equatable, Hashable, Sendable {
    case all
    case active
    case paused

    var title: String {
        switch self {
        case .all: return "Todas"
        case .active: return "Ativas"
        case .paused: return "Pausadas"
        }
    }
}


struct SubscriptionFilterBarView: View {

    @Binding var selectedStatus: SubscriptionStatus

    let totalCount: Int
    let activeCount: Int
    let pausedCount: Int

    var body: some View {

        ScrollView(
            .horizontal,
            showsIndicators: false
        ) {

            HStack(spacing: 12) {

                FilterButtonView(
                    title: "Todas \(totalCount)",
                    isSelected: selectedStatus == .all
                ) {
                    selectedStatus = .all
                }

                FilterButtonView(
                    title: "Ativas \(activeCount)",
                    isSelected: selectedStatus == .active
                ) {
                    selectedStatus = .active
                }

                FilterButtonView(
                    title: "Pausadas \(pausedCount)",
                    isSelected: selectedStatus == .paused
                ) {
                    selectedStatus = .paused
                }
            }
        }
    }
}

