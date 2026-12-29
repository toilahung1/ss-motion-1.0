import Foundation
import AVFoundation
import CoreGraphics
import CoreText
import ImageIO
import Darwin

// MARK: - Scene JSON Schema
struct Project: Decodable {
    let width: Int
    let height: Int
    let fps: Int
    let background: String?
    let scenes: [Scene]
}

struct Scene: Decodable {
    let duration: Double
    let background: String?
    let transition: String?
    let elements: [Element]
}

struct Element: Decodable {
    let type: String // text, pill, card, counter, image, progress_bar, rect
    let text: String?
    let src: String?
    let x: Double?
    let y: Double?
    let w: Double?
    let h: Double?
    let size: Double?
    let weight: String?
    let color: String?
    let bg: String?
    let border: String?
    let fill: String?
    let radius: Double?
    let anim: String? // fade, slide_up, spring_up, scale_in, ken_burns, none
    let delay: Double?
    let duration: Double?
    let from: Double?
    let to: Double?
    let suffix: String?
    let prefix: String?
    let align: String?
}

// MARK: - Utilities
func parseHex(_ hex: String?, fallback: (CGFloat, CGFloat, CGFloat, CGFloat) = (0.98, 0.976, 0.961, 1.0)) -> CGColor {
    guard var s = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty else {
        return CGColor(srgbRed: fallback.0, green: fallback.1, blue: fallback.2, alpha: fallback.3)
    }
    if s.hasPrefix("#") { s.removeFirst() }
    var val: UInt64 = 0
    guard Scanner(string: s).scanHexInt64(&val) else {
        return CGColor(srgbRed: fallback.0, green: fallback.1, blue: fallback.2, alpha: fallback.3)
    }
    if s.count == 6 {
        let r = CGFloat((val >> 16) & 0xFF) / 255.0
        let g = CGFloat((val >> 8) & 0xFF) / 255.0
        let b = CGFloat(val & 0xFF) / 255.0
        return CGColor(srgbRed: r, green: g, blue: b, alpha: 1.0)
    }
    return CGColor(srgbRed: fallback.0, green: fallback.1, blue: fallback.2, alpha: fallback.3)
}

func clamp01(_ t: Double) -> Double { max(0.0, min(1.0, t)) }

func easeOutCubic(_ t: Double) -> Double {
    let u = 1.0 - clamp01(t)
    return 1.0 - u * u * u
}

func springOut(_ t: Double) -> Double {
    let x = clamp01(t)
    if x == 0 || x == 1 { return x }
    return 1.0 - exp(-7.5 * x) * cos(11.0 * x)
}

func peakMemoryMB() -> Double {
    var ru = rusage()
    getrusage(RUSAGE_SELF, &ru)
    // On macOS ru_maxrss is in bytes
    return Double(ru.ru_maxrss) / (1024.0 * 1024.0)
}

// MARK: - Image Cache
var imageCache: [String: CGImage] = [:]
func loadCGImage(_ path: String, baseDir: URL) -> CGImage? {
    if let cached = imageCache[path] { return cached }
    let url = path.hasPrefix("/") ? URL(fileURLWithPath: path) : baseDir.appendingPathComponent(path)
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else { return nil }
    imageCache[path] = img
    return img
}

// MARK: - Drawing Primitives (Top-left coordinate system via CTM flip)
func addRoundedRect(_ ctx: CGContext, rect: CGRect, radius: CGFloat) {
    let r = min(radius, min(rect.width, rect.height) * 0.5)
    let path = CGPath(roundedRect: rect, cornerWidth: r, cornerHeight: r, transform: nil)
    ctx.addPath(path)
}

func drawMultilineText(
    _ ctx: CGContext,
    text: String,
    centerX: CGFloat,
    centerY: CGFloat,
    fontSize: CGFloat,
    bold: Bool,
    color: CGColor,
    maxWidth: CGFloat
) {
    let fontName = (bold ? "HelveticaNeue-Bold" : "HelveticaNeue") as CFString
    let ctFont = CTFontCreateWithName(fontName, fontSize, nil)
    let lines = text.components(separatedBy: "\n")
    let lineHeight = fontSize * 1.28
    let totalH = CGFloat(lines.count) * lineHeight
    let startY = centerY - totalH * 0.5 + fontSize * 0.85

    ctx.saveGState()
    // CoreText expects bottom-up text matrix inside flipped context
    ctx.textMatrix = CGAffineTransform(scaleX: 1.0, y: -1.0)
    for (idx, lineStr) in lines.enumerated() {
        let attrs: [CFString: Any] = [
            kCTFontAttributeName: ctFont,
            kCTForegroundColorAttributeName: color
        ]
        let attrStr = CFAttributedStringCreate(nil, lineStr as CFString, attrs as CFDictionary)!
        let ctLine = CTLineCreateWithAttributedString(attrStr)
        let bounds = CTLineGetBoundsWithOptions(ctLine, .useOpticalBounds)
        let drawX = centerX - bounds.width * 0.5
        let drawY = startY + CGFloat(idx) * lineHeight
        ctx.textPosition = CGPoint(x: drawX, y: drawY)
        CTLineDraw(ctLine, ctx)
    }
    ctx.restoreGState()
}

