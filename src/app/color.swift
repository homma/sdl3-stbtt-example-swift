import SDL3

enum Color {

  private static func color(_ r: UInt8, _ g: UInt8, _ b: UInt8, _ a: UInt8 = 255) -> SDL_Color {
    return SDL_Color(r: r, g: g, b: b, a: a)
  }

  // Base Colors
  static let white = color(255, 255, 255)
  static let black = color(0, 0, 0)

  static let red = color(255, 0, 0)
  static let green = color(0, 255, 0)
  static let blue = color(0, 0, 255)
  static let magenta = color(255, 0, 255)
  static let yellow = color(255, 255, 0)
  static let cyan = color(0, 255, 255)

  static let gray1 = color(238, 238, 238)
  static let gray2 = color(221, 221, 221)
  static let gray3 = color(204, 204, 204)
  static let gray4 = color(187, 187, 187)
  static let gray5 = color(170, 170, 170)
  static let gray6 = color(153, 153, 153)
  static let gray7 = color(136, 136, 136)
  static let gray8 = color(119, 119, 119)
  static let gray9 = color(102, 102, 102)
  static let gray10 = color(85, 85, 85)
  static let gray11 = color(68, 68, 68)
  static let gray12 = color(51, 51, 51)
  static let gray13 = color(34, 34, 34)
  static let gray14 = color(17, 17, 17)
}
