import Combine
import Foundation
import WatchConnectivity
import WatchKit

final class WatchChecklistStore: NSObject, ObservableObject, WCSessionDelegate {
  private static let snapshotCacheKey = "allcheck.watch.snapshot"
  private static let pendingOperationsKey = "allcheck.watch.pending-operations"

  @Published private(set) var snapshot: WatchSnapshot?
  @Published private(set) var pendingOperations: [PendingWatchOperation] = []
  @Published private(set) var isRefreshing = false
  @Published private(set) var phoneUnavailable = false

  @Published var needsReview = false

  private let session: WCSession? = WCSession.isSupported() ? .default : nil

  override init() {
    super.init()
    loadCache()
    activate()
  }

  var localeIdentifier: String {
    snapshot?.locale ?? Locale.current.identifier
  }

  func checklist(id: String) -> WatchChecklist? {
    snapshot?.checklists.first { $0.id == id }
  }

  func isPending(checklistId: String, itemId: String) -> Bool {
    pendingOperations.contains {
      $0.checklistId == checklistId && $0.itemId == itemId
    }
  }

  func activate() {
    guard let session else { return }
    session.delegate = self
    if session.activationState != .activated {
      session.activate()
    }
  }

  func requestRefresh() {
    guard let session else {
      phoneUnavailable = true
      return
    }
    guard session.activationState == .activated else {
      isRefreshing = true
      activate()
      return
    }
    guard session.isReachable else {
      isRefreshing = false
      phoneUnavailable = true
      return
    }

    isRefreshing = true
    phoneUnavailable = false
    let action: [String: Any] = [
      "type": "refresh",
      "operationId": UUID().uuidString,
    ]
    session.sendMessage(action) { [weak self] reply in
      self?.handle(payload: reply)
    } errorHandler: { [weak self] _ in
      DispatchQueue.main.async {
        self?.isRefreshing = false
        self?.phoneUnavailable = true
      }
    }
  }

  @discardableResult
  func setItemChecked(
    checklistId: String,
    itemId: String,
    isChecked: Bool
  ) -> Bool {
    guard var snapshot else { return false }
    guard let checklistIndex = snapshot.checklists.firstIndex(where: { $0.id == checklistId }) else {
      return false
    }
    guard let itemIndex = snapshot.checklists[checklistIndex].items.firstIndex(where: { $0.id == itemId }) else {
      return false
    }

    let currentValue = snapshot.checklists[checklistIndex].items[itemIndex].isChecked
    guard currentValue != isChecked else { return false }
    let wasReady = snapshot.checklists[checklistIndex].isReady
    guard let runId = snapshot.checklists[checklistIndex].runId else {
      needsReview = true
      requestRefresh()
      return false
    }
    let changedAt = WatchChecklist.timestampFormatter.string(from: Date())
    let operation = PendingWatchOperation(
      id: UUID().uuidString,
      checklistId: checklistId,
      itemId: itemId,
      isChecked: isChecked,
      changedAt: changedAt,
      type: "setItemChecked",
      runId: runId,
      nextRunId: nil
    )
    snapshot.checklists[checklistIndex].apply(operation)
    self.snapshot = snapshot
    pendingOperations.append(operation)
    saveCache()

    let didComplete = !wasReady && snapshot.checklists[checklistIndex].isReady
    WKInterfaceDevice.current().play(didComplete ? .success : .click)
    sendNextOperation()
    return didComplete
  }

  func resetChecklist(checklistId: String) {
    guard var snapshot else { return }
    guard let checklistIndex = snapshot.checklists.firstIndex(where: { $0.id == checklistId }) else {
      return
    }
    guard snapshot.checklists[checklistIndex].checkedCount > 0 else { return }

    guard let runId = snapshot.checklists[checklistIndex].runId else {
      needsReview = true
      requestRefresh()
      return
    }
    let changedAt = WatchChecklist.timestampFormatter.string(from: Date())
    let operation = PendingWatchOperation(
      id: UUID().uuidString,
      checklistId: checklistId,
      itemId: "",
      isChecked: false,
      changedAt: changedAt,
      type: "resetChecklist",
      runId: runId,
      nextRunId: UUID().uuidString
    )
    snapshot.checklists[checklistIndex].apply(operation)
    self.snapshot = snapshot
    pendingOperations.append(operation)
    saveCache()

    WKInterfaceDevice.current().play(.directionDown)
    sendNextOperation()
  }