func renderScene(
    _ ctx: CGContext,
    scene: Scene,
    localTime: Double,
    W: CGFloat,
    H: CGFloat,
    defaultBg: String?,
    baseDir: URL,
    sceneAlpha: CGFloat
) {
    ctx.saveGState()
    ctx.setAlpha(sceneAlpha)

    // Scene background
    ctx.setFillColor(parseHex(scene.background ?? defaultBg))
    ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    for el in scene.elements {
        let delay = el.delay ?? 0.0
        let dur = max(0.05, el.duration ?? 0.55)
        let rawT = (localTime - delay) / dur
        if rawT < 0.0 { continue }
        let anim = el.anim ?? "fade"

        var alpha: CGFloat = 1.0
        var dy: CGFloat = 0.0
        var scale: CGFloat = 1.0

        switch anim {
        case "fade":
            alpha = CGFloat(easeOutCubic(rawT))
        case "slide_up":
            let e = easeOutCubic(rawT)
            alpha = CGFloat(e)
            dy = CGFloat((1.0 - e) * 42.0)
        case "spring_up":
            let s = springOut(rawT)
            alpha = CGFloat(min(1.0, rawT * 3.0))
            dy = CGFloat((1.0 - s) * 56.0)
        case "scale_in":
            let s = springOut(rawT)
            alpha = CGFloat(min(1.0, rawT * 3.0))
            scale = CGFloat(0.86 + 0.14 * s)
        case "ken_burns":
            let p = clamp01((localTime - delay) / max(0.1, scene.duration - delay))
            alpha = CGFloat(easeOutCubic(min(1.0, rawT * 1.8)))
            scale = CGFloat(1.0 + 0.07 * p)
        default:
            alpha = 1.0
        }

        let cx = CGFloat(el.x ?? 0.5) * W
        let cy = CGFloat(el.y ?? 0.5) * H + dy

        ctx.saveGState()
        ctx.setAlpha(alpha * sceneAlpha)
        if scale != 1.0 {
            ctx.translateBy(x: cx, y: cy)
            ctx.scaleBy(x: scale, y: scale)
            ctx.translateBy(x: -cx, y: -cy)
        }

        switch el.type {
        case "card", "rect":
            let rw = CGFloat(el.w ?? 0.84) * W
            let rh = CGFloat(el.h ?? 0.22) * H
            let rect = CGRect(x: cx - rw * 0.5, y: cy - rh * 0.5, width: rw, height: rh)
            let rad = CGFloat(el.radius ?? 24.0)
            // Soft warm shadow
            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 24, color: CGColor(srgbRed: 0.12, green: 0.11, blue: 0.10, alpha: 0.08))
            addRoundedRect(ctx, rect: rect, radius: rad)
            ctx.setFillColor(parseHex(el.bg, fallback: (1, 1, 1, 1)))
            ctx.fillPath()
            ctx.restoreGState()
            if let bHex = el.border {
                addRoundedRect(ctx, rect: rect, radius: rad)
                ctx.setStrokeColor(parseHex(bHex))
                ctx.setLineWidth(2.5)
                ctx.strokePath()
            }

        case "pill":
            let txt = el.text ?? ""
            let fsz = CGFloat(el.size ?? 28.0)
            let pw = max(CGFloat(txt.count) * fsz * 0.56 + 64.0, CGFloat(el.w ?? 0.0) * W)
            let ph = fsz * 2.1
            let rect = CGRect(x: cx - pw * 0.5, y: cy - ph * 0.5, width: pw, height: ph)
            addRoundedRect(ctx, rect: rect, radius: ph * 0.5)
            ctx.setFillColor(parseHex(el.bg, fallback: (0.99, 0.95, 0.93, 1)))
            ctx.fillPath()
            if let bHex = el.border {
                addRoundedRect(ctx, rect: rect, radius: ph * 0.5)
                ctx.setStrokeColor(parseHex(bHex))
                ctx.setLineWidth(2.0)
                ctx.strokePath()
            }
            drawMultilineText(ctx, text: txt, centerX: cx, centerY: cy, fontSize: fsz, bold: true, color: parseHex(el.color, fallback: (0.71, 0.33, 0.20, 1)), maxWidth: pw)

        case "text":
            let txt = el.text ?? ""
            let fsz = CGFloat(el.size ?? 54.0)
            let isBold = (el.weight ?? "bold").lowercased() == "bold"
            drawMultilineText(ctx, text: txt, centerX: cx, centerY: cy, fontSize: fsz, bold: isBold, color: parseHex(el.color, fallback: (0.12, 0.118, 0.106, 1)), maxWidth: W * 0.88)

        case "counter":
            let fromV = el.from ?? 0.0
            let toV = el.to ?? 100.0
            let p = easeOutCubic(rawT)
            let curV = fromV + (toV - fromV) * p
            let formatted = abs(toV - round(toV)) < 0.01 ? "\(Int(round(curV)))" : String(format: "%.1f", curV)
            let txt = "\(el.prefix ?? "")\(formatted)\(el.suffix ?? "")"
            let fsz = CGFloat(el.size ?? 92.0)
            drawMultilineText(ctx, text: txt, centerX: cx, centerY: cy, fontSize: fsz, bold: true, color: parseHex(el.color, fallback: (0.79, 0.39, 0.26, 1)), maxWidth: W * 0.85)

        case "progress_bar":
            let bw = CGFloat(el.w ?? 0.72) * W
            let bh = CGFloat(el.h ?? 16.0)
            let track = CGRect(x: cx - bw * 0.5, y: cy - bh * 0.5, width: bw, height: bh)
            addRoundedRect(ctx, rect: track, radius: bh * 0.5)
            ctx.setFillColor(parseHex(el.bg, fallback: (0.90, 0.88, 0.84, 1)))
            ctx.fillPath()
            let prog = CGFloat(easeOutCubic((localTime - delay) / max(0.1, scene.duration - delay - 0.15)))
            let fw = max(bh, bw * prog)
            let fillR = CGRect(x: track.minX, y: track.minY, width: fw, height: bh)
            addRoundedRect(ctx, rect: fillR, radius: bh * 0.5)
            ctx.setFillColor(parseHex(el.fill, fallback: (0.79, 0.39, 0.26, 1)))
            ctx.fillPath()

        case "image":
            if let src = el.src, let cgImg = loadCGImage(src, baseDir: baseDir) {
                let rw = CGFloat(el.w ?? 0.84) * W
                let rh = CGFloat(el.h ?? 0.42) * H
                let rect = CGRect(x: cx - rw * 0.5, y: cy - rh * 0.5, width: rw, height: rh)
                let rad = CGFloat(el.radius ?? 20.0)
                ctx.saveGState()
                addRoundedRect(ctx, rect: rect, radius: rad)
                ctx.clip()
                // Aspect-fill inside rect, flipping vertically for upright CGImage
                let iw = CGFloat(cgImg.width), ih = CGFloat(cgImg.height)
                let sc = max(rw / iw, rh / ih)
                let dw = iw * sc, dh = ih * sc
                let drawRect = CGRect(x: rect.midX - dw * 0.5, y: rect.midY - dh * 0.5, width: dw, height: dh)
                ctx.translateBy(x: 0, y: drawRect.minY + drawRect.maxY)
                ctx.scaleBy(x: 1.0, y: -1.0)
                ctx.draw(cgImg, in: drawRect)
                ctx.restoreGState()
                if let bHex = el.border {
                    addRoundedRect(ctx, rect: rect, radius: rad)
                    ctx.setStrokeColor(parseHex(bHex))
                    ctx.setLineWidth(2.0)
                    ctx.strokePath()
                }
            }
        default:
            break
        }
        ctx.restoreGState()
    }
    ctx.restoreGState()
}

