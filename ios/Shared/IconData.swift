import CoreGraphics
import Foundation

// The line icons of the design prototype: the <symbol id="i-…"> elements of
// prototype/index.html, copied verbatim (24-unit grid, drawn with 1.5-unit
// round strokes). Only `sliders`, `palette` and `globe` are new, drawn the same way for
// Settings rows the prototype does not show. Keeping the SVG source means an
// icon changed in the design can be pasted over unchanged.
enum IconName: String, CaseIterable {
    case moon, clock, calendar, check, chev, chevDown, back, close, shield, lock, bell, phone, alarm, msg, map, transit, id, camera, music, play, forum, game, cart, bed, sunrise, leave, flag, chart, gear, info, sparkle, wave, plus, minus, pen, timer, sliders, palette, globe
    var svg: String {
        switch self {
        case .moon: #"<path d="M20.5 13.2A8.5 8.5 0 1 1 10.8 3.5a6.8 6.8 0 0 0 9.7 9.7Z"/>"#
        case .clock: #"<circle cx="12" cy="12" r="8.5"/><path d="M12 7.4V12l3.1 1.9"/>"#
        case .calendar: #"<rect x="3.5" y="5" width="17" height="15.5" rx="3.5"/><path d="M8 3v4M16 3v4M3.5 10h17"/>"#
        case .check: #"<path d="M5 12.6 9.8 17.4 19 6.9"/>"#
        case .chev: #"<path d="M9.5 5.5 16 12l-6.5 6.5"/>"#
        case .chevDown: #"<path d="M5.5 9.5 12 16l6.5-6.5"/>"#
        case .back: #"<path d="M19.5 12H4.8M10.8 6 4.8 12l6 6"/>"#
        case .close: #"<path d="M6.4 6.4 17.6 17.6M17.6 6.4 6.4 17.6"/>"#
        case .shield: #"<path d="M12 3.2 19 6v6.1c0 4.3-2.9 7.4-7 8.7-4.1-1.3-7-4.4-7-8.7V6Z"/><path d="M9.3 12.1l1.9 1.9 3.5-3.9"/>"#
        case .lock: #"<rect x="4.5" y="10.4" width="15" height="10.1" rx="3.2"/><path d="M8.4 10.4V7.8a3.6 3.6 0 0 1 7.2 0v2.6"/>"#
        case .bell: #"<path d="M18 9.4a6 6 0 1 0-12 0c0 4.9-2 6.4-2 6.4h16s-2-1.5-2-6.4Z"/><path d="M13.7 19.1a2 2 0 0 1-3.4 0"/>"#
        case .phone: #"<path d="M7.1 3.6h2.8l1.5 3.9-2 1.5a12.3 12.3 0 0 0 5.6 5.6l1.5-2 3.9 1.5v2.8a2 2 0 0 1-2.2 2C10.6 18.4 5.6 13.4 4.9 5.8a2 2 0 0 1 2.2-2.2Z"/>"#
        case .alarm: #"<circle cx="12" cy="13.6" r="7"/><path d="M12 10.2v3.4l2.2 1.4M5.2 4.6 3 6.7M18.8 4.6 21 6.7"/>"#
        case .msg: #"<path d="M20.4 12.1c0 4.1-3.7 7.5-8.4 7.5a10 10 0 0 1-2.6-.34L4.6 20.8l1.2-3.4a7.1 7.1 0 0 1-2.2-5.3c0-4.1 3.8-7.5 8.4-7.5s8.4 3.4 8.4 7.5Z"/>"#
        case .map: #"<path d="M9 3.8 3.6 6v13.6L9 17.4l6 2.2 5.4-2.2V3.8L15 6Z"/><path d="M9 3.8v13.6M15 6v13.6"/>"#
        case .transit: #"<rect x="5" y="3.4" width="14" height="13" rx="3.4"/><path d="M5 11h14M8.2 20.6l1.6-4.2M15.8 20.6l-1.6-4.2"/><circle cx="8.8" cy="13.7" r=".95" fill="currentColor" stroke="none"/><circle cx="15.2" cy="13.7" r=".95" fill="currentColor" stroke="none"/>"#
        case .id: #"<rect x="3" y="5.2" width="18" height="13.6" rx="3.4"/><circle cx="9" cy="11" r="2.1"/><path d="M5.9 16.3a3.6 3.6 0 0 1 6.2 0M14.6 10.2h4.1M14.6 13.6h4.1"/>"#
        case .camera: #"<rect x="3.4" y="6.4" width="17.2" height="13.2" rx="4"/><circle cx="12" cy="13" r="3.6"/><circle cx="17.3" cy="9.9" r=".95" fill="currentColor" stroke="none"/>"#
        case .music: #"<path d="M9.2 17.4V5.4l9.6-2v12"/><ellipse cx="6.7" cy="17.6" rx="2.5" ry="2.2"/><ellipse cx="16.3" cy="15.4" rx="2.5" ry="2.2"/>"#
        case .play: #"<rect x="2.6" y="5.2" width="18.8" height="13.6" rx="4.4"/><path d="m10.3 9.2 4.9 2.8-4.9 2.8Z"/>"#
        case .forum: #"<path d="M15.4 11.9c0 2.6-2.5 4.8-5.6 4.8a7.2 7.2 0 0 1-1.8-.22L4.7 17.7l.8-2.3a4.6 4.6 0 0 1-1.7-3.5c0-2.6 2.5-4.8 5.6-4.8s6 2.2 6 4.8Z"/><path d="M17.6 8.9c1.4.9 2.3 2.3 2.3 3.9 0 1.1-.4 2.1-1.2 3l.8 2.2-2.7-1"/>"#
        case .game: #"<path d="M8.4 8.4h7.2a5.5 5.5 0 0 1 5.4 6.5l-.4 2.2a2.4 2.4 0 0 1-4.3 1l-1.3-1.7H9l-1.3 1.7a2.4 2.4 0 0 1-4.3-1l-.4-2.2A5.5 5.5 0 0 1 8.4 8.4Z"/><path d="M7 11.4v3M5.5 12.9h3M15.6 12h.01M17.6 14h.01"/>"#
        case .cart: #"<path d="M2.8 4.4h2.3l2.3 10.3h9.4l2.2-7.3H6.5"/><circle cx="9.6" cy="19" r="1.6"/><circle cx="16.4" cy="19" r="1.6"/>"#
        case .bed: #"<path d="M3.5 18.8V9.2M3.5 13.6h17M20.5 18.8v-5.2a4 4 0 0 0-4-4H9.9v4"/><circle cx="7.1" cy="11.3" r="1.9"/>"#
        case .sunrise: #"<path d="M12 3.4v3.9M5.4 10 4 8.6M18.6 10 20 8.6M2.8 17h18.4M6.4 17a5.6 5.6 0 0 1 11.2 0"/><path d="M9.4 20.6h5.2"/>"#
        case .leave: #"<path d="M14 3.6H6.6a2 2 0 0 0-2 2v12.8a2 2 0 0 0 2 2H14"/><path d="M11 12h9.4M16.9 8.5 20.4 12l-3.5 3.5"/>"#
        case .flag: #"<path d="M6 21V4M6 4.6h11.4l-2.1 3.7 2.1 3.7H6"/>"#
        case .chart: #"<path d="M4 20h16M7.6 20v-5.6M12 20V8.2M16.4 20v-8.6"/>"#
        case .gear: #"<circle cx="12" cy="12" r="3.3"/><path d="M12 2.6v2.3M12 19.1v2.3M21.4 12h-2.3M4.9 12H2.6M18.6 5.4l-1.6 1.6M7 17l-1.6 1.6M18.6 18.6 17 17M7 7 5.4 5.4"/>"#
        case .info: #"<circle cx="12" cy="12" r="8.6"/><path d="M12 11.2v5.2M12 7.9h.01"/>"#
        case .sparkle: #"<path d="M12 3.4 13.7 9 19.2 10.7 13.7 12.4 12 18 10.3 12.4 4.8 10.7 10.3 9Z"/><path d="M18.6 3.4v3M17.1 4.9h3"/>"#
        case .wave: #"<path d="M2.5 12c1.6-3.2 3.2-3.2 4.8 0s3.2 3.2 4.8 0 3.2-3.2 4.8 0 3.2 3.2 4.6 0"/>"#
        case .plus: #"<path d="M12 5.5v13M5.5 12h13"/>"#
        case .minus: #"<path d="M5.5 12h13"/>"#
        case .pen: #"<path d="M4 20h4.3L19.4 8.9a2.1 2.1 0 0 0 0-3l-1.3-1.3a2.1 2.1 0 0 0-3 0L4 15.7Z"/>"#
        case .timer: #"<circle cx="12" cy="13.4" r="7.4"/><path d="M12 9.6v3.8h3.2M9.6 2.8h4.8"/>"#
        case .sliders: #"<path d="M4 7.5h8.2M16.6 7.5H20M4 12h2.4M10.8 12H20M4 16.5h10.2M18.6 16.5H20"/><circle cx="14.4" cy="7.5" r="2.2"/><circle cx="8.6" cy="12" r="2.2"/><circle cx="16.4" cy="16.5" r="2.2"/>"#
        case .palette: #"<path d="M12 3.5a8.5 8.5 0 1 0 0 17c1.3 0 2-.8 2-1.8 0-1.3-1.1-1.6-1.1-2.8 0-1 .8-1.6 1.9-1.6h1.9a3.8 3.8 0 0 0 3.8-3.8C20.5 6.9 16.7 3.5 12 3.5Z"/><circle cx="7.7" cy="11.4" r=".95" fill="currentColor" stroke="none"/><circle cx="9.5" cy="7.6" r=".95" fill="currentColor" stroke="none"/><circle cx="13.9" cy="6.9" r=".95" fill="currentColor" stroke="none"/><circle cx="17.1" cy="9.6" r=".95" fill="currentColor" stroke="none"/>"#
        case .globe: #"<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.4 2.4 3.6 5.2 3.6 8.5s-1.2 6.1-3.6 8.5c-2.4-2.4-3.6-5.2-3.6-8.5s1.2-6.1 3.6-8.5Z"/>"#
        }
    }
    var drawing: IconDrawing { IconDrawing.cache[self] ?? IconDrawing(svg: svg) }
}