  // Deliver in order so a reset cannot overtake the last tick of a run.
  private var sending: String?

  private func sendNextOperation() {
    guard let operation = pendingOperations.first, sending != operation.id else { return }
    guard let session else { return }
    guard session.activationState == .activated else {
      activate()
      return
    }

    sending = operation.id
    if session.isReachable {
      session.sendMessage(operation.dictionary) { [weak self] reply in
        self?.handle(payload: reply)
      } errorHandler: { [weak self] _ in
        self?.queueForBackgroundDelivery(operation)
      }
    } else {
      queueForBackgroundDelivery(operation)
    }
  }

  private func queueForBackgroundDelivery(_ operation: PendingWatchOperation) {
    guard let session, session.activationState == .activated else { return }
    if !session.outstandingUserInfoTransfers.contains(where: {
      $0.userInfo["operationId"] as? String == operation.id
    }) {
      session.transferUserInfo(operation.dictionary)
    }
    DispatchQueue.main.async {
      self.phoneUnavailable = true
    }
  }

  private func flushPendingOperations() {
    sending = nil
    sendNextOperation()
  }

  private func handle(payload: [String: Any]) {
    DispatchQueue.main.async {
      let acknowledgedIds = Set(payload["acknowledgedOperationIds"] as? [String] ?? [])
      let rejectedIds = Set(payload["rejectedOperationIds"] as? [String] ?? [])
      if self.pendingOperations.contains(where: { rejectedIds.contains($0.id) }) {
        self.needsReview = true
      }
      self.pendingOperations.removeAll {
        acknowledgedIds.contains($0.id) || rejectedIds.contains($0.id)
      }

      if
        let snapshotDictionary = payload["snapshot"] as? [String: Any],
        var receivedSnapshot = WatchSnapshot.decode(from: snapshotDictionary)
      {
        self.applyPendingOperations(to: &receivedSnapshot)
        self.snapshot = receivedSnapshot
        self.phoneUnavailable = false
      }

      self.isRefreshing = false
      self.saveCache()
      self.sendNextOperation()
    }
  }

  private func applyPendingOperations(to snapshot: inout WatchSnapshot) {
    for operation in pendingOperations {
      guard let checklistIndex = snapshot.checklists.firstIndex(where: { $0.id == operation.checklistId }) else {
        continue
      }
      snapshot.checklists[checklistIndex].apply(operation)
    }
  }

  private func loadCache() {
    let defaults = UserDefaults.standard
    if
      let data = defaults.data(forKey: Self.snapshotCacheKey),
      let value = try? JSONDecoder().decode(WatchSnapshot.self, from: data)
    {
      snapshot = value
    }
    if
      let data = defaults.data(forKey: Self.pendingOperationsKey),
      let values = try? JSONDecoder().decode([PendingWatchOperation].self, from: data)
    {
      pendingOperations = values
      if var snapshot {
        applyPendingOperations(to: &snapshot)
        self.snapshot = snapshot
      }
    }
  }

  private func saveCache() {
    let defaults = UserDefaults.standard
    if let snapshot, let data = try? JSONEncoder().encode(snapshot) {
      defaults.set(data, forKey: Self.snapshotCacheKey)
    }
    if let data = try? JSONEncoder().encode(pendingOperations) {
      defaults.set(data, forKey: Self.pendingOperationsKey)
    }
  }

  func session(
    _ session: WCSession,
    activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    guard activationState == .activated else {
      DispatchQueue.main.async {
        self.isRefreshing = false
        self.phoneUnavailable = true
      }
      return
    }
    if !session.receivedApplicationContext.isEmpty {
      handle(payload: session.receivedApplicationContext)
    }
    DispatchQueue.main.async {
      self.flushPendingOperations()
      self.requestRefresh()
    }
  }

  func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
    handle(payload: applicationContext)
  }

  func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
    handle(payload: message)
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async {
      self.phoneUnavailable = !session.isReachable
      if session.isReachable {
        self.flushPendingOperations()
      }
    }
  }
}
