// Renders one app icon per theme from the shared ThemeIconArt view into the
// asset catalog, so the icon a user installs is exactly the one previewed in
// the theme picker. Run from the repository root:
//
//   swiftc -parse-as-library -module-cache-path /tmp/somnia-swift-cache \
//     ios/Shared/Models.swift ios/Shared/Theme.swift ios/Shared/ThemeArt.swift \
//     ios/scripts/render_icons.swift -o /tmp/somnia-render-icons
//   /tmp/somnia-render-icons ios/SomniaREST/Assets.xcassets
import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

@main struct RenderIcons {
    @MainActor static func main() throws {
        guard CommandLine.arguments.count == 2 else {
            print("usage: render-icons <path to Assets.xcassets>"); exit(64)
        }
        let catalog = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: catalog, withIntermediateDirectories: true)
        try json(["info": ["author": "xcode", "version": 1]], to: catalog.appendingPathComponent("Contents.json"))
        let size = 1024
        for theme in AppTheme.allCases {
            let set = catalog.appendingPathComponent((theme.iconName ?? "AppIcon") + ".appiconset")
            try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
            let renderer = ImageRenderer(content: ThemeIconArt(theme: theme).frame(width: CGFloat(size), height: CGFloat(size)))
            renderer.scale = 1
            guard let image = renderer.cgImage,
                  // App icons must be opaque; redraw without an alpha channel.
                  let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                                          space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            else { throw CocoaError(.fileWriteUnknown) }
            context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
            guard let opaque = context.makeImage(),
                  let destination = CGImageDestinationCreateWithURL(set.appendingPathComponent("Icon.png") as CFURL, UTType.png.identifier as CFString, 1, nil)
            else { throw CocoaError(.fileWriteUnknown) }
            CGImageDestinationAddImage(destination, opaque, nil)
            guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
            try json(["images": [["filename": "Icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"]],
                      "info": ["author": "xcode", "version": 1]], to: set.appendingPathComponent("Contents.json"))
            print("rendered", set.lastPathComponent)
        }
    }
    static func json(_ object: Any, to url: URL) throws {
        try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]).write(to: url)
    }
}