// An icon reduced to absolute moves, lines and cubic curves in its 24-unit box:
// arcs, circles, ellipses and rounded rectangles are converted when parsed, so
// drawing needs nothing but a path. Elements with fill="currentColor" and
// stroke="none" (the small dots of camera, transit, palette) are filled.
struct IconDrawing: Equatable {
    enum Command: Equatable { case move(CGPoint), line(CGPoint), curve(CGPoint, CGPoint, CGPoint), close }
    var stroked: [Command] = []
    var filled: [Command] = []

    static let cache: [IconName: IconDrawing] = Dictionary(uniqueKeysWithValues: IconName.allCases.map { ($0, IconDrawing(svg: $0.svg)) })

    init(svg: String) {
        let element = try! NSRegularExpression(pattern: #"<(path|circle|ellipse|rect)\s([^>]*?)/?>"#)
        let attribute = try! NSRegularExpression(pattern: #"([\w-]+)="([^"]*)""#)
        let text = svg as NSString
        for match in element.matches(in: svg, range: NSRange(location: 0, length: text.length)) {
            let tag = text.substring(with: match.range(at: 1))
            let body = text.substring(with: match.range(at: 2)) as NSString
            var attrs: [String: String] = [:]
            for a in attribute.matches(in: body as String, range: NSRange(location: 0, length: body.length)) {
                attrs[body.substring(with: a.range(at: 1))] = body.substring(with: a.range(at: 2))
            }
            let number = { (key: String) -> CGFloat in CGFloat(Double(attrs[key] ?? "") ?? 0) }
            var commands: [Command]
            switch tag {
            case "circle": commands = Self.ellipse(cx: number("cx"), cy: number("cy"), rx: number("r"), ry: number("r"))
            case "ellipse": commands = Self.ellipse(cx: number("cx"), cy: number("cy"), rx: number("rx"), ry: number("ry"))
            case "rect":
                let rx = attrs["rx"] != nil ? number("rx") : number("ry"), ry = attrs["ry"] != nil ? number("ry") : rx
                commands = Self.rect(x: number("x"), y: number("y"), width: number("width"), height: number("height"), rx: rx, ry: ry)
            default: commands = Self.path(attrs["d"] ?? "")
            }
            if attrs["fill"] == "currentColor" && attrs["stroke"] == "none" { filled += commands } else { stroked += commands }
        }
    }

    // MARK: Shapes
    private static let kappa: CGFloat = 0.5522847498
    static func ellipse(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) -> [Command] {
        let kx = rx * kappa, ky = ry * kappa
        return [.move(CGPoint(x: cx + rx, y: cy)),
                .curve(CGPoint(x: cx + rx, y: cy + ky), CGPoint(x: cx + kx, y: cy + ry), CGPoint(x: cx, y: cy + ry)),
                .curve(CGPoint(x: cx - kx, y: cy + ry), CGPoint(x: cx - rx, y: cy + ky), CGPoint(x: cx - rx, y: cy)),
                .curve(CGPoint(x: cx - rx, y: cy - ky), CGPoint(x: cx - kx, y: cy - ry), CGPoint(x: cx, y: cy - ry)),
                .curve(CGPoint(x: cx + kx, y: cy - ry), CGPoint(x: cx + rx, y: cy - ky), CGPoint(x: cx + rx, y: cy)),
                .close]
    }
    static func rect(x: CGFloat, y: CGFloat, width w: CGFloat, height h: CGFloat, rx: CGFloat, ry: CGFloat) -> [Command] {
        let rx = min(max(rx, 0), w / 2), ry = min(max(ry, 0), h / 2)
        guard rx > 0, ry > 0 else {
            return [.move(CGPoint(x: x, y: y)), .line(CGPoint(x: x + w, y: y)), .line(CGPoint(x: x + w, y: y + h)), .line(CGPoint(x: x, y: y + h)), .close]
        }
        let kx = rx * kappa, ky = ry * kappa
        return [.move(CGPoint(x: x + rx, y: y)),
                .line(CGPoint(x: x + w - rx, y: y)),
                .curve(CGPoint(x: x + w - rx + kx, y: y), CGPoint(x: x + w, y: y + ry - ky), CGPoint(x: x + w, y: y + ry)),
                .line(CGPoint(x: x + w, y: y + h - ry)),
                .curve(CGPoint(x: x + w, y: y + h - ry + ky), CGPoint(x: x + w - rx + kx, y: y + h), CGPoint(x: x + w - rx, y: y + h)),
                .line(CGPoint(x: x + rx, y: y + h)),
                .curve(CGPoint(x: x + rx - kx, y: y + h), CGPoint(x: x, y: y + h - ry + ky), CGPoint(x: x, y: y + h - ry)),
                .line(CGPoint(x: x, y: y + ry)),
                .curve(CGPoint(x: x, y: y + ry - ky), CGPoint(x: x + rx - kx, y: y), CGPoint(x: x + rx, y: y)),
                .close]
    }

    // MARK: Path data
    // The subset of SVG path syntax the prototype uses (M L H V C S A Z, absolute
    // and relative), plus Q/T for safety; every command is made absolute.
    static func path(_ d: String) -> [Command] {
        var scanner = PathScanner(Array(d.utf8))
        var commands: [Command] = []
        var current = CGPoint.zero, start = CGPoint.zero
        var lastControl: CGPoint?   // second control point of the previous cubic, for S/s
        var lastQuad: CGPoint?      // control point of the previous quadratic, for T/t
        var command: UInt8 = 0
        while let next = scanner.command(continuing: command) {
            command = next
            let relative = command >= 97
            let base = relative ? current : .zero
            func point() -> CGPoint? {
                guard let x = scanner.number(), let y = scanner.number() else { return nil }
                return CGPoint(x: base.x + x, y: base.y + y)
            }
            var cubicControl: CGPoint?, quadControl: CGPoint?
            switch command | 0x20 {   // lower-cased
            case UInt8(ascii: "m"):
                guard let p = point() else { return commands }
                commands.append(.move(p)); current = p; start = p
                command = relative ? UInt8(ascii: "l") : UInt8(ascii: "L")   // further pairs are line-tos
            case UInt8(ascii: "l"):
                guard let p = point() else { return commands }
                commands.append(.line(p)); current = p
            case UInt8(ascii: "h"):
                guard let x = scanner.number() else { return commands }
                current = CGPoint(x: (relative ? current.x : 0) + x, y: current.y); commands.append(.line(current))
            case UInt8(ascii: "v"):
                guard let y = scanner.number() else { return commands }
                current = CGPoint(x: current.x, y: (relative ? current.y : 0) + y); commands.append(.line(current))
            case UInt8(ascii: "c"):
                guard let c1 = point(), let c2 = point(), let p = point() else { return commands }
                commands.append(.curve(c1, c2, p)); current = p; cubicControl = c2
            case UInt8(ascii: "s"):
                let c1 = lastControl.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                guard let c2 = point(), let p = point() else { return commands }
                commands.append(.curve(c1, c2, p)); current = p; cubicControl = c2
            case UInt8(ascii: "q"), UInt8(ascii: "t"):
                let q: CGPoint
                if command | 0x20 == UInt8(ascii: "q") { guard let c = point() else { return commands }; q = c }
                else { q = lastQuad.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current }
                guard let p = point() else { return commands }
                commands.append(.curve(CGPoint(x: current.x + 2 / 3 * (q.x - current.x), y: current.y + 2 / 3 * (q.y - current.y)),
                                       CGPoint(x: p.x + 2 / 3 * (q.x - p.x), y: p.y + 2 / 3 * (q.y - p.y)), p))
                current = p; quadControl = q
            case UInt8(ascii: "a"):
                guard let rx = scanner.number(), let ry = scanner.number(), let rotation = scanner.number(),
                      let large = scanner.flag(), let sweep = scanner.flag(), let p = point() else { return commands }
                commands += arc(from: current, rx: rx, ry: ry, rotation: rotation, large: large, sweep: sweep, to: p)
                current = p
            case UInt8(ascii: "z"):
                commands.append(.close); current = start
            default:
                return commands
            }
            lastControl = cubicControl
            lastQuad = quadControl
        }
        return commands
    }

    // SVG elliptical arc to cubic curves (SVG 1.1 implementation notes F.6.5–F.6.6).
    static func arc(from p0: CGPoint, rx: CGFloat, ry: CGFloat, rotation: CGFloat, large: Bool, sweep: Bool, to p: CGPoint) -> [Command] {
        guard p0 != p else { return [] }
        var rx = abs(rx), ry = abs(ry)
        guard rx > 0, ry > 0 else { return [.line(p)] }
        let phi = rotation * .pi / 180, cosPhi = cos(phi), sinPhi = sin(phi)
        let dx = (p0.x - p.x) / 2, dy = (p0.y - p.y) / 2
        let x1 = cosPhi * dx + sinPhi * dy, y1 = -sinPhi * dx + cosPhi * dy
        let lambda = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
        if lambda > 1 { rx *= lambda.squareRoot(); ry *= lambda.squareRoot() }
        let numerator = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
        let denominator = rx * rx * y1 * y1 + ry * ry * x1 * x1
        let coefficient = (large == sweep ? -1 : 1) * max(0, numerator / denominator).squareRoot()
        let cx1 = coefficient * rx * y1 / ry, cy1 = -coefficient * ry * x1 / rx
        let cx = cosPhi * cx1 - sinPhi * cy1 + (p0.x + p.x) / 2
        let cy = sinPhi * cx1 + cosPhi * cy1 + (p0.y + p.y) / 2
        func angle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat { atan2(ux * vy - uy * vx, ux * vx + uy * vy) }
        let theta = angle(1, 0, (x1 - cx1) / rx, (y1 - cy1) / ry)
        var delta = angle((x1 - cx1) / rx, (y1 - cy1) / ry, (-x1 - cx1) / rx, (-y1 - cy1) / ry)
        if !sweep && delta > 0 { delta -= 2 * .pi } else if sweep && delta < 0 { delta += 2 * .pi }
        let segments = max(1, Int((abs(delta) / (.pi / 2)).rounded(.up)))
        let step = delta / CGFloat(segments), t = 4 / 3 * tan(step / 4)
        func map(_ u: CGFloat, _ v: CGFloat) -> CGPoint {
            CGPoint(x: cx + rx * u * cosPhi - ry * v * sinPhi, y: cy + rx * u * sinPhi + ry * v * cosPhi)
        }
        var result: [Command] = []
        for i in 0..<segments {
            let a1 = theta + CGFloat(i) * step, a2 = a1 + step
            let c1 = map(cos(a1) - t * sin(a1), sin(a1) + t * cos(a1))
            let c2 = map(cos(a2) + t * sin(a2), sin(a2) - t * cos(a2))
            result.append(.curve(c1, c2, i == segments - 1 ? p : map(cos(a2), sin(a2))))
        }
        return result
    }
}

// Reads SVG path data: command letters, numbers written without separators
// ("1.6-4.2", ".95"), and the single-digit arc flags of compact paths ("011").
private struct PathScanner {
    let bytes: [UInt8]
    var index = 0
    init(_ bytes: [UInt8]) { self.bytes = bytes }
    private mutating func skipSeparators() {
        while index < bytes.count, [0x20, 0x09, 0x0A, 0x0D, UInt8(ascii: ",")].contains(bytes[index]) { index += 1 }
    }
    private func isLetter(_ b: UInt8) -> Bool { (b | 0x20) >= 97 && (b | 0x20) <= 122 && (b | 0x20) != UInt8(ascii: "e") }
    // The next command letter, or the previous command repeated when numbers follow.
    mutating func command(continuing previous: UInt8) -> UInt8? {
        skipSeparators()
        guard index < bytes.count else { return nil }
        if isLetter(bytes[index]) { defer { index += 1 }; return bytes[index] }
        return previous == 0 ? nil : previous
    }
    mutating func number() -> CGFloat? {
        skipSeparators()
        let begin = index
        if index < bytes.count, bytes[index] == UInt8(ascii: "-") || bytes[index] == UInt8(ascii: "+") { index += 1 }
        var dot = false, digits = false
        while index < bytes.count {
            let b = bytes[index]
            if b >= 48 && b <= 57 { digits = true; index += 1 }
            else if b == UInt8(ascii: "."), !dot { dot = true; index += 1 }
            else { break }
        }
        if digits, index < bytes.count, bytes[index] | 0x20 == UInt8(ascii: "e") {
            var j = index + 1
            if j < bytes.count, bytes[j] == UInt8(ascii: "-") || bytes[j] == UInt8(ascii: "+") { j += 1 }
            if j < bytes.count, bytes[j] >= 48 && bytes[j] <= 57 {
                index = j
                while index < bytes.count, bytes[index] >= 48 && bytes[index] <= 57 { index += 1 }
            }
        }
        guard digits, let value = Double(String(decoding: bytes[begin..<index], as: UTF8.self)) else { index = begin; return nil }
        return CGFloat(value)
    }
    mutating func flag() -> Bool? {
        skipSeparators()
        guard index < bytes.count, bytes[index] == 48 || bytes[index] == 49 else { return nil }
        defer { index += 1 }
        return bytes[index] == 49
    }
}
