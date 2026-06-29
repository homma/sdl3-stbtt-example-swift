import SDL3

class Text {
  var pixelSize: UInt32 = 0

  var window: Window

  var font: Font
  var str: String

  var color: SDL_Color

  var texture: UnsafeMutablePointer<SDL_Texture>

  init(win: Window, font: Font, str: String, size: UInt32, color: SDL_Color) {
    self.window = win
    self.font = font
    self.str = str
    self.pixelSize = size
    self.color = color

    // dummy
    texture = SDL_CreateTexture(
      window.renderer, SDL_PIXELFORMAT_UNKNOWN, SDL_TEXTUREACCESS_STATIC, 1, 1)

    font.setPixelSize(size)
    createTexture()
  }

  deinit {
    SDL_DestroyTexture(texture)
  }

  func textBounds() -> SDL_Point {
    var textWidth: Int32 = 0
    var textHeight: Int32 = 0

    for ch in str {
      guard let ucharCode = ch.unicodeScalars.first?.value else {
        print("Invalid Character: \(ch)")
        break
      }

      let charCode = Int32(ucharCode)

      let glyph = font.getGlyph(charCode: charCode)

      textWidth += glyph.advance

      if textHeight < glyph.y + glyph.surface.pointee.h {
        textHeight = glyph.y + glyph.surface.pointee.h
      }
    }

    return SDL_Point(x: textWidth, y: textHeight)
  }

  func createTexture() {
    font.setPixelSize(pixelSize)

    let bounds = textBounds()
    let width = bounds.x
    let height = bounds.y

    // drawing surface
    let targetFormat = SDL_PIXELFORMAT_RGBA32
    let targetSurface = SDL_CreateSurface(width, height, targetFormat)

    var targetLeft: Int32 = 0
    var prevChar: Int32 = 0
    for ch in str {
      guard let ucharCode = ch.unicodeScalars.first?.value else {
        print("Invalid Character: \(ch)")
        break
      }

      let charCode = Int32(ucharCode)

      // kerning
      var kern: Int32 = 0
      if prevChar != 0 {
        kern = font.getKerning(prevChar: prevChar, currentChar: charCode)
      }

      // get glyph
      let glyph = font.getGlyph(charCode: charCode)

      // change color upon blit
      SDL_SetSurfaceColorMod(glyph.surface, color.r, color.g, color.b)

      // change blend mode
      SDL_SetSurfaceBlendMode(glyph.surface, SDL_BLENDMODE_BLEND_PREMULTIPLIED)

      // target rect
      let targetX = targetLeft + kern + glyph.left
      let targetY = glyph.y
      let targetW = glyph.surface.pointee.w
      let targetH = glyph.surface.pointee.h
      var targetRect = SDL_Rect(x: targetX, y: targetY, w: targetW, h: targetH)

      // blit
      // nil -> use whole
      SDL_BlitSurface(glyph.surface, nil, targetSurface, &targetRect)

      targetLeft += glyph.advance
      prevChar = charCode
    }

    // texture
    texture = SDL_CreateTextureFromSurface(window.renderer, targetSurface)
  }

  func textureWidth() -> Int32 {
    return texture.pointee.w
  }

  func textureHeight() -> Int32 {
    return texture.pointee.h
  }

  func draw(left: Float, top: Float) {
    // draw texture
    let width = Float(textureWidth())
    let height = Float(textureHeight())
    var destRect = SDL_FRect(x: left, y: top, w: width, h: height)

    // nil -> use whole
    SDL_RenderTexture(window.renderer, texture, nil, &destRect)
  }
}
