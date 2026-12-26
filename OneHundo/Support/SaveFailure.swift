import SwiftData
import SwiftUI

struct SaveFailure: Identifiable {
  let id: UUID
  let retry: @MainActor () -> Void

  init(
    retry: @escaping @MainActor () -> Void
  ) {
    id = UUID()
    self.retry = retry
  }
}

/// The pending retry belongs to the screen
/// that initiated the write.
struct SaveAction: DynamicProperty {
  @State private var failure: SaveFailure?

  var alert: Binding<SaveFailure?> {
    Binding {
      failure
    } set: { value in
      failure = value
    }
  }

  /// Retry the original edit, including
  /// its inputs, after rolling it back.
  @MainActor
  func save<Output>(
    in context: ModelContext,
    change: @escaping @MainActor ()
      -> Output,
    success: @escaping @MainActor (Output)
      -> Void
  ) {
    if let result = context.commit(change) {
      success(result)
    } else {
      failure = SaveFailure {
        save(
          in: context,
          change: change,
          success: success
        )
      }
    }
  }
}
