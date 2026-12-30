import Cocoa
import SwiftUI

// Window Memory のアプリアイコンを描く。
// 図柄: 並んだウィンドウの中で、ずれた1枚（オレンジ）が元の場所（点線の枠）へ戻るところ。
// 使い方: swiftc make_icon.swift -o make_icon && ./make_icon AppIcon.iconset
//         iconutil -c icns AppIcon.iconset -o AppIcon.icns
//         cp AppIcon.iconset/icon_128x128@2x.png icon.png

func color(_ hex: Int, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func rounded(_ r: CGRect, _ radius: CGFloat) -> CGPath {
    RoundedRectangle(cornerRadius: radius, style: .continuous).path(in: r).cgPath
}

// 1024×1024・左上原点の座標で描き、指定サイズに縮める。
func renderIcon(size px: Int) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    let scale = CGFloat(px) / 1024
    ctx.translateBy(x: 0, y: CGFloat(px))
    ctx.scaleBy(x: scale, y: -scale)

    func fill(_ p: CGPath, _ c: CGColor, shadow: CGFloat = 0, blur: CGFloat = 0, dy: CGFloat = 0) {
        ctx.saveGState()
        if shadow > 0 {
            ctx.setShadow(offset: CGSize(width: 0, height: -dy * scale), blur: blur * scale, color: color(0, shadow))
        }
        ctx.addPath(p); ctx.setFillColor(c); ctx.fillPath()
        ctx.restoreGState()
    }
    func gradient(_ p: CGPath, _ top: CGColor, _ bottom: CGColor, _ y0: CGFloat, _ y1: CGFloat) {
        ctx.saveGState()
        ctx.addPath(p); ctx.clip()
        let g = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
                           colors: [top, bottom] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: y0), end: CGPoint(x: 0, y: y1),
                               options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        ctx.restoreGState()
    }

    // 地（macOS標準の余白と角丸）
    let base = rounded(CGRect(x: 100, y: 100, width: 824, height: 824), 186)
    fill(base, color(0x12151D), shadow: 0.3, blur: 24, dy: 12)
    gradient(base, color(0x2B3242), color(0x12151D), 100, 924)
    ctx.saveGState()
    ctx.addPath(base); ctx.clip()
    ctx.addPath(base); ctx.setStrokeColor(color(0xFFFFFF, 0.24)); ctx.setLineWidth(7); ctx.strokePath()
    ctx.restoreGState()

    // 元の場所にあるウィンドウ
    fill(rounded(CGRect(x: 222, y: 232, width: 322, height: 560), 52), color(0xF4F1EA))
    fill(rounded(CGRect(x: 574, y: 232, width: 228, height: 264), 52), color(0x8D97AB))

    // 戻る先の枠（小さいサイズでは点線がつぶれるため省く）
    let slot = CGRect(x: 574, y: 528, width: 228, height: 264)
    fill(rounded(slot, 52), color(0xFFFFFF, 0.07))
    if px > 32 {
        ctx.saveGState()
        ctx.addPath(rounded(slot.insetBy(dx: 6, dy: 6), 46))
        ctx.setStrokeColor(color(0xFFFFFF, 0.38)); ctx.setLineWidth(12)
        ctx.setLineCap(.round); ctx.setLineDash(phase: 0, lengths: [30, 26])
        ctx.strokePath()
        ctx.restoreGState()
    }

    // 戻ろうとしているウィンドウ
    ctx.saveGState()
    ctx.translateBy(x: 724, y: 688)
    ctx.rotate(by: 0.17)
    let moving = rounded(CGRect(x: -114, y: -132, width: 228, height: 264), 52)
    fill(moving, color(0xFF7A3D), shadow: 0.5, blur: 46, dy: 20)
    gradient(moving, color(0xFF9A52), color(0xFF6231), -132, 132)
    ctx.restoreGState()

    return rep
}

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

let specs: [(px: Int, name: String)] = [
    (16, "icon_16x16.png"), (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"), (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"), (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"), (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"), (1024, "icon_512x512@2x.png"),
]

for spec in specs {
    let data = renderIcon(size: spec.px).representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: "\(outDir)/\(spec.name)"))
}
print("wrote \(specs.count) images to \(outDir)")
