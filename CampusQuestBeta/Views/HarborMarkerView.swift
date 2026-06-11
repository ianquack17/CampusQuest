import SwiftUI

struct HarborMarkerView: View {
    let isNearby: Bool
    @State private var pulse = false

    var body: some View {
        VStack(spacing: -3) {
            ZStack {
                Circle()
                    .stroke(GameTheme.lakerGold.opacity(0.42), lineWidth: 5)
                    .frame(width: 62, height: 62)
                    .scaleEffect(isNearby && pulse ? 1.35 : 0.92)
                    .opacity(isNearby && pulse ? 0.08 : 0.7)

                Circle()
                    .fill(GameTheme.heroGradient)
                    .frame(width: 52, height: 52)
                    .overlay(Circle().stroke(GameTheme.lakerGold, lineWidth: 4))
                    .shadow(color: GameTheme.lakerBlue.opacity(0.32), radius: 16, x: 0, y: 9)

                Image(systemName: "anchor.fill")
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(.white)
            }

            Text(isNearby ? "Open Harbor" : "Harbor")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(GameTheme.lakerBlue.opacity(0.9), in: Capsule())
        }
        .onAppear { animateIfNeeded() }
        .onChange(of: isNearby) { _, _ in animateIfNeeded() }
    }

    private func animateIfNeeded() {
        guard isNearby else {
            pulse = false
            return
        }
        withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
            pulse = true
        }
    }
}
