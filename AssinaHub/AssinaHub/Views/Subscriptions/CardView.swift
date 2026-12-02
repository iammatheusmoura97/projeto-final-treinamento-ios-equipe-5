import SwiftUI

struct CardView: View {

    let subscription: Subscription

    var body: some View {

        HStack(spacing: 16) {

            Image(subscription.brand.assetName)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)

            VStack(alignment: .leading, spacing: 4) {

                Text(subscription.name)
                    .font(.headline)

                Text(subscription.planName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(AppFormatters.dueDateLabel(subscription.dueDate))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {

                Text(AppFormatters.currency(subscription.price))
                .fontWeight(.semibold)

            Toggle("", isOn: .constant(subscription.isActive))
                .labelsHidden()
                .disabled(true)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
        
}

