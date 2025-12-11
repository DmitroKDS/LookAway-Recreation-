import Cocoa
import SwiftUI

struct CustomNotificationView: View {
    @State private var isHovered = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "face.smiling")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .background(
                        LinearGradient(gradient: Gradient(colors: [Color.pink, Color.orange]),
                                       startPoint: .top,
                                       endPoint: .bottom)
                            .clipShape(Circle())
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Almost time - 04:59")
                        .font(.headline)
                        .fontWeight(.bold)
                    HStack {
                        Label("1 Skipped", systemImage: "chevron.forward.circle")
                            .font(.subheadline)
                        Label("15 mins without break", systemImage: "clock")
                            .font(.subheadline)
                    }
                    .foregroundColor(.secondary)
                }
                Spacer()
                
                Button(action: {
                    // Handle close action
                }) {
                    Image(systemName: "xmark")
                        .font(.headline)
                }
                .buttonStyle(BorderlessButtonStyle())
            }
            
            Text("Your eyes will appreciate a quick rest")
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Button(action: {
                // Handle "Start this break now"
            }) {
                Text("Start this break now")
                    .fontWeight(.medium)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isHovered ? Color.gray.opacity(0.2) : Color.gray.opacity(0.1))
                    .cornerRadius(8)
                    .onHover { hovering in
                        isHovered = hovering
                    }
            }
            
            Text("Hover for more options")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .frame(maxWidth: 300)
    }
}

class NotificationWindow: NSWindow {
    init() {
        let contentView = CustomNotificationView()
        let hostingController = NSHostingController(rootView: contentView)
        
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 150),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        
        self.contentView = hostingController.view
        self.isOpaque = false
        self.backgroundColor = .clear
        self.level = .floating
        self.hasShadow = true
        self.collectionBehavior = .canJoinAllSpaces
    }
}

func showNotification() {
    let window = NotificationWindow()
    if let screen = NSScreen.main {
        let screenFrame = screen.frame
        let x = screenFrame.midX - 150
        let y = screenFrame.maxY - 100
        window.setFrameOrigin(NSPoint(x: x, y: y))
    }
    window.makeKeyAndOrderFront(nil)
    
    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
        window.close()
    }
}
