import SwiftUI

import Foundation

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

