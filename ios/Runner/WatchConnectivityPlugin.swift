import Flutter
import WatchConnectivity

final class WatchConnectivityPlugin: NSObject, FlutterPlugin, WCSessionDelegate {
  static let shared = WatchConnectivityPlugin()

  private static let channelName = "allcheck/watch_connectivity"
  private static let pendingActionsKey = "allcheck.watch.pending-actions"
  private static let acknowledgementsKey = "allcheck.watch.acknowledgements"
  private static let latestSnapshotKey = "allcheck.watch.latest-snapshot"

  private var channel: FlutterMethodChannel?
  private var isDrainingActions = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    shared.channel = channel
    registrar.addMethodCallDelegate(shared, channel: channel)
    shared.activate()
    shared.drainPendingActions()
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "activate":
      activate()
      result(nil)
    case "publishSnapshot":
      guard
        let arguments = call.arguments as? [String: Any],
        let snapshot = arguments["snapshot"] as? [String: Any]
      else {
        result(
          FlutterError(
            code: "invalid-arguments",
            message: "Missing watch snapshot.",
            details: nil
          )
        )
        return
      }
      publish(snapshot: snapshot)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func activate() {
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    session.delegate = self
    if session.activationState != .activated {
      session.activate()
    }
  }

  private func publish(snapshot: [String: Any]) {
    UserDefaults.standard.set(snapshot, forKey: Self.latestSnapshotKey)
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    guard session.activationState == .activated else {
      activate()
      return
    }

    let payload = payload(snapshot: snapshot)
    do {
      try session.updateApplicationContext(payload)
    } catch {
      // The next state change or app launch republishes the latest snapshot.
    }

    if session.isReachable {
      session.sendMessage(payload, replyHandler: nil, errorHandler: nil)
    }
  }

  private func payload(snapshot: [String: Any]) -> [String: Any] {
    [
      "snapshot": snapshot,
      "acknowledgedOperationIds": acknowledgedOperationIds,
    ]
  }

  private var acknowledgedOperationIds: [String] {
    get {
      UserDefaults.standard.stringArray(forKey: Self.acknowledgementsKey) ?? []
    }
    set {
      UserDefaults.standard.set(Array(newValue.suffix(50)), forKey: Self.acknowledgementsKey)
    }
  }

  private func acknowledge(_ operationId: String?) {
    guard let operationId, !operationId.isEmpty else { return }
    var values = acknowledgedOperationIds
    values.removeAll { $0 == operationId }
    values.append(operationId)
    acknowledgedOperationIds = values
  }

  private func receive(
    action: [String: Any],
    replyHandler: (([String: Any]) -> Void)? = nil
  ) {
    guard let channel else {
      enqueue(action)
      replyHandler?(["pending": true])
      return
    }

    let method: String
    switch action["type"] as? String {
    case "setItemChecked":
      method = "setItemChecked"
    case "resetChecklist":
      method = "resetChecklist"
    default:
      method = "refresh"
    }
    DispatchQueue.main.async {
      channel.invokeMethod(method, arguments: action) { [weak self] response in
        guard let self else { return }
        if response is FlutterError {
          self.enqueue(action)
          replyHandler?(["pending": true])
          return
        }

        self.acknowledge(action["operationId"] as? String)
        if
          let values = response as? [String: Any],
          let snapshot = values["snapshot"] as? [String: Any]
        {
          self.publish(snapshot: snapshot)
          replyHandler?(self.payload(snapshot: snapshot))
        } else if
          let snapshot = UserDefaults.standard.dictionary(forKey: Self.latestSnapshotKey)
        {
          replyHandler?(self.payload(snapshot: snapshot))
        } else {
          replyHandler?(["acknowledgedOperationIds": self.acknowledgedOperationIds])
        }
      }
    }
  }

  private var pendingActions: [[String: Any]] {
    get {
      UserDefaults.standard.array(forKey: Self.pendingActionsKey) as? [[String: Any]] ?? []
    }
    set {
      UserDefaults.standard.set(newValue, forKey: Self.pendingActionsKey)
    }
  }

  private func enqueue(_ action: [String: Any]) {
    let operationId = action["operationId"] as? String
    var values = pendingActions
    if
      let operationId,
      values.contains(where: { $0["operationId"] as? String == operationId })
    {
      return
    }
    values.append(action)
    pendingActions = values
  }

  private func drainPendingActions() {
    guard channel != nil, !isDrainingActions else { return }
    var values = pendingActions
    guard !values.isEmpty else { return }
    isDrainingActions = true
    let action = values.removeFirst()
    pendingActions = values
    receive(action: action) { [weak self] _ in
      guard let self else { return }
      self.isDrainingActions = false
      self.drainPendingActions()
    }
  }

  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    guard activationState == .activated else { return }
    if let snapshot = UserDefaults.standard.dictionary(forKey: Self.latestSnapshotKey) {
      publish(snapshot: snapshot)
    }
    drainPendingActions()
  }

  func sessionDidBecomeInactive(_ session: WCSession) {}

  func sessionDidDeactivate(_ session: WCSession) {
    session.activate()
  }

  func session(
    _ session: WCSession,
    didReceiveMessage message: [String: Any],
    replyHandler: @escaping ([String: Any]) -> Void
  ) {
    receive(action: message, replyHandler: replyHandler)
  }

  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
    receive(action: userInfo)
  }
}
