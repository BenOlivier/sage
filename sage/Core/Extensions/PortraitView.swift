import SwiftUI

/// Shows a thinker portrait from Assets.xcassets, falling back to a
/// styled SF Symbol placeholder when no image is available.
struct PortraitView: View {
    let thinker: Thinker
    var size: PortraitSize = .card

    enum PortraitSize {
        case card       // fills a fixed height — used in ThinkerCardView / FeaturedThinkerCard
        case profile    // circular, fixed width/height — used in ThinkerProfileView

        var frameHeight: CGFloat { self == .card ? 180 : 120 }
        var iconFont: Font { self == .card ? .system(size: 56) : .system(size: 44) }
    }

    var body: some View {
        if UIImage(named: thinker.id) != nil {
            Image(thinker.id)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Color(.secondarySystemBackground)
            VStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .font(size.iconFont)
                    .foregroundStyle(.tertiary)
                Text(thinker.name.components(separatedBy: " ").prefix(1).joined())
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
