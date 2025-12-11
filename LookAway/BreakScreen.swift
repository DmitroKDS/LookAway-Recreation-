import SwiftUI

var countdownLength = shortBreakDuration

let shortBreaks = [
    ("Pause and Blink", "Close your eyes for a few seconds and blink several times to keep them hydrated."),
    ("Look Far Away", "Focus on an object at least 20 feet away for 20 seconds."),
    ("Eye Palming Exercise", "Rub your palms together and gently cup them over your eyes for a soothing rest."),
    ("Stretch and Reset", "Stand up, stretch your arms, and relax your neck to reset your posture."),
    ("Screen Brightness Check", "Adjust your screen's brightness to avoid strain and ensure optimal comfort."),
    ("Follow the 20-20 Rule", "Every 20 minutes, look at something 20 feet away for 20 seconds."),
    ("Blink and Hydrate", "Blink frequently and drink some water to refresh your eyes and body."),
    ("Relax with Nature", "Take a moment to look at some greenery or a natural setting around you."),
    ("Adjust Your Posture", "Check your sitting position and align your back for better comfort."),
    ("Eye Roll Exercise", "Slowly roll your eyes in a circle to relax the muscles.")
]

let longBreaks = [
    ("Take a Walk Outside", "Step away from your desk and go for a 5-10 minute walk to clear your mind."),
    ("Meditate for a Moment", "Find a quiet spot, close your eyes, and focus on your breath to relax.")
]

struct BreakView: View {
    @State private var opacity: Double = 0.0
    @State private var countdown = countdownLength
    @State private var canSkip = true
    @State private var breakHeader: (title: String, body: String) = ("", "")
    var onTimerEnd: () -> Void

    
    var body: some View {
        ZStack {
            Image("break_bg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer().frame(height: 40)
                
                Text("Current time is \(Date(), style: .time)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Spacer()

                Text(breakHeader.title)
                    .font(.system(size: 60, weight: .bold))
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(breakHeader.body)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)

                Spacer().frame(height: 20)
                Rectangle()
                    .frame(width: 230, height: 2)
                    .foregroundColor(Color(red:100/255, green:100/255, blue:100/255))
                Spacer().frame(height: 1)

                Text(String(format: "%02d:%02d", countdown / 60, countdown % 60))
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))

                Spacer()

                if canSkip{
                    Button(action: {
                        countdown = 0
                    }) {
                        HStack(spacing: 15) {
                            ZStack {
                                Circle()
                                    .stroke(
                                        Color.white.opacity(0.2),
                                        lineWidth: 3
                                    )
                                
                                Circle()
                                    .trim(from: 0, to: CGFloat(max(0, countdownLength - countdown)) / 10)
                                    .stroke(
                                        Color.white.opacity(07),
                                        style: StrokeStyle(
                                            lineWidth: 3,
                                            lineCap: .round
                                        )
                                    )
                                    .rotationEffect(.degrees(-90))
                                    .animation(.linear, value: countdown)
                            }
                            .frame(width: 20, height: 20)
                            
                            
                            Text("Skip")
                                .font(.system(size: 18))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                    }
                    .background(Color(red:80/255, green:80/255, blue:80/255, opacity: 0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                    .disabled(true)
                    .buttonStyle(PlainButtonStyle())
                }
                else{
                    Button(action: {
                        countdown=0
                    }) {
                        HStack(spacing: 15) {
                            Image(systemName: "chevron.right.2")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 15, height: 15)
                            Text("Skip").font(.system(size: 18))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 10)
                    }
                    .background(Color(red:100/255, green:100/255, blue:100/255))
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                    .disabled(false)
                    .buttonStyle(PlainButtonStyle())
                }

                Spacer().frame(height: 60)
            }
            .padding()
        }
        .opacity(opacity)
        .onAppear(perform: fadeIn)
        .onDisappear(perform: fadeOut)
        .onAppear(perform: startCountdown)
    }
    
    
    private func fadeIn() {
        withAnimation(.easeIn(duration: 1.0)) {
            opacity = 1.0
        }
    }
    
    private func fadeOut() {
        withAnimation(.easeIn(duration: 1.0)) {
            opacity = 0.0
        }
    }

    private func startCountdown() {
        if toLongBreak==0{
            countdown = longBreakDuration
            countdownLength = longBreakDuration
            toLongBreak=longBreakAfter+1
        }
        else{
            countdown = shortBreakDuration
            countdownLength = shortBreakDuration
        }
        toLongBreak-=1
        breakHeader = getRandomBreak(isLongBreak: countdownLength == longBreakDuration)
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdownLength-countdown==10{
                canSkip=false
            }
            
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
                onTimerEnd() // Call the closure when the timer ends
            }
        }
    }
    
    private func getRandomBreak(isLongBreak: Bool) -> (title: String, body: String) {
        if isLongBreak {
            return longBreaks.randomElement() ?? ("Relax and Breathe", "Take a few minutes to sit back and breathe deeply.")
        } else {
            return shortBreaks.randomElement() ?? ("Quick Eye Rest", "Close your eyes and take a few deep breaths.")
        }
    }
}
