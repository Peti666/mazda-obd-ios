import SwiftUI

@main
struct MazdaOBDApp: App {
    @StateObject private var obd = OBDManager()
    var body: some Scene {
        WindowGroup { ContentView().environmentObject(obd) }
    }
}
