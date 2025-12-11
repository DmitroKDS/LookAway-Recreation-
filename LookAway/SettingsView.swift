import SwiftUI

var workTimeDuration: Int = 60*10
var longBreakDuration: Int = 2*60
var shortBreakDuration: Int = 20
var longBreakAfter: Int = 3

struct SettingsView: View {
    let closeAction: () -> Void

    var body: some View {
        NavigationView {
            TabsView()
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

struct TabsView: View {
    var body: some View {
        HStack {
            // Sidebar Navigation
            List {
                Section(header: Text("Preferences")) {
                    NavigationLink(destination: GeneralView()) {
                        Label("General", systemImage: "gearshape")
                    }
                    NavigationLink(destination: FocusModeView()) {
                        Label("Focus mode", systemImage: "circle.circle")
                    }
                    NavigationLink(destination: RestModeView()) {
                        Label("Rest mode", systemImage: "leaf")
                    }
                }
            }
            .listStyle(SidebarListStyle())
            .frame(width: 200)
            
            Text("Select a setting to view")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct GeneralView: View {
    var body: some View {
        Text("d")
    }
}

struct FocusModeView: View {
    @State private var hours: Int = 0
    @State private var minutes: Int = 10
    @State private var seconds: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Focus mode")
                .font(.headline)
                .fontWeight(.bold)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Duration")
                        .fontWeight(.semibold)
                    Spacer()
                    HStack(spacing: 5) {
                        // Hours Input
                        HStack(spacing: 2) {
                            TextField("0", value: $hours, formatter: NumberFormatter())
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 50)
                                .multilineTextAlignment(.center)
                                .onChange(of: hours) { _ in validateInputs() }
                            Text("H")
                                .foregroundColor(.gray)
                        }
                        // Minutes Input
                        HStack(spacing: 2) {
                            TextField("10", value: $minutes, formatter: NumberFormatter())
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 50)
                                .multilineTextAlignment(.center)
                                .onChange(of: minutes) { _ in validateInputs() }
                            Text("M")
                                .foregroundColor(.gray)
                        }
                        // Seconds Input
                        HStack(spacing: 2) {
                            TextField("0", value: $seconds, formatter: NumberFormatter())
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .frame(width: 50)
                                .multilineTextAlignment(.center)
                                .onChange(of: seconds) { _ in validateInputs() }
                            Text("S")
                                .foregroundColor(.gray)
                        }
                    }
                }

                Text("This is how long you'll work before your Mac suggests a break. If you're in the middle of something, you can choose to delay it.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(height: 20)
            }
            .padding()
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1) // Mimics systemGray4
            )

            Spacer()
        }
        .padding()
        .onAppear(perform: setInitialValues)
    }

    private func validateInputs() {
        if hours < 0 { hours = 0 }
        if minutes < 0 { minutes = 0 }
        if minutes > 59 { minutes = 59 }
        if seconds < 0 { seconds = 0 }
        if seconds > 59 { seconds = 59 }
        workTimeDuration = (hours * 3600) + (minutes * 60) + seconds
    }

    private func setInitialValues() {
        hours = workTimeDuration / 3600
        minutes = (workTimeDuration % 3600) / 60
        seconds = workTimeDuration % 60
    }
}

struct RestModeView: View {
    @State private var shortBreakMinutes: Int = 0
    @State private var shortBreakSeconds: Int = 59
    @State private var longBreakMinutes: Int = 3
    @State private var longBreakSeconds: Int = 0
    @State private var repeatAfterShortBreaks: Int = 3

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Short Breaks Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Short breaks")
                        .font(.headline)
                        .fontWeight(.bold)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Duration")
                                .fontWeight(.semibold)
                            Spacer()
                            HStack(spacing: 5) {
                                HStack(spacing: 2) {
                                    TextField("", value: $shortBreakMinutes, formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                        .onChange(of: shortBreakMinutes) { _ in validateShortBreakInputs()
                                            saveGlobalVariables()}
                                    Text("M")
                                        .foregroundColor(.gray)
                                }
                                HStack(spacing: 2) {
                                    TextField("", value: $shortBreakSeconds, formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                        .onChange(of: shortBreakSeconds) { _ in validateShortBreakInputs()
                                            saveGlobalVariables()}
                                    Text("S")
                                        .foregroundColor(.gray)
                                }
                            }
                        }

                        Text("During this period, your Mac will blur the screen(s) to give your eyes a rest.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                    )
                }

                // Long Breaks Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Long breaks")
                        .font(.headline)
                        .fontWeight(.bold)

                    VStack(alignment: .leading, spacing: 10) {
                        // Long Break Duration
                        HStack {
                            Text("Duration")
                                .fontWeight(.semibold)
                            Spacer()
                            HStack(spacing: 5) {
                                HStack(spacing: 2) {
                                    TextField("", value: $longBreakMinutes, formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                        .onChange(of: longBreakMinutes) { _ in validateLongBreakInputs()
                                            saveGlobalVariables()}
                                    Text("M")
                                        .foregroundColor(.gray)
                                }
                                HStack(spacing: 2) {
                                    TextField("", value: $longBreakSeconds, formatter: NumberFormatter())
                                        .textFieldStyle(.roundedBorder)
                                        .frame(width: 50)
                                        .multilineTextAlignment(.center)
                                        .onChange(of: longBreakSeconds) { _ in validateLongBreakInputs()
                                            saveGlobalVariables()}
                                    Text("S")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        
                        Divider()

                        // Repeat After Every
                        HStack {
                            Text("Repeat after every")
                                .fontWeight(.semibold)
                            Spacer()
                            HStack(spacing: 5) {
                                TextField("", value: $repeatAfterShortBreaks, formatter: NumberFormatter())
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 50)
                                    .multilineTextAlignment(.center)
                                    .onChange(of: repeatAfterShortBreaks) { _ in validateRepeatInputs()
                                        saveGlobalVariables()}
                                Text("short breaks")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                    )
                }

                Spacer()
            }
            .padding()
        }
        .onAppear {
            setInitialValues()
        }
    }

    private func validateShortBreakInputs() {
        if shortBreakMinutes < 0 { shortBreakMinutes = 0 }
        if shortBreakMinutes > 59 { shortBreakMinutes = 59 }
        if shortBreakSeconds < 0 { shortBreakSeconds = 0 }
        if shortBreakSeconds > 59 { shortBreakSeconds = 59 }
    }

    private func validateLongBreakInputs() {
        if longBreakMinutes < 0 { longBreakMinutes = 0 }
        if longBreakMinutes > 59 { longBreakMinutes = 59 }
        if longBreakSeconds < 0 { longBreakSeconds = 0 }
        if longBreakSeconds > 59 { longBreakSeconds = 59 }
    }

    private func validateRepeatInputs() {
        if repeatAfterShortBreaks < 1 { repeatAfterShortBreaks = 1 }
    }

    private func setInitialValues() {
        shortBreakMinutes = shortBreakDuration / 60
        shortBreakSeconds = shortBreakDuration % 60
        longBreakMinutes = longBreakDuration / 60
        longBreakSeconds = longBreakDuration % 60
        repeatAfterShortBreaks = longBreakAfter
    }

    private func saveGlobalVariables() {
        shortBreakDuration = (shortBreakMinutes * 60) + shortBreakSeconds
        longBreakDuration = (longBreakMinutes * 60) + longBreakSeconds
        longBreakAfter = repeatAfterShortBreaks
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(closeAction: {})
    }
}
