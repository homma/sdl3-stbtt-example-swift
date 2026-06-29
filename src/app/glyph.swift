import SDL3
import stbtt

class Glyph {
  private(set) var bitmap: UnsafeMutablePointer<UInt8>?
  private(set) var surface: UnsafeMutablePointer<SDL_Surface>

  // vertical parameters
  // y offset
  let y: Int32

  // horizontal parameters
  // advance width
  let advance: Int32
  // left side bearing
  let left: Int32

  init(font: Font, charCode: Int32) {
    // get horizontal offsets
    var adv: Int32 = 0
    var lft: Int32 = 0
    stbtt_GetCodepointHMetrics(&font.fontInfo, charCode, &adv, &lft)

    let scale = font.scale
    self.advance = Int32(Float(adv) * scale)
    self.left = Int32(Float(lft) * scale)

    var w: Int32 = 0
    var h: Int32 = 0
    var offsetX: Int32 = 0
    var offsetY: Int32 = 0

    let b = stbtt_GetCodepointBitmap(
      &font.fontInfo, font.scale, font.scale,
      charCode, &w, &h, &offsetX, &offsetY)

    self.bitmap = b

    let format = SDL_PIXELFORMAT_INDEX8
    let sfc: UnsafeMutablePointer<SDL_Surface>

    // bitmap is nil when char is space
    if self.bitmap == nil {

      if let s = SDL_CreateSurface(w, h, format) {
        sfc = s
      } else {
        let error = String(describing: SDL_GetError())
        fatalError("SDL_CreateSurface failed: \(error)")
      }

    } else {

      if let s = SDL_CreateSurfaceFrom(w, h, format, bitmap, w) {
        sfc = s
      } else {
        let error = String(describing: SDL_GetError())
        fatalError("SDL_CreateSurfaceFrom failed: \(error)")
      }
    }

    self.surface = sfc

    self.y = Int32(Float(font.ascent) * scale) + offsetY

    // this color is used only for making a stencil shape
    SDL_SetSurfacePalette(surface, font.whitePalette.palette)
  }

  deinit {
    SDL_DestroySurface(surface)

    if let bitmap = bitmap {
      stbtt_FreeBitmap(bitmap, nil)
    }
  }

  func byteCount() -> Int32 {
    let bytePerPixel: Int32 = 1
    return Int32(surface.pointee.w * surface.pointee.h * bytePerPixel)
  }

}
