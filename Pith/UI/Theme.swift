import SwiftUI
import AppKit

/// Native-clean design tokens for the Pith dossier canvas.
enum Theme {
  // MARK: Accent (pine green) — reserve for staged/applied edits + the commit action.
  static let accent = Color(light: .hex(0x1f7d5c), dark: .hex(0x46c596))
  static let accentText = Color(light: .hex(0x176049), dark: .hex(0x6fd6ad))
  static let accentSoft = Color(
    light: .hex(0xd8efe4),
    dark: .rgba(red: 70, green: 197, blue: 150, alpha: 0.16)
  )
  static let accentTint = Color(
    light: .hex(0xf0f9f4),
    dark: .rgba(red: 70, green: 197, blue: 150, alpha: 0.18)
  )
  static let onAccent = Color(light: .white, dark: .hex(0x1e1e21))

  // MARK: Status — brightness-matched against the accent within each mode.
  static let statusRed = Color(light: .hex(0xe8443b), dark: .hex(0xff6f66))
  /// AI-uncertain / needs-confirmation (amber — distinct from the red alarm).
  static let warn = Color(light: .hex(0xb26a06), dark: .hex(0xf0b357))
  static let warnSoft = Color(
    light: .hex(0xfaeccf),
    dark: .rgba(red: 240, green: 179, blue: 87, alpha: 0.16)
  )
  static let warnTint = Color(
    light: .hex(0xfdf6e8),
    dark: .rgba(red: 240, green: 179, blue: 87, alpha: 0.08)
  )
  /// Successfully synced — reuses the accent so "applied" reads as a confirmed edit.
  static let applied = accent

  /// Completion (mark done / reviewed) — calm blue, distinct from the green "add" accent.
  static let info = Color(light: .hex(0x2f6ad0), dark: .hex(0x76aaf2))
  static let infoSoft = Color(
    light: .hex(0xe2ecfb),
    dark: .rgba(red: 118, green: 170, blue: 242, alpha: 0.16)
  )

  // MARK: Surfaces — elevation ramp (recessed ledger < content < bar < elevated/hud).
  static let content = Color(light: .hex(0xffffff), dark: .hex(0x1c1c1f))
  static let bar = Color(light: .hex(0xf8f7f6), dark: .hex(0x26262b))
  static let ledger = Color(light: .hex(0xf6f5f4), dark: .hex(0x121214))
  static let inset = Color(light: .hex(0xf4f3f2), dark: .hex(0x2a2a30))
  static let elevated = Color(light: .hex(0xffffff), dark: .hex(0x303036))
  static let hud = Color(light: .hex(0xffffff), dark: .hex(0x313137))

  // MARK: Ink — neutrals warmed a hair to agree with the pine accent.
  static let ink = Color(light: .hex(0x1b1c1e), dark: .hex(0xf1f1f4))
  static let ink2 = Color(light: .hex(0x5e6168), dark: .hex(0xb2b2ba))
  static let faint = Color(light: .hex(0xa09fa3), dark: .hex(0x7f7f88))
  static let done = Color(light: .hex(0xa09fa3), dark: .hex(0x7f7f88))

  // MARK: Lines — translucent so a hairline picks up whatever it sits on.
  static let hairline = Color(light: .mono(0, 0.10), dark: .mono(1, 0.12))
  static let hairline2 = Color(light: .mono(0, 0.05), dark: .mono(1, 0.06))
  /// Solid neutral fill for the progress track's empty segments (not a border).
  static let track = Color(light: .hex(0xe4e3e2), dark: .hex(0x3a3a40))

  // MARK: Radii
  static let radius: CGFloat = 10
  static let radiusSmall: CGFloat = 8
  static let radiusChip: CGFloat = 6
  static let radiusLarge: CGFloat = 16

  /// Width of the staged-edits ledger rail; the voice overlay offsets by the
  /// same amount to stay centered over the focus pane.
  static let railWidth: CGFloat = 344

  // MARK: Spacing — one 4pt rhythm for every gap/pad.
  enum Space {
    static let s1: CGFloat = 4
    static let s2: CGFloat = 8
    static let s3: CGFloat = 12
    static let s4: CGFloat = 16
    static let s5: CGFloat = 20
    static let s6: CGFloat = 24
    static let s8: CGFloat = 32
  }

  // MARK: Type scale — rounded for object titles + the coach's spoken voice;
  // default SF for chrome, labels, body, and meta.
  enum Fonts {
    // New York (serif) carries the editorial moments: page titles + the coach's voice.
    static let display = Font.system(size: 30, weight: .semibold, design: .serif)
    static let title = Font.system(size: 28, weight: .semibold, design: .serif)
    static let coach = Font.system(size: 22, weight: .medium, design: .serif)
    // SF Pro for everything functional.
    static let heroAction = Font.system(size: 22, weight: .semibold)
    static let headline = Font.system(size: 15, weight: .medium)
    static let body = Font.system(size: 13)
    static let callout = Font.system(size: 13, weight: .medium)
    static let footnote = Font.system(size: 12)
    static let caption = Font.system(size: 11, weight: .semibold)
    static let micro = Font.system(size: 10, weight: .semibold)
  }
}

/// Small uppercase section header used throughout.
struct SectionLabel: View {
  let text: String
  init(_ text: String) { self.text = text }
  var body: some View {
    Text(text.uppercased())
      .font(Theme.Fonts.caption)
      .tracking(0.5)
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

  /// Monochrome translucent (white=0 → black, white=1 → white) for adaptive hairlines.
  static func mono(_ white: CGFloat, _ alpha: CGFloat) -> NSColor {
    NSColor(calibratedWhite: white, alpha: alpha)
  }
}
