import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum PosterRenderer {
    private static let context = CIContext()

    static func render(
        snapshot: UIImage,
        config: PosterConfig,
        outputSize: CGSize = CGSize(width: 1500, height: 2000)
    ) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: outputSize)

        return renderer.image { ctx in
            let cgContext = ctx.cgContext

            // MARK: - Background
            UIColor(config.palette.background).setFill()
            cgContext.fill(CGRect(origin: .zero, size: outputSize))

            // MARK: - Map area
            let mapPadding = outputSize.width * 0.08
            let titleAreaHeight = outputSize.height * 0.15
            let mapRect = CGRect(
                x: mapPadding,
                y: mapPadding,
                width: outputSize.width - mapPadding * 2,
                height: outputSize.height - titleAreaHeight - mapPadding
            )

            let styledImage = applyStyle(
                to: snapshot,
                style: config.style,
                palette: config.palette
            )
            styledImage.draw(in: mapRect)

            // MARK: - Title
            let titleY = mapRect.maxY + outputSize.height * 0.03
            let textColor = UIColor(config.palette.text)

            let titleFont = UIFont.systemFont(ofSize: outputSize.width * 0.06, weight: .bold)
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: titleFont,
                .foregroundColor: textColor,
                .kern: outputSize.width * 0.015
            ]
            let titleString = NSAttributedString(
                string: config.title.uppercased(),
                attributes: titleAttributes
            )
            let titleSize = titleString.size()
            titleString.draw(at: CGPoint(
                x: (outputSize.width - titleSize.width) / 2,
                y: titleY
            ))

            // MARK: - Separator
            let separatorY = titleY + titleSize.height + outputSize.height * 0.01
            cgContext.setStrokeColor(textColor.cgColor)
            cgContext.setLineWidth(1.5)
            let lineWidth = outputSize.width * 0.15
            cgContext.move(to: CGPoint(x: (outputSize.width - lineWidth) / 2, y: separatorY))
            cgContext.addLine(to: CGPoint(x: (outputSize.width + lineWidth) / 2, y: separatorY))
            cgContext.strokePath()

            // MARK: - Subtitle
            let subtitleFont = UIFont.systemFont(ofSize: outputSize.width * 0.025, weight: .light)
            let subtitleAttributes: [NSAttributedString.Key: Any] = [
                .font: subtitleFont,
                .foregroundColor: textColor,
                .kern: outputSize.width * 0.01
            ]
            let subtitleString = NSAttributedString(
                string: config.subtitle.uppercased(),
                attributes: subtitleAttributes
            )
            let subtitleSize = subtitleString.size()
            subtitleString.draw(at: CGPoint(
                x: (outputSize.width - subtitleSize.width) / 2,
                y: separatorY + outputSize.height * 0.015
            ))
        }
    }

    // MARK: - Style Filters

    private static func applyStyle(
        to image: UIImage,
        style: MapStyle,
        palette: ColorPalette
    ) -> UIImage {
        guard let ciImage = CIImage(image: image) else { return image }

        let filtered: CIImage = switch style {
        case .monochrome: applyMonochrome(ciImage, palette: palette)
        case .contrast: applyContrast(ciImage, palette: palette)
        case .neon: applyNeon(ciImage, palette: palette)
        case .pastel: applyPastel(ciImage, palette: palette)
        }

        guard let cgImage = context.createCGImage(filtered, from: filtered.extent) else {
            return image
        }
        return UIImage(cgImage: cgImage)
    }

    private static func applyMonochrome(_ image: CIImage, palette: ColorPalette) -> CIImage {
        let filter = CIFilter.colorMonochrome()
        filter.inputImage = image
        filter.color = CIColor(color: UIColor(palette.roads))
        filter.intensity = 1.0
        return filter.outputImage ?? image
    }

    private static func applyContrast(_ image: CIImage, palette: ColorPalette) -> CIImage {
        let contrastFilter = CIFilter.colorControls()
        contrastFilter.inputImage = image
        contrastFilter.contrast = 2.5
        contrastFilter.saturation = 0
        contrastFilter.brightness = 0.1

        guard let contrasted = contrastFilter.outputImage else { return image }

        let falseColor = CIFilter.falseColor()
        falseColor.inputImage = contrasted
        falseColor.color0 = CIColor(color: UIColor(palette.roads))
        falseColor.color1 = CIColor(color: UIColor(palette.background))
        return falseColor.outputImage ?? contrasted
    }

    private static func applyNeon(_ image: CIImage, palette: ColorPalette) -> CIImage {
        let edgeFilter = CIFilter.edges()
        edgeFilter.inputImage = image
        edgeFilter.intensity = 5.0

        guard let edges = edgeFilter.outputImage else { return image }

        let monoFilter = CIFilter.colorMonochrome()
        monoFilter.inputImage = edges
        monoFilter.color = CIColor(color: UIColor(palette.roads))
        monoFilter.intensity = 1.0
        return monoFilter.outputImage ?? edges
    }

    private static func applyPastel(_ image: CIImage, palette: ColorPalette) -> CIImage {
        let colorFilter = CIFilter.colorControls()
        colorFilter.inputImage = image
        colorFilter.saturation = 0.3
        colorFilter.brightness = 0.15
        colorFilter.contrast = 0.8

        guard let softened = colorFilter.outputImage else { return image }

        let tintFilter = CIFilter.colorMonochrome()
        tintFilter.inputImage = softened
        tintFilter.color = CIColor(color: UIColor(palette.accent))
        tintFilter.intensity = 0.4
        return tintFilter.outputImage ?? softened
    }
}
