// Makes the app icon (src/testudines/assets/icon.png, 1024 px) from the turtle illustration in scripts/icon_art.jpg:
// a square crop with the turtle's head near the top-left corner, on the rounded tile every macOS icon uses.
//
//     swift scripts/make_icon.swift
//
// Uses only Apple's frameworks: nothing to install.
import AppKit
import CoreImage

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let artURL = root.appendingPathComponent("scripts/icon_art.jpg")
let outURL = root.appendingPathComponent("src/testudines/assets/icon.png")

let N: CGFloat = 1024
let margin: CGFloat = 64   // the tile's inset from the canvas edge, as before
let corner: CGFloat = 200  // the tile's corner radius, as before
// The square taken from the 2560 × 1440 illustration, measured from the turtle's outline (x 630–2109, y 256–1321):
// the full height, starting 30 px left of the head, so the head sits near the tile's top-left corner and the whole
// shell is kept. Only the tips of the back flippers fall outside.
let crop = CGRect(x: 600, y: 0, width: 1440, height: 1440)

func fail(_ message: String) -> Never { FileHandle.standardError.write((message + "\n").data(using: .utf8)!); exit(1) }

guard let source = NSImage(contentsOf: artURL)?.cgImage(forProposedRect: nil, context: nil, hints: nil)
else { fail("can't read \(artURL.path)") }
guard let square = source.cropping(to: crop) else { fail("crop is outside the image") }

let space = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(data: nil, width: Int(N), height: Int(N), bitsPerComponent: 8, bytesPerRow: 0, space: space,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("no drawing context") }
ctx.interpolationQuality = .high
let tileRect = CGRect(x: margin, y: margin, width: N - 2 * margin, height: N - 2 * margin)
ctx.addPath(CGPath(roundedRect: tileRect, cornerWidth: corner, cornerHeight: corner, transform: nil))
ctx.clip()
ctx.draw(square, in: tileRect)

guard let image = ctx.makeImage(), let dest = CGImageDestinationCreateWithURL(outURL as CFURL, "public.png" as CFString, 1, nil)
else { fail("can't write \(outURL.path)") }
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { fail("can't write \(outURL.path)") }
print("wrote \(outURL.path)")
