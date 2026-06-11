import SwiftUI

struct DiscoveryMarkerView: View {
    let discovery: Discovery
    let status: DiscoveryStatus
    @State private var pulse = false

    var body: some View {
        VStack(spacing: -4) {
            ZStack {
                if status == .locked {
                    Circle()
                        .stroke(rarityColor.opacity(0.35), lineWidth: 4)
                        .frame(width: 44, height: 44)
                        .scaleEffect(pulse ? 1.45 : 0.8)
                        .opacity(pulse ? 0.05 : 0.75)
                }

                Circle()
                    .fill(status == .unlocked ? rarityColor : GameTheme.ink.opacity(0.72))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(.white.opacity(0.88), lineWidth: 3))
                    .shadow(color: rarityColor.opacity(0.28), radius: 10, x: 0, y: 6)

                Image(systemName: status == .unlocked ? discovery.iconName : "questionmark")
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(.white)
            }

            Text(status == .unlocked ? discovery.rarity.rawValue : "Signal")
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(rarityColor.opacity(status == .unlocked ? 0.92 : 0.72), in: Capsule())
        }
        .onAppear { updatePulse() }
        .onChange(of: status) { _, _ in updatePulse() }
        .animation(.spring(response: 0.36, dampingFraction: 0.68), value: status)
    }

    private func updatePulse() {
        guard status == .locked else {
            pulse = false
            return
        }
        withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
            pulse = true
        }
    }

    private var rarityColor: Color {
        switch discovery.rarity {
        case .common: return GameTheme.questGreen
        case .rare: return GameTheme.questBlue
        case .epic: return Color(red: 0.56, green: 0.25, blue: 0.95)
        case .legendary: return GameTheme.lakerGold
        }
    }
}
