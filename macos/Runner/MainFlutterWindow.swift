import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    // Let Flutter draw behind the native title bar while keeping the standard
    // macOS close, minimize, and zoom buttons.
    self.styleMask.insert(.fullSizeContentView)
    self.titleVisibility = .hidden
    self.titlebarAppearsTransparent = true

    RegisterGeneratedPlugins(registry: flutterViewController)
    CloudKitSyncPlugin.register(
      with: flutterViewController.registrar(forPlugin: "CloudKitSyncPlugin")
    )

    super.awakeFromNib()
  }
}
