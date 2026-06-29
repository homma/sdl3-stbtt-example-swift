// swift-tools-version: 6.3

import PackageDescription

// # Targets

// ## lib target

// ### SDL3
let sdl3_path = "sdl3"
let sdl3_target = Target.systemLibrary(name: sdl3_path)

// ### stb_truetype
let stbtt_path = "stbtt"
let header_path = "include"
let stbtt_target = Target.target(name: stbtt_path, publicHeadersPath: header_path)

// ## exec target
let exec_path = "app"
let sdl3_dependency = Target.Dependency.target(name: sdl3_path)
let stbtt_dependency = Target.Dependency.target(name: stbtt_path)
let exec_dependencies = [sdl3_dependency, stbtt_dependency]
let exec_target = Target.executableTarget(name: exec_path, dependencies: exec_dependencies)

// ## targets
let targets = [exec_target, sdl3_target, stbtt_target]

// # Products

// ## app product
let app_name = "myapp"
let app_targets = [exec_path]
let app_product = Product.executable(name: app_name, targets: app_targets)

// ## products
let products = [app_product]

// # Platform

// ## SDL3 binary is built for macOS 26.0
let version = SupportedPlatform.MacOSVersion.v26
let platform = SupportedPlatform.macOS(version)
let platforms = [platform]

// # Package
let package = Package(name: app_name, platforms: platforms, products: products, targets: targets)
