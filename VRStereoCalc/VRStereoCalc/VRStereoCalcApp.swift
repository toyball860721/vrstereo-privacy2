import SwiftUI

@main
struct VRStereoCalcApp: App {
    @StateObject private var settings = AppSettings()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .preferredColorScheme(settings.darkMode ? .dark : .light)
        }
    }
}
