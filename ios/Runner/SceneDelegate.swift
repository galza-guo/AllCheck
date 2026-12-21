import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let shortcut = connectionOptions.shortcutItem {
      _ = ChecklistShortcuts.shared.open(shortcut)
    }
  }

  override func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    completionHandler(ChecklistShortcuts.shared.open(shortcutItem))
  }
}

final class ChecklistShortcuts {
  static let shared = ChecklistShortcuts()
  private let type = "allcheck.openChecklist"
  private var channel: FlutterMethodChannel?
  private var pending: String?
  private var ready = false

  func register(with registrar: FlutterPluginRegistrar) {
    ready = false
    let channel = FlutterMethodChannel(name: "allcheck/shortcuts", binaryMessenger: registrar.messenger())
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self, call.method == "update", let lists = call.arguments as? [[String: String]] else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.shortcutItems = lists.compactMap { list in
        guard let id = list["id"], let title = list["title"] else { return nil }
        return UIApplicationShortcutItem(
          type: self.type, localizedTitle: title, localizedSubtitle: nil,
          icon: UIApplicationShortcutIcon(systemImageName: "checklist"),
          userInfo: ["id": id as NSString]
        )
      }
      self.ready = true
      result(self.pending)
      self.pending = nil
    }
  }

  func open(_ item: UIApplicationShortcutItem) -> Bool {
    guard item.type == type, let id = item.userInfo?["id"] as? String else { return false }
    if ready {
      channel?.invokeMethod("openChecklist", arguments: id)
    } else {
      pending = id
    }
    return true
  }
}
