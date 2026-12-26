import Foundation
import SwiftData

extension ModelContext {
  /// Start from a clean boundary so a
  /// rollback only undoes this action.
  /// Return its result only after saving.
  @MainActor
  func commit<Value>(
    saving: (() throws -> Void)? = nil,
    _ change: () -> Value
  ) -> Value? {
    let write = saving ?? {
      try Save.persist(self)
    }
    do {
      if hasChanges { try write() }
    } catch {
      return nil
    }
    let result = change()
    do {
      try write()
      return result
    } catch {
      rollback()
      return nil
    }
  }
}

@MainActor
private enum Save {
  private static var failNext = {
    let args = ProcessInfo.processInfo
      .arguments
    return args.contains("-uiTesting")
      && args.contains("-failFirstSave")
  }()

  static func persist(
    _ context: ModelContext
  ) throws {
    if failNext {
      failNext = false
      throw CocoaError(.fileWriteOutOfSpace)
    }
    try context.save()
  }
}
