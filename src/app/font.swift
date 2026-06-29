import Foundation
import SDL3
import stbtt

class ColorPalette {
  var palette: UnsafeMutablePointer<SDL_Palette>

  init(color: SDL_Color) {
    let ncolors: Int32 = 256
    palette = SDL_CreatePalette(ncolors)

    for n in 0..<ncolors {
      let i = Int(n)
      palette.pointee.colors[i].r = color.r
      palette.pointee.colors[i].g = color.g
      palette.pointee.colors[i].b = color.b
      palette.pointee.colors[i].a = UInt8(i)  // 0 : transparent, 255 : opaque
    }
  }

  deinit {
    SDL_DestroyPalette(palette)
  }
}

struct SurfaceKey: Hashable {
  var pixelSize: UInt32
  var charCode: Int32
}

class Font {
  private(set) var fontBuffer: [Uint8]
  var fontInfo: stbtt_fontinfo = stbtt_fontinfo()

  var ascent: Int32 = 0
  var descent: Int32 = 0
  var lineGap: Int32 = 0

  var pixelSize: UInt32 = 0
  var scale: Float = 0.0
  var height: Int32 = 0
  var originY: Int32 = 0  // top - origin

  // store surfaces
  var surfaceCache: [SurfaceKey: Glyph] = [:]

  var whitePalette: ColorPalette

  // maximum number of pixels(bytes) in the surface store.
  var maxFontCacheSize: Int32 = Config.maxFontCacheSize
  var currentCacheSize: Int32 = 0

  @available(macOS 13.0, *)
  init?(fontPath: String) {
    let url = URL(filePath: fontPath)

    // read font data
    guard let data = try? Data(contentsOf: url) else {
      print("Reading file failed: \(fontPath)")
      return nil
    }
    self.fontBuffer = [UInt8](data)

    // get offset from ttc index
    let ttcOffset = stbtt_GetFontOffsetForIndex(fontBuffer, 0)

    // initialize font
    let success = stbtt_InitFont(&fontInfo, fontBuffer, ttcOffset)
    if success == 0 {
      print("stbtt_InitFont failed.")
      return nil
    }

    // get vertical metrics
    stbtt_GetFontVMetrics(&fontInfo, &ascent, &descent, &lineGap)

    // prepare default color palette for glyphs
    self.whitePalette = ColorPalette(color: Color.white)
  }

  deinit {
    // todo!
  }

  func storeGlyph(glyph: Glyph, pixelSize: UInt32, charCode: Int32) {
    let glyphSize = glyph.byteCount()

    if currentCacheSize + glyphSize > maxFontCacheSize {
      resetSurfaceCache()
    }

    currentCacheSize += glyphSize
    let surfaceKey = SurfaceKey(pixelSize: pixelSize, charCode: charCode)
    surfaceCache[surfaceKey] = glyph
  }

  func setMaxCacheSize(_ size: Int32) {
    if size < maxFontCacheSize {
      resetSurfaceCache()
    }
    maxFontCacheSize = size
  }

  func resetSurfaceCache() {
    surfaceCache.removeAll()
    currentCacheSize = 0
  }

  func setPixelSize(_ size: UInt32) {
    self.pixelSize = size
    self.scale = stbtt_ScaleForPixelHeight(&fontInfo, Float(size))
    self.originY = Int32(Float(ascent) * scale)
    self.height = Int32(Float(ascent - descent) * scale)
  }

  func getGlyph(charCode: Int32) -> Glyph {
    let surfaceKey = SurfaceKey(pixelSize: pixelSize, charCode: charCode)

    // if has glyph already
    if let glyph = surfaceCache[surfaceKey] {
      return glyph
    }

    // if does not have tha glyph, create one
    let glyph = Glyph(font: self, charCode: charCode)

    // store
    storeGlyph(glyph: glyph, pixelSize: pixelSize, charCode: charCode)

    return glyph
  }

  func getKerning(prevChar: Int32, currentChar: Int32) -> Int32 {
    let kadv = stbtt_GetCodepointKernAdvance(&fontInfo, prevChar, currentChar)
    return Int32(Float(kadv) * scale)
  }

  func printFaceInfo() {
    // todo!
  }
}
