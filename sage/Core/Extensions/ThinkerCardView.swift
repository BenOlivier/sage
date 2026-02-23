import SwiftUI

struct ThinkerCardView: View {
    let thinker: Thinker

    var body: some View {
        VStack(spacing: 0) {
            PortraitView(thinker: thinker)
                .frame(height: 180)
                .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(thinker.name)
                    .font(.headline)
                Text(thinker.descriptor)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(thinker.years)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .glassEffect(in: .rect(cornerRadius: 16))
    }
}