// MARK: - Main Entrypoint
func main() throws {
    let args = CommandLine.arguments
    guard args.count >= 3 else {
        print("Usage: ss-motion <scene.json> <output.mp4>")
        exit(1)
    }
    let scenePath = args[1]
    let outPath = args[2]
    let sceneURL = URL(fileURLWithPath: scenePath)
    let baseDir = sceneURL.deletingLastPathComponent()

    let data = try Data(contentsOf: sceneURL)
    let project = try JSONDecoder().decode(Project.self, from: data)
    let W = project.width
    let H = project.height
    let fps = max(1, project.fps)
    let totalDuration = project.scenes.reduce(0.0) { $0 + $1.duration }
    let totalFrames = max(1, Int(round(totalDuration * Double(fps))))

    let outURL = URL(fileURLWithPath: outPath)
    try? FileManager.default.removeItem(at: outURL)
    try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

    let writer = try AVAssetWriter(outputURL: outURL, fileType: .mp4)
    let videoSettings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: W,
        AVVideoHeightKey: H,
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: W * H * 6,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
        ]
    ]
    let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
    input.expectsMediaDataInRealTime = false

    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
        assetWriterInput: input,
        sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: W,
            kCVPixelBufferHeightKey as String: H
        ]
    )

    writer.add(input)
    writer.startWriting()
    writer.startSession(atSourceTime: .zero)

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
    let tStart = CFAbsoluteTimeGetCurrent()
    var firstFrameMs: Double = 0.0

    for frameIdx in 0..<totalFrames {
        while !input.isReadyForMoreMediaData {
            usleep(1000)
        }
        var pbOpt: CVPixelBuffer?
        let poolStatus = CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pbOpt)
        guard poolStatus == kCVReturnSuccess, let pb = pbOpt else {
            throw NSError(domain: "SSMotion", code: 2, userInfo: [NSLocalizedDescriptionKey: "PixelBuffer alloc failed"])
        }

        CVPixelBufferLockBaseAddress(pb, [])
        if let ctx = CGContext(
            data: CVPixelBufferGetBaseAddress(pb),
            width: W,
            height: H,
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(pb),
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) {
            // Flip to top-left origin for intuitive layout
            ctx.translateBy(x: 0, y: CGFloat(H))
            ctx.scaleBy(x: 1.0, y: -1.0)

            let globalT = Double(frameIdx) / Double(fps)
            var acc = 0.0
            for (sIdx, sc) in project.scenes.enumerated() {
                if globalT >= acc && (globalT < acc + sc.duration || sIdx == project.scenes.count - 1) {
                    let localT = globalT - acc
                    let fadeDur = 0.25
                    var sAlpha: CGFloat = 1.0
                    if sc.transition == "fade" && sIdx > 0 && localT < fadeDur {
                        // Crossfade from previous scene
                        let prev = project.scenes[sIdx - 1]
                        renderScene(ctx, scene: prev, localTime: prev.duration, W: CGFloat(W), H: CGFloat(H), defaultBg: project.background, baseDir: baseDir, sceneAlpha: 1.0)
                        sAlpha = CGFloat(easeOutCubic(localT / fadeDur))
                    }
                    renderScene(ctx, scene: sc, localTime: localT, W: CGFloat(W), H: CGFloat(H), defaultBg: project.background, baseDir: baseDir, sceneAlpha: sAlpha)
                    break
                }
                acc += sc.duration
            }
        }
        CVPixelBufferUnlockBaseAddress(pb, [])

        if frameIdx == 0 {
            firstFrameMs = (CFAbsoluteTimeGetCurrent() - tStart) * 1000.0
        }

        let pts = CMTime(value: CMTimeValue(frameIdx), timescale: CMTimeScale(fps))
        adaptor.append(pb, withPresentationTime: pts)
    }

    input.markAsFinished()
    let sem = DispatchSemaphore(value: 0)
    writer.finishWriting { sem.signal() }
    sem.wait()

    let elapsed = CFAbsoluteTimeGetCurrent() - tStart
    let fpsSpeed = Double(totalFrames) / max(0.001, elapsed)
    let outSizeKB = ((try? FileManager.default.attributesOfItem(atPath: outPath)[.size] as? Int) ?? 0) / 1024
    let binSizeKB = ((try? FileManager.default.attributesOfItem(atPath: CommandLine.arguments[0])[.size] as? Int) ?? 0) / 1024

    let report = """
    {"ok":true,"engine":"SS-Motion 1.0 (Native Swift/CoreGraphics/VideoToolbox)","binary_kb":\(binSizeKB),"resolution":"\(W)x\(H)","fps":\(fps),"frames":\(totalFrames),"render_sec":\(String(format: "%.2f", elapsed)),"effective_fps":\(String(format: "%.1f", fpsSpeed)),"first_frame_ms":\(String(format: "%.1f", firstFrameMs)),"peak_ram_mb":\(String(format: "%.1f", peakMemoryMB())),"output_kb":\(outSizeKB),"output":"\(outPath)"}
    """
    print(report)
}

do {
    try main()
} catch {
    fputs("Error: \(error)\n", stderr)
    exit(1)
}
