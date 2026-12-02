extension SubscriptionBrand {

    var assetName: String {
        switch self {
        case .spotify:
            return "spotify"

        case .netflix:
            return "netflix"

        case .youtube:
            return "youtube"

        case .figma:
            return "figma"

        case .icloud:
            return "icloud"

        case .generic(let symbol, _):
            return symbol
        }
    }
}
