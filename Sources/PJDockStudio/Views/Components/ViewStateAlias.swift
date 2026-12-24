import SwiftUI

/// Explicit alias to `SwiftUI.State<Value>` property wrapper.
/// Command Line Tools SDKs that declare the `State()` macro without bundling `SwiftUIMacros`
/// resolve `@State` to the missing macro plugin, whereas referencing the `SwiftUI.State`
/// struct directly compiles cleanly across both Xcode and Command Line Tools toolchains.
typealias ViewState<Value> = SwiftUI.State<Value>
