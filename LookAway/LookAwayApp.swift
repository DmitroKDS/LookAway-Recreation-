//
//  LookAwayApp.swift
//  LookAway
//
//  Created by Дмитрий Кривулянский on 18.11.2024.
//

import SwiftUI
import UserNotifications
import AppKit

var isBreak: Bool = false
var breakWindow: NSWindow?
var breakCursorWindow: NSWindow?
var breakNotificationWindow: NSWindow?

var toLongBreak: Int = longBreakAfter

var length: Int = 10 * 60
var timeElapsed = 0
var skipBreak: Bool = false
var updateToBreakText: Bool = false

var skips: Int = 0

@main
struct LookAwayApp: App {
    @StateObject var workTimer=WorkTimer()
    @State private var settingsWindow: NSWindow?
    
    var body: some Scene {
        
        MenuBarExtra(){
            if !workTimer.isStart {
                Button("Start LookAway"){
                    workTimer.startTimer()
                }.keyboardShortcut("r", modifiers: [.shift, .command])
            }
            else{
                Menu("Your break begins in \(Date()+TimeInterval(workTimer.remainingTime), style: .time)"){
                    Button("Start this break now"){
                        timeElapsed=length
                    }
                    
                    Divider()
                    
                    Button("Add 1 minute"){
                        length+=60
                        updateToBreakText=true
                    }
                    
                    Button("Add 5 minute"){
                        length+=300
                        updateToBreakText=true
                    }
                    
                    Divider()
                    
                    Button("Skip this break"){
                        skipBreak=true
                        skips+=1
                    }
                    
                }
                
                Button("Stop LookAway"){
                    workTimer.deleteTimer()
                    workTimer.menuLabel=""
                }.keyboardShortcut("t", modifiers: [.shift, .command])
            }
            Divider()
            Button("About"){
                
            }
            Button("Check for updates..."){
                
            }
            Divider()
            Button("Activate your license..."){
                
            }
            Divider()
            Button("Settings"){
                openSettingsWindow()
            }.keyboardShortcut(",", modifiers: .command)
            Divider()
            Button("Quit"){
                NSApp.terminate(nil)
            }.keyboardShortcut("q", modifiers: .command)
        } label: {
            Image("MenuIcon")
            Text(workTimer.menuLabel)
        }
    }
    
    private func openSettingsWindow() {
        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            return
        }

        let hostingView = NSHostingView(rootView: SettingsView(closeAction: closeSettingsWindow))
        let newWindow = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 700, height: 500),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        newWindow.center()
        newWindow.contentView = hostingView
        newWindow.title = "Settings"
        newWindow.isReleasedWhenClosed = false
        newWindow.makeKeyAndOrderFront(nil)

        settingsWindow = newWindow
    }
    
    
    private func closeSettingsWindow() {
        settingsWindow?.close()
        settingsWindow = nil
    }

}


class WorkTimer: ObservableObject{
    
    init() {
    }
    
    var timer: Timer? = nil
    
    @Published  var isTimerOn: Bool = false
    @Published var isStart: Bool = false
    
    var remainingTime: Int{
        length - timeElapsed
    }
    
    @Published var menuLabel = ""
    
    func startTimer(){
        length = workTimeDuration
        isStart = true
        isTimerOn = true
        setTime()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {_ in
            if !isBreak && !isLaptopLidOpen(){
                if updateToBreakText{
                    self.menuLabel = " \(self.remainingTime/60) min"
                    updateToBreakText=false
                }
                
                if self.remainingTime == 5{
                    showBreakCursorScreen()
                }
                else if self.remainingTime == 60{
                    showTimeToBreakNotification()
                }

                
                self.setTime()
                
                if self.remainingTime > 0{
                    timeElapsed += 1
                } else {
                    self.menuLabel=""
                    if !skipBreak{
                        showBreakScreen()
                        skips=0
                    }
                    skipBreak=false
                    self.stopTimer()
                    self.resetTimer()
                    self.startTimer()
                }
            }
            
            if isLaptopLidOpen(){
                self.stopTimer()
                self.resetTimer()
                self.startTimer()
                
                self.setTime()
            }
        }
        
    }
    
