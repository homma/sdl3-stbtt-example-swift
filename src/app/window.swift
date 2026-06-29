import SDL3

typealias SDL_Window = OpaquePointer
typealias SDL_Renderer = OpaquePointer

class Window {
  var window: SDL_Window?
  var renderer: SDL_Renderer?

  let clearColor = SDL_Color(r: 245, g: 245, b: 248, a: 255)

  init(title: String, width: Int, height: Int) {
    let flags = UInt64(0)
    let success = SDL_CreateWindowAndRenderer(
      title, Int32(width), Int32(height), flags, &window, &renderer)
    if !success {
      let error = String(describing: SDL_GetError())
      print("SDL_CreateWindowAndRenderer failed: \(error)")
    }
  }

  deinit {
    if let renderer = renderer {
      SDL_DestroyRenderer(renderer)
    }
    if let window = window {
      SDL_DestroyWindow(window)
    }
  }

  func clear() {
    guard let renderer = renderer else { return }
    SDL_SetRenderDrawColor(renderer, clearColor.r, clearColor.g, clearColor.b, clearColor.a)
    SDL_RenderClear(renderer)
  }

  func renderPresent() {
    guard let renderer = renderer else { return }
    SDL_RenderPresent(renderer)
  }
}
