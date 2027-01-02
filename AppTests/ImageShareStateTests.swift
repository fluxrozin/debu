import Testing

@testable import Irohakari

@Suite struct ImageShareStateTests {
    private enum Failure: Error { case unavailable }

    @Test func successWaitsForSheetDismissal() {
        var share = ImageShareState(isPresented: true)
        share.finish(completed: true, error: nil)
        #expect(!share.isPresented)
        #expect(!share.shouldClosePreview)
        share.didDismiss = true
        #expect(share.shouldClosePreview)
    }

    @Test func successCanArriveAfterSheetDismissal() {
        var share = ImageShareState(isPresented: true)
        share.isPresented = false
        share.didDismiss = true
        #expect(!share.shouldClosePreview)
        share.finish(completed: true, error: nil)
        #expect(share.shouldClosePreview)
    }

    @Test func cancellationKeepsPreviewOpen() {
        var share = ImageShareState(isPresented: true)
        share.finish(completed: false, error: nil)
        share.didDismiss = true
        #expect(!share.shouldClosePreview)
    }

    @Test func errorKeepsPreviewOpenEvenIfActivityReportsCompletion() {
        var share = ImageShareState(isPresented: true)
        share.finish(completed: true, error: Failure.unavailable)
        share.didDismiss = true
        #expect(!share.shouldClosePreview)
    }
}
