import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    WatchConnectivityPlugin.shared.activate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ChecklistShortcuts") {
      ChecklistShortcuts.shared.register(with: registrar)
    }
    #if !ALLCHECK_UNSIGNED
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "CloudKitSyncPlugin"
    ) {
      CloudKitSyncPlugin.register(with: registrar)
    }
    #endif
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "WatchConnectivityPlugin"
    ) {
      WatchConnectivityPlugin.register(with: registrar)
    }
  }
}
