import SwiftUI

struct BreakNotificationView: View {
    @State private var countdown = 10
    @State private var moreOptions = false

    var onTimerEnd: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Top Section
            HStack(spacing: 15) {
                VStack {
                    Image("AppIcon")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60, height: 60)
                    Spacer()
                }
                .padding(.top, 5)
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("Almost time - \(50 + countdown) sec")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    HStack(spacing: 6) {
                        optionTag(icon: "chevron.right.2", text: "\(skips) Skipped")
                        optionTag(icon: "eye.slash", text: "\(length/60) mins without break")
                    }
                    Spacer().frame(height: 4)
                    
                    Text("Your eyes will appreciate a quick rest")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black.opacity(0.6))
                        .padding(.top, 2)
                }
                Spacer()
                
                VStack {
                    Button(action: {
                        countdown = 0
                    }) {
                        countdownButton
                    }
                    .buttonStyle(PlainButtonStyle())
                    Spacer()
                }
                .padding(.top, 5)
            }
            .padding()
            .frame(width: 600, height: 130)
            .background(Color(red: 240 / 255, green: 240 / 255, blue: 240 / 255))
            
            // Bottom Section
            HStack(spacing: 15) {
                Button(action: {
                    timeElapsed = length
                    countdown = 0
                }) {
                    Text("Start this break now")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 9)
                        .background(Color(red: 200 / 255, green: 200 / 255, blue: 200 / 255))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                .buttonStyle(PlainButtonStyle())
                
                if moreOptions {
                    optionButton("+1 min") {
                        length += 60
                        updateToBreakText=true
                        countdown = 0
                    }
                    optionButton("+5 min") {
                        length += 300
                        updateToBreakText=true
                        countdown = 0
                    }
                    optionButton("Skip break") {
                        skips+=1
                        skipBreak = true
                        timeElapsed = length
                        countdown = 0
                    }
                } else {
                    Text("Hover for more options")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .frame(width: 600, height: 70)
            .background(Color(red: 225 / 255, green: 225 / 255, blue: 225 / 255))
            .onHover { isHovered in
                withAnimation {
                    self.moreOptions = isHovered
                }
            }
        }
        .cornerRadius(20)
        .frame(width: 615, height: 215)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(red: 240 / 255, green: 240 / 255, blue: 249 / 255), lineWidth: 4)
                .frame(width: 604, height: 202)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(red: 200 / 255, green: 200 / 255, blue: 200 / 255), lineWidth: 2)
                .frame(width: 600, height: 200)
        )
        .onAppear(perform: startCountdown)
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
    
    private func optionTag(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 10, height: 10)
                .foregroundColor(.black.opacity(0.4))
            Text(text)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.black.opacity(0.5))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.gray.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var countdownButton: some View {
        ZStack {
            Circle()
                .stroke(Color(red: 203 / 255, green: 203 / 255, blue: 203 / 255), lineWidth: 3)
                .frame(width: 30, height: 30)
            
            Circle()
                .trim(from: 0, to: CGFloat(countdown) / 10)
                .stroke(
                    Color(red: 34 / 255, green: 34 / 255, blue: 34 / 255),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear, value: countdown)
                .frame(width: 30, height: 30)
            
            Circle()
                .fill(Color(red: 203 / 255, green: 203 / 255, blue: 203 / 255))
                .frame(width: 24, height: 24)
            
            Image(systemName: "xmark")
                .resizable()
                .scaledToFit()
                .frame(width: 10, height: 10)
                .foregroundColor(Color(red: 34 / 255, green: 34 / 255, blue: 34 / 255))
                .font(.system(size: 60, weight: .bold))
        }
    }

    private func optionButton(_ text: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(red: 200 / 255, green: 200 / 255, blue: 200 / 255), lineWidth: 2)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    BreakNotificationView {
        print("Timer Ended")
    }
}
