import Foundation

struct WatchSnapshot: Codable, Equatable {
  let schemaVersion: Int
  let locale: String
  let appName: String
  let requiresPhoneSetup: Bool
  var checklists: [WatchChecklist]

  static func decode(from dictionary: [String: Any]) -> WatchSnapshot? {
    guard JSONSerialization.isValidJSONObject(dictionary) else { return nil }
    do {
      let data = try JSONSerialization.data(withJSONObject: dictionary)
      return try JSONDecoder().decode(WatchSnapshot.self, from: data)
    } catch {
      return nil
    }
  }
}

struct WatchChecklist: Codable, Equatable, Identifiable {
  let id: String
  var runId: String?
  var title: String
  var actionLabel: String
  var readyMessage: String
  let nextTitle: String?
  let nextActionLabel: String?
  let nextReadyMessage: String?
  let nextItems: [WatchChecklistItem]?
  var checkedCount: Int
  var totalCount: Int
  var isReady: Bool
  var updatedAt: String
  var items: [WatchChecklistItem]

  static var timestampFormatter: ISO8601DateFormatter {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
  }

  mutating func apply(_ operation: PendingWatchOperation) {
    guard operation.runId == runId else { return }
    if operation.actionType == "resetChecklist" {
      runId = operation.nextRunId
      title = nextTitle ?? title
      actionLabel = nextActionLabel ?? actionLabel
      readyMessage = nextReadyMessage ?? readyMessage
      items = nextItems ?? items
      for index in items.indices { items[index].isChecked = false }
      totalCount = items.count
    } else {
      guard let index = items.firstIndex(where: { $0.id == operation.itemId }) else { return }
      items[index].isChecked = operation.isChecked
    }
    checkedCount = items.filter { $0.isChecked }.count
    isReady = totalCount > 0 && checkedCount == totalCount
    updatedAt = operation.changedAt
  }
}

struct WatchChecklistItem: Codable, Equatable, Identifiable {
  let id: String
  let label: String
  var isChecked: Bool
}

struct PendingWatchOperation: Codable, Equatable, Identifiable {
  let id: String
  let checklistId: String
  let itemId: String
  let isChecked: Bool
  let changedAt: String
  let type: String?
  let runId: String?
  let nextRunId: String?

  var actionType: String {
    type ?? "setItemChecked"
  }

  var dictionary: [String: Any] {
    var value: [String: Any] = [
      "type": actionType,
      "operationId": id,
      "checklistId": checklistId,
      "changedAt": changedAt,
    ]
    value["runId"] = runId
    value["nextRunId"] = nextRunId
    if actionType == "setItemChecked" {
      value["itemId"] = itemId
      value["isChecked"] = isChecked
    }
    return value
  }
}
