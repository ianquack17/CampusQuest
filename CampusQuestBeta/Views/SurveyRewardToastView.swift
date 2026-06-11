import SwiftUI

struct SurveyRewardToastView: View {
    let event: SurveyRewardEvent

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(GameTheme.lakerGold).frame(width: 46, height: 46)
                Image(systemName: "anchor.fill").font(.system(size: 20, weight: .black)).foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Survey Complete")
                    .font(.system(.headline, design: .rounded, weight: .black))
                Text("+\(event.tokensEarned) Harbor Tokens at \(event.title)")
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(event.updatedTokenBalance)")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.lakerBlue)
        }
        .padding(14)
        .background(.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 18, x: 0, y: 10)
        .padding(.horizontal, 18)
    }
}
