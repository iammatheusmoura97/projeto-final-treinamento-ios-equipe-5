import Observation
import SwiftUI

enum AppTab: String, CaseIterable, Identifiable, Hashable, Sendable {
    case home
    case subscriptions
    case dashboard
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .subscriptions: "Assinaturas"
        case .dashboard: "Dashboard"
        case .settings: "Configurações"
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .subscriptions: "creditcard"
        case .dashboard: "chart.bar.xaxis"
        case .settings: "gearshape"
        }
    }
}

enum AppRoute: Hashable, Sendable {
    case profile
    case newSubscription
}

enum SheetDestination: Identifiable, Hashable, Sendable {
    case reminders

    var id: String {
        switch self {
        case .reminders: "reminders"
        }
    }
}

@MainActor
@Observable
final class RouterPath {
    var path: [AppRoute] = []
    var presentedSheet: SheetDestination?

    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func present(_ sheet: SheetDestination) {
        presentedSheet = sheet
    }

    func reset() {
        path.removeAll()
        presentedSheet = nil
    }
}

@MainActor
@Observable
final class AppRouter {
    var selectedTab: AppTab = .home
    private var routers: [AppTab: RouterPath] = [:]

    func router(for tab: AppTab) -> RouterPath {
        if let existing = routers[tab] {
            return existing
        }
        let created = RouterPath()
        routers[tab] = created
        return created
    }

    func binding(for tab: AppTab) -> Binding<[AppRoute]> {
        let tabRouter = router(for: tab)
        return Binding(
            get: { tabRouter.path },
            set: { tabRouter.path = $0 }
        )
    }

    func resetAll() {
        for router in routers.values {
            router.reset()
        }
        selectedTab = .home
    }
}