    func setTime(){
        if remainingTime < 60{
            menuLabel = " \(remainingTime) sec"
        }
        else if remainingTime % 60 == 0{
            menuLabel = " \(remainingTime/60) min"
        }
        else if remainingTime==length{
            menuLabel = " \(remainingTime/60) min"
        }
    }
    
    func stopTimer(){
        if isTimerOn{
            isTimerOn = false
            timer?.invalidate()
        }
    }
    
    func resetTimer(){
        timeElapsed = 0
        isTimerOn = false
    }
    
    func deleteTimer(){
        stopTimer()
        resetTimer()
        isStart=false
    }
}



func showBreakScreen() {
    guard let screen = NSScreen.main else { return }

    let window = NSWindow(
        contentRect: screen.frame,
        styleMask: [.borderless],
        backing: .buffered,
        defer: false
    )

    window.isOpaque = true
    window.backgroundColor = .clear
    window.level = .screenSaver
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenPrimary, .stationary]
    window.isMovable = false
    window.isMovableByWindowBackground = false
    window.isReleasedWhenClosed = false

    window.standardWindowButton(.closeButton)?.isHidden = true
    window.standardWindowButton(.miniaturizeButton)?.isHidden = true
    window.standardWindowButton(.zoomButton)?.isHidden = true

    window.contentView = NSHostingView(rootView: BreakView(onTimerEnd: {
        window.close()
        breakWindow = nil
        isBreak=false
    }))

    window.makeKeyAndOrderFront(nil)

    NSApp.activate(ignoringOtherApps: true)

    breakWindow = window
    isBreak=true
}


func showBreakCursorScreen() {
    let window = NSWindow(
        contentRect: NSRect(x: 700, y: 200, width: 200, height: 55),
        styleMask: [.borderless],
        backing: .buffered,
        defer: false
    )

    window.isOpaque = true
    window.backgroundColor = .clear
    window.level = .floating
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenPrimary, .stationary]
    window.isMovable = false
    window.isMovableByWindowBackground = false
    window.isReleasedWhenClosed = false
    window.ignoresMouseEvents = true

    window.standardWindowButton(.closeButton)?.isHidden = true
    window.standardWindowButton(.miniaturizeButton)?.isHidden = true
    window.standardWindowButton(.zoomButton)?.isHidden = true

    window.contentView = NSHostingView(rootView: BreakCursorView(onTimerEnd: {
        window.close()
        breakCursorWindow = nil
    }))
    
    window.makeKeyAndOrderFront(nil)

    breakCursorWindow = window
    
    let cursorLocation = NSEvent.mouseLocation
    window.setFrameOrigin(NSPoint(x: cursorLocation.x + 15, y: cursorLocation.y - 50))
    
    Timer.scheduledTimer(withTimeInterval: 0.005, repeats: true) { timer in
        if breakCursorWindow == nil{
            timer.invalidate()
        }
        
        let cursorLocation = NSEvent.mouseLocation
        window.setFrameOrigin(NSPoint(x: cursorLocation.x + 15, y: cursorLocation.y - 50))
    }
}


func showTimeToBreakNotification() {
    guard let screen = NSScreen.main else { return }
    
    let window = NSWindow(
        contentRect: NSRect(x: screen.frame.width-610, y: screen.frame.height-260, width: 615, height: 215),
        styleMask: [.borderless],
        backing: .buffered,
        defer: false
    )

    window.isOpaque = false
    window.backgroundColor = .clear
    window.level = .floating
    window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    window.isMovable = false
    window.isMovableByWindowBackground = false
    window.isReleasedWhenClosed = false

    window.standardWindowButton(.closeButton)?.isHidden = true
    window.standardWindowButton(.miniaturizeButton)?.isHidden = true
    window.standardWindowButton(.zoomButton)?.isHidden = true

    window.contentView = NSHostingView(rootView: BreakNotificationView(onTimerEnd: {
        window.close()
        breakNotificationWindow = nil
    }))
    
    window.makeKeyAndOrderFront(nil)
    
    breakNotificationWindow = window
}
