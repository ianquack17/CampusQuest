import SwiftUI

struct QuestMarkerView: View {
    let status: QuestStatus
    let points: Int
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: -3) {
            ZStack {
                if status == .available {
                    Circle()
                        .stroke(GameTheme.questOrange.opacity(0.45), lineWidth: 5)
                        .frame(width: 58, height: 58)
                        .scaleEffect(isPulsing ? 1.45 : 0.85)
                        .opacity(isPulsing ? 0.05 : 0.7)
                }

                QuestIconView(status: status, size: 46)
                    .scaleEffect(status == .available && isPulsing ? 1.08 : 1)
                    .saturation(status == .completed ? 0.78 : 1)
            }

            Text(status == .undiscovered ? "???" : "+\(points)")
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(GameTheme.ink.opacity(0.82), in: Capsule())
        }
        .onAppear {
            updatePulse(for: status)
        }
        .onChange(of: status) { _, newStatus in
            updatePulse(for: newStatus)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.62), value: status)
        .accessibilityLabel("Quest marker, \(status.title)")
    }

    private func updatePulse(for status: QuestStatus) {
        guard status == .available else {
            isPulsing = false
            return
        }

        withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
            isPulsing = true
        }
    }
}
