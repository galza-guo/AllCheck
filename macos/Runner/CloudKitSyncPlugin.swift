import CloudKit
import FlutterMacOS

final class CloudKitSyncPlugin: NSObject, FlutterPlugin {
  private static let channelName = "allcheck/cloudkit_sync"
  private static let containerIdentifier = "iCloud.Gallant.G.AllCheck"
  private static let recordType = "AllCheckLibrary"
  private static let recordName = "allcheck-library-v1"
  private static let payloadKey = "payload"

  private let container = CKContainer(identifier: containerIdentifier)

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger
    )
    registrar.addMethodCallDelegate(CloudKitSyncPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "accountStatus":
      accountStatus(result: result)
    case "fetchLibrary":
      fetchLibrary(result: result)
    case "saveLibrary":
      guard
        let arguments = call.arguments as? [String: Any],
        let payload = arguments["payload"] as? String
      else {
        result(FlutterError(code: "invalid-arguments", message: "Missing sync payload.", details: nil))
        return
      }
      saveLibrary(
        payload: payload,
        expectedPayload: arguments["expectedPayload"] as? String,
        result: result
      )
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func accountStatus(result: @escaping FlutterResult) {
    container.accountStatus { status, error in
      self.complete(result) {
        if let error = error {
          return self.flutterError(error)
        }
        switch status {
        case .available:
          return "available"
        case .noAccount:
          return "noAccount"
        case .restricted:
          return "restricted"
        case .temporarilyUnavailable:
          return "temporarilyUnavailable"
        case .couldNotDetermine:
          return "unknown"
        @unknown default:
          return "unknown"
        }
      }
    }
  }

  private func fetchLibrary(result: @escaping FlutterResult) {
    database.fetch(withRecordID: recordID) { record, error in
      self.complete(result) {
        if let cloudError = error as? CKError, cloudError.code == .unknownItem {
          return nil
        }
        if let error = error {
          return self.flutterError(error)
        }
        return record?[Self.payloadKey] as? String
      }
    }
  }

  private func saveLibrary(
    payload: String,
    expectedPayload: String?,
    result: @escaping FlutterResult
  ) {
    database.fetch(withRecordID: recordID) { record, error in
      if let cloudError = error as? CKError, cloudError.code != .unknownItem {
        self.complete(result) { self.flutterError(cloudError) }
        return
      }
      if let error = error, !(error is CKError) {
        self.complete(result) { self.flutterError(error) }
        return
      }

      if let existingPayload = record?[Self.payloadKey] as? String,
         existingPayload != expectedPayload {
        self.complete(result) {
          ["saved": false, "serverPayload": existingPayload]
        }
        return
      }

      let target = record ?? CKRecord(recordType: Self.recordType, recordID: self.recordID)
      target[Self.payloadKey] = payload as CKRecordValue
      target["updatedAt"] = Date() as CKRecordValue
      self.database.save(target) { _, saveError in
        self.complete(result) {
          if let cloudError = saveError as? CKError,
             cloudError.code == .serverRecordChanged {
            let serverRecord = cloudError.userInfo[CKRecordChangedErrorServerRecordKey] as? CKRecord
            var response: [String: Any] = ["saved": false]
            if let serverPayload = serverRecord?[Self.payloadKey] as? String {
              response["serverPayload"] = serverPayload
            }
            return response
          }
          if let saveError = saveError {
            return self.flutterError(saveError)
          }
          return ["saved": true]
        }
      }
    }
  }

  private var database: CKDatabase { container.privateCloudDatabase }

  private var recordID: CKRecord.ID { CKRecord.ID(recordName: Self.recordName) }

  private func complete(_ result: @escaping FlutterResult, value: @escaping () -> Any?) {
    DispatchQueue.main.async { result(value()) }
  }

  private func flutterError(_ error: Error) -> FlutterError {
    let cloudError = error as? CKError
    return FlutterError(
      code: cloudError.map { "cloudkit-\($0.code.rawValue)" } ?? "cloudkit-error",
      message: error.localizedDescription,
      details: nil
    )
  }
}
