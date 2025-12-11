import SwiftUI

struct BreakCursorView: View {
    @State private var countdown = 5
    var onTimerEnd: () -> Void

    
    var body: some View {
        ZStack {
            // Gradient Border as a Rounded Rectangle
            RoundedRectangle(cornerRadius: 15)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color(red: 232.0 / 255.0, green: 105.0 / 255.0, blue: 210.0 / 255.0), Color(red: 181.0 / 255.0, green: 126.0 / 255.0, blue: 73.0 / 255.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
                .frame(width: 198, height: 53)

            // Background Fill
            RoundedRectangle(cornerRadius: 15)
                .fill(Color(red: 244.0 / 255.0, green: 244.0 / 255.0, blue: 244.0 / 255.0))
                .frame(width: 194, height: 49) // Slightly smaller to fit inside the border

            // Content
            HStack(spacing: 15) {
                Image("AppIcon")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 34, height: 34)

                Text("Starting break in \(countdown)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.black)
            }
        }
        .onAppear(perform: startCountdown)
        .frame(width: 200, height: 55)
    }

    
    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
                onTimerEnd()
            }
        }
    }
}
