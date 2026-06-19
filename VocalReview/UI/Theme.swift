import SwiftUI
import AppKit

/// Native-clean design tokens for the Vocal Review dossier canvas.
enum Theme {
  static let accent = Color(light: .hex(0x1f7d5c), dark: .hex(0x46c596))
  static let accentText = Color(light: .hex(0x176049), dark: .hex(0x46c596))
  static let accentSoft = Color(
    light: .hex(0xd8efe4),
    dark: .rgba(red: 70, green: 197, blue: 150, alpha: 0.16)
  )
  static let accentTint = Color(
    light: .hex(0xf0f9f4),
    dark: .rgba(red: 70, green: 197, blue: 150, alpha: 0.08)
  )
  static let onAccent = Color(light: .white, dark: .hex(0x1e1e21))
  static let statusRed = Color(light: .hex(0xff3b30), dark: .hex(0xff5a52))

  static let content = Color(light: .hex(0xffffff), dark: .hex(0x1d1d20))
  static let bar = Color(light: .hex(0xf7f7f9), dark: .hex(0x252529))
  static let ledger = Color(light: .hex(0xf6f6f8), dark: .hex(0x161618))
  static let inset = Color(light: .hex(0xf4f4f7), dark: .hex(0x27272c))
  static let elevated = Color(light: .hex(0xffffff), dark: .hex(0x2b2b30))
  static let hud = Color(light: .hex(0xffffff), dark: .hex(0x2c2c31))

  static let ink = Color(light: .hex(0x1b1c1e), dark: .hex(0xf1f1f4))
  static let ink2 = Color(light: .hex(0x5a616a), dark: .hex(0xb2b2ba))
  static let faint = Color(light: .hex(0x9aa0a8), dark: .hex(0x7f7f88))
  static let hairline = Color(light: .hex(0xe6e6ea), dark: .hex(0x34343a))
  static let hairline2 = Color(light: .hex(0xeeeef1), dark: .hex(0x2a2a2f))
  static let done = Color(light: .hex(0x9aa0a8), dark: .hex(0x7f7f88))

  static let radius: CGFloat = 10
  static let radiusSmall: CGFloat = 8

  /// Width of the staged-edits ledger rail; the voice overlay offsets by the
  /// same amount to stay centered over the focus pane.
  static let railWidth: CGFloat = 344
}

/// Small uppercase section header used throughout.
struct SectionLabel: View {
  let text: String
  init(_ text: String) { self.text = text }
  var body: some View {
    Text(text.uppercased())
      .font(.system(size: 11, weight: .semibold))
      .foregroundStyle(Theme.faint)
  }
}

extension View {
  /// Grouped-inset surface (a subtle filled, hairline-bordered rounded rect).
  func insetGroup(_ radius: CGFloat = Theme.radius, fill: Color = Theme.inset) -> some View {
    background(fill, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: radius, style: .continuous)
          .strokeBorder(Theme.hairline, lineWidth: 0.5)
      )
  }
}

private extension Color {
  init(light: NSColor, dark: NSColor) {
    self.init(nsColor: NSColor(name: nil) { appearance in
      let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
      return isDark ? dark : light
    })
  }
}

private extension NSColor {
  static func hex(_ value: UInt32) -> NSColor {
    let red = CGFloat((value >> 16) & 0xff) / 255
    let green = CGFloat((value >> 8) & 0xff) / 255
    let blue = CGFloat(value & 0xff) / 255
    return NSColor(calibratedRed: red, green: green, blue: blue, alpha: 1)
  }

  static func rgba(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> NSColor {
    NSColor(calibratedRed: red / 255, green: green / 255, blue: blue / 255, alpha: alpha)
  }
}
