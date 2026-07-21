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
  let title: String
  let actionLabel: String
  let readyMessage: String
  var checkedCount: Int
  let totalCount: Int
  var isReady: Bool
  var updatedAt: String
  var items: [WatchChecklistItem]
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
    if actionType == "setItemChecked" {
      value["itemId"] = itemId
      value["isChecked"] = isChecked
    }
    return value
  }
}
