import AppKit
import IOSurface

@MainActor
final class TextureRenderer {
    private var images: [String: CGImage] = [:]

    func render(_ variant: TextureVariant, size: CGSize, scale: CGFloat) -> IOSurface? {
        let width = Int((size.width * scale).rounded())
        let height = Int((size.height * scale).rounded())
        guard
            width > 0, height > 0,
            let space = CGColorSpace(name: CGColorSpace.sRGB),
            let surface = IOSurface(properties: [
                .width: width,
                .height: height,
                .bytesPerElement: 4,
                .pixelFormat: kCVPixelFormatType_32BGRA,
            ])
        else { return nil }

        surface.lock(options: [], seed: nil)
        defer { surface.unlock(options: [], seed: nil) }
        guard let context = CGContext(
            data: surface.baseAddress,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: surface.bytesPerRow,
            space: space,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else { return nil }
        if let colorSpace = space.copyPropertyList() {
            IOSurfaceSetValue(surface as IOSurfaceRef, kIOSurfaceColorSpace, colorSpace)
        }

        context.scaleBy(x: scale, y: scale)
        context.interpolationQuality = .high
        let bounds = CGRect(origin: .zero, size: size)

        if let background = variant.background {
            context.setFillColor(background)
            context.fill(bounds)
        }

        variant.layers.forEach { layer in
            context.setBlendMode(layer.blend)
            switch layer.fit {
            case .tile(let tile):
                guard let image = image(named: layer.image, scale: scale) else { return }
                context.draw(image, in: CGRect(origin: .zero, size: tile), byTiling: true)
            case .cover:
                guard let image = image(named: layer.image, scale: 2) else { return }
                context.draw(image, in: coverRect(for: image, in: bounds))
            }
        }

        context.flush()
        return surface
    }

    private func image(named name: String, scale: CGFloat) -> CGImage? {
        let file = scale > 1 ? "\(name)@2x" : name
        if let cached = images[file] { return cached }
        guard
            let url = Bundle.main.url(forResource: file, withExtension: "png", subdirectory: "Textures"),
            let source = CGImageSourceCreateWithURL(url as CFURL, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { return nil }
        images[file] = image
        return image
    }

    private func coverRect(for image: CGImage, in bounds: CGRect) -> CGRect {
        let imageSize = CGSize(width: image.width, height: image.height)
        let factor = max(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let size = CGSize(width: imageSize.width * factor, height: imageSize.height * factor)
        return CGRect(
            x: bounds.midX - size.width / 2,
            y: bounds.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
    }
}
