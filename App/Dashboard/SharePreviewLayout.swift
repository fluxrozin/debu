import Foundation

enum SharePreviewLayout {
    /// Use the sheet's available space. A form row has no reliable height until its content is sized.
    static func size(for image: CGSize, in viewport: CGSize) -> CGSize {
        // Allow for the inset form margins and leave the lower half for the switches.
        let width = viewport.width - 48
        guard width > 0, viewport.height > 0, image.width > 0, image.height > 0 else { return .zero }
        let scale = min(width / image.width, viewport.height * 0.5 / image.height)
        return CGSize(width: image.width * scale, height: image.height * scale)
    }
}
