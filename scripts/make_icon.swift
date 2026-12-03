// Makes the app icon (src/testudines/assets/icon.png, 1024 px) from the turtle photo in scripts/icon_photo.png:
// the turtle is cut out of its background, given an illustration look (flattened colors, ink outlines and a
// white sticker border) and placed on the night-sky rounded square. It swims in from the lower right, so the
// edges where the photo cuts it off run off the tile.
//
//     swift scripts/make_icon.swift
//
// Needs macOS 14 or later (Vision's subject cut-out). Uses only Apple's frameworks: nothing to install.
import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Vision

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let photoURL = root.appendingPathComponent("scripts/icon_photo.png")
let outURL = root.appendingPathComponent("src/testudines/assets/icon.png")

let N: CGFloat = 1024
let margin: CGFloat = 64          // the tile's inset from the canvas edge, as before
let corner: CGFloat = 200         // the tile's corner radius, as before
let scale: CGFloat = 1.65         // photo size on the icon
let borderWidth: CGFloat = 12     // the white sticker border

func fail(_ message: String) -> Never { FileHandle.standardError.write((message + "\n").data(using: .utf8)!); exit(1) }

guard let photo = CIImage(contentsOf: photoURL) else { fail("can't read \(photoURL.path)") }

// 1. the turtle's outline, from Vision's subject cut-out
let request = VNGenerateForegroundInstanceMaskRequest()
let handler = VNImageRequestHandler(ciImage: photo)
do { try handler.perform([request]) } catch { fail("Vision failed: \(error)") }
guard let result = request.results?.first else { fail("no subject found in the photo") }
let maskBuffer = try result.generateScaledMaskForImage(forInstances: result.allInstances, from: handler)
let mask = CIImage(cvPixelBuffer: maskBuffer)

// 2. scale up before filtering, so the outlines stay crisp at icon size
func scaled(_ image: CIImage) -> CIImage {
    let f = CIFilter.lanczosScaleTransform()
    f.inputImage = image
    f.scale = Float(scale)
    f.aspectRatio = 1
    return f.outputImage!
}
let big = scaled(photo)
let bigMask = scaled(mask).cropped(to: big.extent)

// 3. the illustration look: smoothed, flattened colors with fine ink lines on the strongest edges
var smooth = big.applyingFilter("CINoiseReduction", parameters: ["inputNoiseLevel": 0.04, "inputSharpness": 0.2])
for _ in 0..<4 { smooth = smooth.applyingFilter("CIMedianFilter") }
let lifted = smooth.applyingFilter("CIColorControls", parameters: [
    "inputBrightness": 0.04, "inputContrast": 1.05, "inputSaturation": 1.15,
])
let flat = lifted.applyingFilter("CIColorPosterize", parameters: ["inputLevels": 12])
let lines = big.applyingFilter("CILineOverlay", parameters: [
    "inputNRNoiseLevel": 0.09, "inputNRSharpness": 0.4, "inputEdgeIntensity": 0.7,
    "inputThreshold": 0.45, "inputContrast": 30,
])
let ink = lines.applyingFilter("CIColorMatrix", parameters: ["inputAVector": CIVector(x: 0, y: 0, z: 0, w: 0.55)])
let drawn = ink.composited(over: flat).cropped(to: big.extent)

// 4. the cut-out turtle on a white sticker border
let clear = CIImage(color: .clear).cropped(to: big.extent)
let turtle = drawn.applyingFilter("CIBlendWithMask", parameters: [kCIInputBackgroundImageKey: clear, kCIInputMaskImageKey: bigMask])
let grown = bigMask.applyingFilter("CIMorphologyMaximum", parameters: ["inputRadius": borderWidth]).cropped(to: big.extent)
let white = CIImage(color: .white).cropped(to: big.extent)
let border = white.applyingFilter("CIBlendWithMask", parameters: [kCIInputBackgroundImageKey: clear, kCIInputMaskImageKey: grown])
let sticker = turtle.composited(over: border)

// 5. the tile, then the sticker, aligned to the tile's lower right so the photo's cut edges run off it
let space = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(data: nil, width: Int(N), height: Int(N), bitsPerComponent: 8, bytesPerRow: 0, space: space,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("no drawing context") }
let tileRect = CGRect(x: margin, y: margin, width: N - 2 * margin, height: N - 2 * margin)
let tile = CGPath(roundedRect: tileRect, cornerWidth: corner, cornerHeight: corner, transform: nil)
ctx.addPath(tile)
ctx.clip()
let sky = CGGradient(colorsSpace: space, colors: [CGColor(srgbRed: 0x16 / 255, green: 0x23 / 255, blue: 0x3f / 255, alpha: 1),
                                                  CGColor(srgbRed: 0x1f / 255, green: 0x4f / 255, blue: 0x6b / 255, alpha: 1)] as CFArray,
                     locations: [0, 1])!
ctx.drawLinearGradient(sky, start: CGPoint(x: 0, y: N - margin), end: CGPoint(x: 0, y: margin), options: [])  // dark at the top
let ci = CIContext(options: [.workingColorSpace: space])
guard let cg = ci.createCGImage(sticker, from: sticker.extent) else { fail("couldn't render the turtle") }
// Core Graphics counts y from the bottom: the photo's bottom edge sits on the tile's bottom edge
ctx.draw(cg, in: CGRect(x: N - margin - sticker.extent.width, y: margin, width: sticker.extent.width,
                        height: sticker.extent.height))

guard let image = ctx.makeImage(), let dest = CGImageDestinationCreateWithURL(outURL as CFURL, "public.png" as CFString, 1, nil)
else { fail("can't write \(outURL.path)") }
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { fail("can't write \(outURL.path)") }
print("wrote \(outURL.path)")
