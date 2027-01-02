/// UIKit reports the result and SwiftUI reports dismissal. Either can arrive first.
struct ImageShareState {
    var isPresented = false
    var didDismiss = false
    private var succeeded = false

    init(isPresented: Bool = false) {
        self.isPresented = isPresented
    }

    var shouldClosePreview: Bool { didDismiss && succeeded }

    mutating func finish(completed: Bool, error: (any Error)?) {
        isPresented = false
        succeeded = completed && error == nil
    }
}
