import AfterscreenCore

public enum TransmissionMode: String, CaseIterable {
    case automatic, highFrameRate, lowLatency

    var title: String {
        switch self {
        case .automatic: return L10n.t("Automatic", "자동")
        case .highFrameRate: return L10n.t("High frame rate", "높은 프레임률")
        case .lowLatency: return L10n.t("Low latency", "낮은 지연")
        }
    }
}
