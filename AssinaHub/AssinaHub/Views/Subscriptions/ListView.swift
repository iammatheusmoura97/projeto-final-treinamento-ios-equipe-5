import SwiftUI

struct ListView: View {

    @State private var viewModel = ListViewModel()

    var body: some View {
        
        ScrollView {
            LazyVStack(spacing: 16){
                ForEach(viewModel.subscriptions) { subscription in
                    CardView(subscription:  subscription)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Assinaturas")
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                NavigationLink {
                    // Trocar ContentUnavailable quando tiver a view feita
                    ContentUnavailableView("Em desenvolvimento", systemImage: "chart.bar.xaxis")
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .task {
            await viewModel.loadSubscriptions()
        }
        
    }
}

