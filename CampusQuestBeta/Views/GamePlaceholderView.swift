import SwiftUI

struct GamePlaceholderView: View {
    let title: String
    let subtitle: String
    let iconName: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.90, green: 0.96, blue: 1.0), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(GameTheme.heroGradient)
                        .frame(width: 132, height: 132)
                        .shadow(color: GameTheme.lakerBlue.opacity(0.28), radius: 20, x: 0, y: 12)
                    Image(systemName: iconName)
                        .font(.system(size: 54, weight: .black))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 10) {
                    Text(title)
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                        .foregroundStyle(GameTheme.ink)
                    Text(subtitle)
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Button("Back to Map") { dismiss() }
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(GameTheme.heroGradient, in: Capsule())

                Spacer()
            }
        }
    }
}
