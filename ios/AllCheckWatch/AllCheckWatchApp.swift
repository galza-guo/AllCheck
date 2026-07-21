import SwiftUI

@main
struct AllCheckWatchApp: App {
  @StateObject private var store = WatchChecklistStore()

  var body: some Scene {
    WindowGroup {
      NavigationStack {
        WatchLibraryView(store: store)
      }
      .tint(AllCheckWatchColors.accent)
      .environment(\.locale, Locale(identifier: store.localeIdentifier))
    }
  }
}

enum AllCheckWatchColors {
  static let accent = Color(red: 108 / 255, green: 122 / 255, blue: 96 / 255)
  static let glow = Color(red: 184 / 255, green: 200 / 255, blue: 159 / 255)
  static let gold = Color(red: 214 / 255, green: 197 / 255, blue: 122 / 255)
}
