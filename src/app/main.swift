import SDL3

@available(macOS 13.0, *)
func main() -> Int32 {

  if !SDL_Init(SDL_INIT_VIDEO) {
    print("SDL_Init failed.")
    return 1
  }

  let win = Window(title: "My SDL3 Window", width: 640, height: 480)

  // macOS default Japanese font
  let fontPath = "/System/Library/Fonts/ヒラギノ角ゴシック W3.ttc"
  guard let font = Font(fontPath: fontPath) else {
    return 1
  }

  // text data
  let str1 = "こんにちは、世界！"
  let txt1 = Text(win: win, font: font, str: str1, size: 42, color: Color.black)

  let str2 = "Hello, World!"
  let txt2 = Text(win: win, font: font, str: str2, size: 30, color: Color.blue)

  var event = SDL_Event()
  var quit = false

  while quit != true {
    while SDL_PollEvent(&event) {
      if event.type == SDL_EVENT_QUIT.rawValue {
        quit = true
      }
    }

    win.clear()

    // draw text
    txt1.draw(left: 100.0, top: 150.0)
    txt2.draw(left: 300.0, top: 300.0)

    win.renderPresent()

    SDL_Delay(100)
  }

  SDL_Quit()

  return 0
}

if #available(macOS 13.0, *) {
  _ = main()
}
