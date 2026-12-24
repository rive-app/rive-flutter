## 0.15.0

- Bumps to `rive_native: 0.2.0`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Changes

- Android: adds an experimental Vulkan backend for the Rive renderer. Opt in with `RiveNative.init(androidBackend: RiveAndroidRenderBackend.vulkan)` before using Rive; the first `init` call decides the backend. It needs API 29 or higher, and devices that cannot run it fall back to OpenGL ES, which stays the default. `RiveNative.instance.androidRenderBackend` reports which one runs.
- `Factory.makeImageFromUiImage` makes a `RenderImage` from a `dart:ui` `Image` the app already holds, for example one from an `ImageProvider`, without encoding it to PNG and decoding it again. `Factory.flutter` draws that image directly and `Factory.rive` copies its pixels. See [#680](https://github.com/rive-app/rive-flutter/issues/680).
- Plays Opus audio in Rive files.
- A drag listener or script can lock the pointer on macOS, Windows, Linux and web. Rive hides the cursor, holds it in place and moves the drag by how far the mouse goes. Set `PointerLockPlatform.instance` to lock it on other platforms.
- With nested scroll views, one view takes a drag and keeps it until the pointer lifts. Across axes, the first view past its threshold wins. On the same axis, the innermost view that can still move wins, and a view already at its end leaves the drag to the one around it.
- Web: `Factory.rive` uses WebGL pixel local storage only on Apple silicon Macs and renders with MSAA everywhere else.

### Performance

- Every platform but web: `File.decode`, `Factory.rive.decodeImage` and `Font.decode` copy their bytes to native memory in one block instead of one byte at a time.
- `Factory.flutter` frees an image's memory as soon as Rive stops using it, instead of when Dart garbage collects it.

### Fixes

- `ViewModel.properties` and `ViewModelInstance.properties` list font and blob properties as the new `DataType.font` and `DataType.blob`. They threw a `RangeError`.

## 0.15.0-dev.6

- Bumps to `rive_native: 0.2.0-dev.6`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Changes

- Breaking: macOS apps that use Swift Package Manager need a deployment target of macOS 11 or later, which Rive's macOS libraries already required. Flutter 3.47 and later raise it for you. With earlier versions, set the Runner target's macOS Deployment Target to 11.0.
- Breaking: apps that use CocoaPods need a deployment target of iOS 13 or macOS 11 or later, which Rive's libraries already required. Flutter raises it for you from 3.35 on iOS and from 3.47 on macOS. With earlier versions, set `platform :ios, '13.0'` or `platform :osx, '11.0'` in the Podfile, and the Runner target's Deployment Target to match.
- Breaking: on web, `RenderTexture.shouldRecordDeferredFrame` is removed. `canAcceptDeferredFrame` answers the same question.

### Performance

- Web: when the GPU is slower than the display, the deferred render worker draws every frame it can. It used to wait a whole number of refreshes between frames, which drew fewer than rendering without the worker.
- Web: looking up properties, state machines and text runs by name, and reading and setting string values and text, are faster.

### Fixes

- iOS/macOS: apps that use Swift Package Manager load Rive files after Xcode archives them for TestFlight, the App Store or distribution. The archive strip removed the symbols Rive looks up at runtime, and loading failed with `Failed to lookup symbol` for `loadRiveFile`, `init` or `makeFlutterFactory`. Setting the app's Strip Style to Non-Global Symbols is no longer needed. See [#617](https://github.com/rive-app/rive-flutter/issues/617) and [#641](https://github.com/rive-app/rive-flutter/issues/641).
- iOS, macOS and Windows: when a Rive scene renders slower than the display refreshes, Rive skips frames until it catches up. It used to block the UI thread, which froze gestures and other Flutter animations along with it. See [#676](https://github.com/rive-app/rive-flutter/issues/676).
- Windows: `Factory.rive` works in apps whose engine has no implicit view, such as multi-window apps, on Flutter 3.47 and later. `RiveNative.init()` returned `RiveRendererUnavailable` with "Rive failed to find a Flutter View." See [#629](https://github.com/rive-app/rive-flutter/issues/629).
- iOS/macOS (CocoaPods): builds that download the native libraries no longer fail with `Could not find a file named "pubspec.yaml" in ".../ios/Pods"` on Flutter 3.32 to 3.47. See [#566](https://github.com/rive-app/rive-flutter/issues/566).
- Windows, Linux and Android: setup downloads Rive's native libraries again when their folder in the package is missing or empty, instead of reporting them as already present. Windows builds failed with `LNK1181` on `rive_native.lib`, Linux builds failed to link, and Android built the app without them. See [#566](https://github.com/rive-app/rive-flutter/issues/566).
- iOS/macOS: Rive looks up its native functions in its own framework, so a function of the same name in the app or in another library no longer runs in place of Rive's. See [#618](https://github.com/rive-app/rive-flutter/issues/618).
- Android, Linux, and iOS/macOS with CocoaPods: Rive's native library no longer exports Rive's internals or the C libraries it bundles, such as libwebp, libpng, HarfBuzz and miniaudio, so their names no longer clash with the same names in the app or in another library. See [#618](https://github.com/rive-app/rive-flutter/issues/618).
- Disposing a `FileLoader` while its file is still loading, for example by leaving a screen before its `RiveWidgetBuilder` shows the artboard, no longer fails with "Null check operator used on a null value", or "Unexpected null value" on web. The loader releases the late file and `FileLoader.file()` throws a `RiveFileLoaderException`, which an unmounted `RiveWidgetBuilder` ignores. A `FileLoader` that fails to load reports the error once instead of also raising an unhandled one. See [#615](https://github.com/rive-app/rive-flutter/issues/615).
- Web: with `Factory.flutter`, the time to draw each shape no longer grows with the number of shapes alive, which made large scenes slow. See [#678](https://github.com/rive-app/rive-flutter/issues/678).
- `Factory.flutter`: memory no longer grows while content animates.
- iOS/macOS: with `Factory.rive`, a mesh whose vertices change every frame no longer draws with a later frame's vertices when the GPU falls behind.
- Web: on Mali GPUs, `Factory.rive` renders with MSAA instead of WebGL pixel local storage, which loses writes and freezes the device on some Mali drivers.
- Web: a trackpad swipe into the end of a Rive scroll view bounces back once the swipe's momentum starts. It stretched past the edge until the momentum ended.
- `File.decode`, `File.asset`, `File.url` and `File.path` throw the init failure's `StateError` with either factory. After a failed `init()`, reading `Factory.flutter` threw `LateInitializationError: Field 'makeFlutterFactory' has not been initialized` on web. On native platforms without the library, `Factory.flutter` threw an `ArgumentError`, and so did `Factory.rive` on Android.
- Web: `Factory.flutter` can be passed to `File.decode`, `File.asset` and `File.url` before `init()` has completed. It threw the same `LateInitializationError`.
- iOS/macOS: Rive's frameworks for Swift Package Manager and CocoaPods ship a privacy manifest that declares the required-reason APIs they call, `mach_absolute_time` and `fstat`.

## 0.15.0-dev.5

- Bumps to `rive_native: 0.2.0-dev.5`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Changes

- Breaking: `RiveNative.init()` returns a `RiveNativeInit` instead of a `bool`, on every platform. `RiveNativeReady` means Rive is ready. `RiveRendererUnavailable` means the device has no Rive renderer, so use `Factory.flutter`; its `reason` says why. `RiveNativeInitFailed` carries a `message` with the cause and fix, and the `error` and `stackTrace` behind it. `init()` never throws, a call after a failure tries again, and ignoring the result is an analyzer warning. Under `flutter test`, the published native libraries report `RiveRendererUnavailable`.
- `File.decode`, `File.asset`, `File.url` and `File.path` throw a `StateError` with that message when `init()` failed. They used to decode against a runtime that never started.

### Fixes

- macOS, Windows: apps with several Flutter windows no longer crash when more than one window shows `Factory.rive` content.
- Windows: closing one of several Flutter windows no longer frees the Rive renderer state the others still draw with.
- Web: `StateMachine.inputs` and `StateMachine.inputAt` work in apps built with `--wasm`. They returned an empty list and `null`. See [#593](https://github.com/rive-app/rive-flutter/issues/593).
- Web: a still artboard redraws when its images finish decoding. It used to show without them until something else changed it. Adds `RenderTexture.imageDecoded` for code that drives its own texture.
- Web: an image drawn by more than one widget with `Factory.rive`, such as one from `Factory.rive.decodeImage`, uploads to the GPU once per widget instead of on every draw, which dropped frames while the widgets animated. See [#652](https://github.com/rive-app/rive-flutter/issues/652).
- Web: large paths and gradients with many stops no longer fail with a detached `ArrayBuffer` error when building them grows Rive's memory.
- `RenderPath.commands` returns its own path's commands when another path's commands are read before the loop ends. On web it also keeps working when Rive's memory grows mid-loop.
- Android: supports Flutter's built-in Kotlin on Android Gradle Plugin 9. Builds with `android.builtInKotlin=true` no longer fail, and Flutter's "plugins that apply Kotlin Gradle Plugin (KGP)" warning no longer lists `rive_native`. See [#639](https://github.com/rive-app/rive-flutter/issues/639).
- Android: removing a Rive widget no longer blocks the UI until Rive finishes the rendering already queued. While a script compiled its shaders for the first time, that froze the app for seconds. See [#661](https://github.com/rive-app/rive-flutter/issues/661).
- Web: apps built with `--wasm` can read the values of `File.enums`, which threw a type error. Looking up view model properties, state machines or text runs by name, setting string and enum values, and typing into Rive text inputs keep working after Rive's memory grows. They failed with a detached `ArrayBuffer` error once enough files had loaded. Thanks [rydmike](https://github.com/rydmike) for the diagnosis and fix. See [#670](https://github.com/rive-app/rive-flutter/issues/670).
- Web, `Factory.flutter`: content that Rive fades as a group, such as an artboard list item or a scripted drawable with an opacity below 1, draws faded. It drew at full opacity.
- Web: `File.enums` returns an empty list after `dispose()`, as on native. It threw a `TypeError`.
- Web, `--wasm`: `ArtboardPaintSource.updateDataBinds` and `RenderPaint.modulatedArtboard` return their result. They threw `JS value is not a boolean`.
- Web: `RiveNative.init()` no longer hangs when the browser cannot load Rive's wasm files, for example when their host is unreachable, answers with an error, or serves a page in their place. It now completes and reports the failure.
- `RiveNative.init()` no longer hangs on every later call after the native library fails to load or the render context fails to start. It reports the failure.
- Web: when the browser refuses a WebGL2 context, `Factory.rive.isSupported` is false and decoding with `Factory.rive` returns null, as on a native device without the Rive renderer. `isSupported` was always true and the file drew nothing.
- Web: when the first wasm build refuses to start and the host answers the compatibility build's path with a page, the failure names the compatibility build instead of rerunning the first one.
- Android: builds no longer fail with `sh: dart: command not found` when `dart` is not on `PATH`, as with FVM, builds started from an IDE, and CI. The setup task runs the `dart` of the Flutter SDK building the app. See [#646](https://github.com/rive-app/rive-flutter/issues/646).
- Windows: `dart run rive_native:setup` no longer fails with `Expand-Archive : A positional parameter cannot be found` when the package path contains a space. See [#647](https://github.com/rive-app/rive-flutter/issues/647).
- `dart run rive_native:setup` with several platforms sets up all of them. It used to stop at the first one already set up. It also restores the libraries `flutter test` loads after a `flutter clean`.

## 0.15.0-dev.4

- Bumps to `rive_native: 0.2.0-dev.4`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Changes

- Breaking: custom painters separate advancing from drawing. A `RenderTexturePainter` implements `advance(elapsedSeconds)` and `paint(texture, devicePixelRatio, size)`; a `SharedTexturePainter` implements `advanceSharedTexture(elapsedSeconds)`, `needsSharedPaint` and `paintIntoSharedTexture(texture)`. The paint methods no longer take the elapsed time or return whether to keep advancing.
- A focused text input now blurs when a primary press lands outside it, as a platform text field does.
- Adds `PointerButton` and a `button` argument to `StateMachine.pointerDown`, `pointerUp`, `dragStart` and `dragEnd`, so listeners can match secondary and middle mouse buttons. `button` defaults to `PointerButton.primary`. `StateMachine.listensToButtonAt` reports whether a listener under a position responds to a button.

### Performance

- `RiveWidget` redraws only when its artboard changed, with both `Factory.rive` and `Factory.flutter`, and `RivePanel` redraws only when one of its widgets changed. A frame that advances without changing anything keeps showing the last drawn frame. Pass `drawOptimization: DrawOptimization.alwaysDraw` to `RiveWidget`, `RivePanel` or `SharedRenderTexture.create` to redraw every advanced frame. See [#665](https://github.com/rive-app/rive-flutter/issues/665).
- Android: opt in with `RiveNative.init(androidHardwareBuffers: true)` and, on API 29 and up, Rive draws straight into hardware buffers that Flutter samples as-is, with no surface swap or blit per frame. On a Pixel 8a showing 8 to 16 widgets this frees about one CPU core and 20 to 40 MB of graphics memory; a widget whose scale animates, which recreates its texture every frame, drops fewer frames. Off by default; devices that cannot take the path, and everything below API 29, keep the surface path.

### Fixes

- `RiveWidgetBuilder` loads when `artboardSelector` or `stateMachineSelector` changes before the file finishes loading. It used to throw `LateInitializationError` and stay in `RiveLoading`. See [#653](https://github.com/rive-app/rive-flutter/issues/653).
- `RiveWidgetBuilder` shows the new file when a selector changes while a new `fileLoader` is still loading. It used to keep showing the previous loader's file, which may already be disposed.
- Android, OpenGL: Rive content that a script draws into a GPU canvas now renders. It came out empty, so a blur of it drew nothing, or a black band on Mali GPUs. See [#662](https://github.com/rive-app/rive-flutter/issues/662).
- Android: the Rive Renderer releases the memory it allocated for drawing once the last Rive widget is gone.
- Disposing a Rive widget no longer leaves its render target registered in the renderer. Over many widget lifetimes that let frames run further ahead of rendering. See [#660](https://github.com/rive-app/rive-flutter/issues/660).
- `RiveSemantics`: semantics inside a nested artboard come back when its hidden host is shown again.
- Windows: the app no longer hangs or crashes on exit while releasing the GPU device.
- Web: with Chrome's draft WebGL extensions enabled, content no longer stops rendering after the first frame with `GL_INVALID_OPERATION: glBlitFramebuffer: Blit feedback loop`. See [#635](https://github.com/rive-app/rive-flutter/issues/635).
- Passing a new controller to `RiveWidget` no longer leaves the internal `ArtboardWidgetPainter` that wrapped the previous controller undisposed. Disposing the controller is still up to you. See [#636](https://github.com/rive-app/rive-flutter/issues/636).
- `Factory.flutter`: `File.decode()` no longer waits for images from unrelated `Factory.decodeImage()` calls. If one of those never completed, for example an image decode started in a widget test that has since ended, every later file decode hung. See [#658](https://github.com/rive-app/rive-flutter/issues/658).
- iOS/macOS: Swift Package Manager no longer rejects the `rive_native` manifest with `value of type 'String' has no member 'replacingOccurrences'`, which stopped package resolution for the whole app. See [#634](https://github.com/rive-app/rive-flutter/issues/634).

## 0.15.0-dev.3

- Bumps to `rive_native: 0.2.0-dev.3`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- Adds keyboard focus to `RiveWidget`. When the graphic has focusable nodes, Tab and Shift+Tab move focus into and through it and out at either end, arrow keys move focus by position, and keys and typed characters reach the focused node, so a `TextInput` can be edited from the keyboard. Rive focus clears when Flutter focus leaves the widget. On by default; pass `keyboardFocus: false` to keep a graphic out of keyboard focus.
- Adds `StateMachine.hasFocusNodes` and `StateMachine.focusState` (`FocusState`: `hasFocus`, `expectsKeyboardInput`).
- Adds `File.artboardNames`, the artboard names in file order.

### Android performance

- Multiple `RiveWidget`s on screen no longer throttle each other or stay blank under load.
- Heavy Rive content no longer drags down the app's frame rate.

### Fixes

- Animations keep their speed when frames are skipped under load, and no longer jump ahead when rendering pauses briefly, such as the iOS app switcher.
- Windows: the Rive Renderer runs on GPUs limited to Direct3D feature level 11_0. Apps on that hardware used to crash on the first file load.
- Windows: when the Rive Renderer cannot start (no GPU adapter or D3D11 device), loading a file with `Factory.rive` fails with a `RiveFileLoaderException` instead of crashing. Fall back to `Factory.flutter`.
- Fixes a possible crash when a render texture and its deferred recording session are disposed in either order.

## 0.15.0-dev.2

- Bumps to `rive_native: 0.2.0-dev.2`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- Adds `RiveWidget.semantics`. Pass `RiveSemantics.enabled` to expose semantic data authored in the Rive file to screen readers, projected into Flutter's accessibility tree, or `RiveSemantics.auto` to activate only when the platform requests accessibility. The default, `RiveSemantics.disabled`, builds nothing and costs nothing.
- Adds global view model support with automatic binding: `RiveWidgetController` now binds at construction - default instances for the main and every global view model - or pass the new `main` / `globals` constructor parameters to choose instances (e.g. `RiveWidgetController(file, globals: {'Theme': DataBind.byInstance(theme)})`). Rebind later with `controller.bind({main, globals})`: one rebind per call, applied as a delta on the current bindings. Debug builds warn once when `bind` runs before the controller's first advance - pass the configuration to the constructor instead. Read bound instances back via `controller.viewModelInstance` and `controller.globalViewModelInstance(name)` - live reads, same object every time. Read-backs are views: `DataBind.byInstance` and the state machine's staging calls accept only `BindableViewModelInstance` (what `ViewModel.createInstance` and its siblings return), so re-binding a read-back is a compile error - create your own instance to share state across slots or controllers (yours are never disposed by the runtime).
- **Behavior change**: content with view models that was previously rendered unbound now renders its authored defaults, since construction binds automatically.
- **Removed**: `controller.dataBind`, `RiveWidgetBuilder.dataBind`, and `RiveLoaded.viewModelInstance`. See Migration below; for a bridge with no call-site changes, `import 'package:rive/legacy.dart'` restores `controller.dataBind` and `RiveLoaded.viewModelInstance` as deprecated extensions (frozen, removed in a future release).

### Migration

- `controller.dataBind(x)` -> pass it at construction: `RiveWidgetController(file, main: x)`; read it back via `controller.viewModelInstance`. The controller owns what it resolves - drop any manual dispose (`byInstance` instances remain yours).
- `RiveWidgetBuilder(dataBind: DataBind.auto())` -> delete the argument; construction now binds defaults automatically.
- `RiveWidgetBuilder(dataBind: DataBind.byInstance(x))` -> `controller: (file) => RiveWidgetController(file, main: DataBind.byInstance(x))`.
- `state.viewModelInstance` (on `RiveLoaded`) -> `state.controller.viewModelInstance`.
- Kept an instance in use past its controller? Create it yourself (`ViewModel.create*`, e.g. `createDefaultInstance`) and pass it via `byInstance` - caller-created instances are never disposed by the runtime.

### Fixes

- `RiveWidgetBuilder` no longer disposes a view model instance supplied via `DataBind.byInstance`; caller-owned instances survive the widget.
- `RiveWidgetBuilder` now disposes the previous controller and any view model instance it created when reconfigured (changed selectors), and when setup fails, instead of leaking them.
- iOS: audio resumes when the app returns from the background. See [#563](https://github.com/rive-app/rive-flutter/issues/563).
- Web: the deferred render worker works again on the Emscripten 4 build.
- Web: a widget that reuses a pooled canvas no longer shows the previous widget's last frame until its first frame lands.

## 0.15.0-dev.1

- Bumps to `rive_native: 0.2.0-dev.1`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- GPU Canvas support at runtime, enabled through deferred rendering.

### Fixes

- Resolved an Android performance regression caused by Flutter merging the UI and platform threads, which could block Flutter’s raster thread while Rive rendered. The new deferred renderer resolves this by recording frame N+1 (UI thread) while drawing frame N (separate rendering thread). Unblocking Flutter's UI and raster thread.
- The new deferred renderer resolves OpenGL context corruption that could occur when Rive competed with other native rendering solutions, such as Mapbox.
- Corrected the minimum Flutter version to 3.32.0 (Dart 3.8.0). It was declared as 3.28.0, so older Flutter versions resolved this package and then failed to compile. See [#643](https://github.com/rive-app/rive-flutter/issues/643).

### Deferred rendering

The Rive Renderer (`Factory.rive`) now uses deferred rendering on native platforms, and it is the only native mode. Each frame is recorded on the UI thread as a compact command stream and replayed on a dedicated render thread, so GPU work no longer blocks the UI thread. This results in substantial performance improvements, especially on Android where this new approach resolves a latent isue (see Fixes above).

Resources made with `Factory.rive` (paths, paints, images, text) are lightweight recording proxies that resolve during replay. Rendering behavior and output are unchanged for typical `RiveWidget` / file-based usage; the changes below matter when migrating advanced integrations.

Migrating:

- All Rive calls stay on the calling (UI) thread. The command stream has a single writer per frame, so advancing or drawing from other threads is not supported.
- **Breaking**: removes `Rive.batchAdvance` and `Rive.batchAdvanceAndRender` (and the native batch worker). Their worker threads recorded into the command stream concurrently and corrupted it. Advance and draw each state machine on the calling thread instead.
- `RenderTexturePainter.riveFactory` names the factory the painted content was made with, so the texture attaches its recording session (a sessionless texture draws nothing on native). Defaults to `Factory.rive` override with the decoded file's `File.riveFactory` when content records elsewhere (on web this opts single-file content into the per-file session worker path), or with null when the session is managed manually.
- One artboard instance per texture: showing the same artboard instance in two widgets leaves the later one blank, with a debug message. Create an artboard instance per widget.
- `Factory.rive` on native resolves to the render context's recording session. `file.riveFactory == Factory.rive` still holds, and resources created directly on `Factory.rive` record and render correctly.
- Advanced session control (manual attach/detach via `RenderTexture.useDeferredSession`, pacing, thread stats) is available through `package:rive_native/rive_deferred.dart`.

## 0.14.11

- Bumps to `rive_native: 0.1.11`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- Adds `RenderResolution` to control how a `Factory.rive` texture sizes its backing store: `display()` (default — layout × device pixel ratio × ancestor paint scale), `layout({scale})` (layout × device pixel ratio, ignores ancestor transforms), and `fixed(width, height)` (explicit physical pixels). Available on `RenderTexture.widget`, `RiveArtboardWidget`, and `RiveProceduralRenderingWidget`.
- **Web behavior change**: `RenderResolution.display()` now accounts for ancestor transforms on web, matching native — an upscaled widget renders sharp instead of stretched. Pass `RenderResolution.layout()` for the previous behavior.
- Adds `RiveNative.instance.releaseRenderResources()` to release cached render resources (web: pooled textures and the probe context), recreated on demand. No-op on other platforms.
- Adds `RiveNative.debugRenderTextureLogging` (web): logs render-texture create/reuse/release with live WebGL context counts.

### Fixes

- Windows: fixed a crash or hang when disposing a render texture with a frame in flight, such as closing the app under load or the desktop going to sleep. The fence wait thread could outlive teardown and either touch a destroyed texture registrar or block shutdown indefinitely (see core runtime issue [#86](https://github.com/rive-app/rive-runtime/issues/86)).
- Texture allocations under `display` and `layout` are capped at 4096 logical pixels per axis (aspect preserved), preventing runaway allocations under large ancestor scales.
- Web: canvas backing stores are clamped to the GPU's maximum render-target size.
- Web: render textures release their WebGL contexts on dispose (bounded reuse pool), browser-evicted contexts are purged instead of reused, and the MSAA probe context is released at startup — fixes context-limit exhaustion and permanently blank widgets.
- Changing `RiveWidget.drawOrder` / `SharedTextureView.drawOrder` on a mounted
  widget now restacks the shared-texture painters. Equal `drawOrder`s stack in
  widget-tree order.

## 0.14.10

- Bumps to `rive_native: 0.1.10`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed a "RenderBox was not laid out" crash that could occur when a `RiveWidget` (`Factory.rive`) was painted during certain transitions. See https://github.com/rive-app/rive-flutter/issues/642.
- Rive Renderer (`Factory.rive`) rendering issues on Linux with later versions of Flutter (3.38+, see Flutter issue [182998](https://github.com/flutter/flutter/issues/182998))
- Various Rive scripting fixes and updates, notably:
  - Updated Luau to 0.728
  - Fixed the Lua `Data` global not being initialized, which left view model constructors such as `Data.MyViewModel.new()` unavailable to scripts

## 0.14.9

- Bumps to `rive_native: 0.1.9`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Touch and stylus pointer up (and cancel) now also dispatch a pointer exit, so listeners receive a Pointer Exit when a finger or pen lifts. This keeps enter/exit symmetric on mobile and matches other Rive runtimes. Mouse and trackpad pointers are unaffected, their exit still comes from the pointer leaving the artboard/widget.
- Fixed a crash when using `desktop_multi_window` on Windows with MicroProfile GPU init

### Changes

- `RiveWidgetController` now advances and applies the state machine with zero elapsed time after pointer down/up events. This ensures intermediate state, such as a view model property set on pointer down, is processed immediately, even when a pointer down and up occur within the same frame. Set it to `false` to opt out.
- Dropped the experimental tag from shared texture usage.

## 0.14.8

- Bumps to `rive_native: 0.1.8`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed Rive widgets blurring (`Factory.rive`) during parent rotation/skew animations.
- Fixed `RivePanel` painters never settling when multiple painters shared the same texture. Each painter previously owned its own ticker and the shared paint pass would re-call `advance` on settled siblings, accidentally reviving them. `SharedRenderTexture` now owns a single ticker that stops when every painter reports settled and restarts on new painters or wake notifications.
- Fixed shared-texture rendering for rotated, skewed, or mirrored `RiveWidget`s. The widget→panel transform now reaches the texture as a full 2D affine instead of being flattened to its scale diagonal, so the texture content matches how the `Texture` widget composites.
- Fixed `RiveWidget` swallowing controller swaps on a stable element (no `Key`) when drawing into a shared texture. The wrapping painter was bound to the original controller on first build and never rebuilt, so the new controller's state machine wasn't driving the on-screen artboard and disposing the old controller crashed at the native boundary.
- Improved `RiveWidget` and `RivePanel` (`Factory.rive`) flickering. The texture is reused and scaled during a resize and recreated at the new size once it settles.
- Fixed shared-texture (`RivePanel`) content not redrawing on a window resize that didn't change a child's size (e.g. a vertical resize of a fixed-width grid) — it previously only updated after an unrelated repaint.

### Changes

- Deprecated `RenderTexture.onTextureChanged` in favour of `addTextureChangedListener` / `removeTextureChangedListener`, which allow multiple painters to share a single texture.
- Added `RiveNativeRenderBox.textureResizeInterval` to tune how often the texture is recreated while resizing.

## 0.14.7

- Bumps to `rive_native: 0.1.7`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Breaking Changes

- Expose audio events through the Dart API. `Event` is a sealed class and `EventType` gains an `audio` value, so exhaustive `switch` statements over either now require a new `AudioRuntimeEvent` / `EventType.audio` arm.
- State machine event listeners now receive `AudioRuntimeEvent`s alongside `GeneralEvent` and `OpenUrlEvent`. Listeners that branch on event type with non-exhaustive `if`/`is` checks will see the new type pass through unhandled.

### Shared Texture API (Experimental)

- Add `SharedRenderTexture.create()` to construct a user-owned shared texture independent of the `RivePanel` lookup. Place it in the tree with the new `RiveSurface` widget and attach painters by passing the same instance to `RiveWidget.sharedTexture`. This lets a single native texture be shared across `RiveWidget`s that aren't ancestor/descendant of each other — siblings, separate subtrees, or across routes (e.g. via a Provider/Riverpod).
- Add `RiveSurface` widget that renders the native surface of a `SharedRenderTexture` anywhere in the tree. Wrapped in `IgnorePointer` by default; set `ignorePointer: false` to route pointer events to the texture widget.
- Add `RiveWidget.sharedTexture` parameter to draw into an explicit `SharedRenderTexture`, bypassing the ancestor-based `RivePanel` lookup. Takes precedence over `useSharedTexture` when both are set.
- `SharedRenderTexture` gained `dispose()` and `isDisposed`. Instances created via `SharedRenderTexture.create()` own their underlying native texture and must be disposed by the caller; instances constructed with an external `texture` are not affected.

### Fixes

- Fixed an issue where `setState` on an ancestor of a `RivePanel` (or `RiveSharedTexture`) would allocate a new `SharedRenderTexture` wrapper on every rebuild, dirtying every descendant `RiveWidget` and detaching their painters from the previous wrapper. The wrapper instance is now stable across ancestor rebuilds, and `RiveSharedTexture.updateShouldNotify` compares by identity.
- Fixed an iOS "carousel flash" where a stale post-frame paint callback queued before the last painter detached could fire afterwards with an empty painter list and momentarily blank the shared texture. The paint pass now no-ops when there are no painters.
- Fixed an issue where a `RiveWidget` drawing into a `RivePanel` shared texture could render at the wrong size when an ancestor `Transform.scale` animated. The shared-texture path now reads the live local-to-panel transform on every paint instead of relying on a cached scale that composited ancestors (`RepaintBoundary`, `Opacity` layers, `PageView`'s internal slots) could leave stale.
- Fixed a Windows crash in the `rive_native` `removeTexture` method channel handler when the texture id arrived as `int32_t` rather than `int64_t`. Most commonly seen when dragging the app window between displays with different DPI settings, or when rapidly creating/disposing render textures.

## 0.14.6

- Bumps to `rive_native: 0.1.6`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed [623](https://github.com/rive-app/rive-flutter/issues/623) - Explicitly nil Metal ivars in dealloc to prevent use-after-free on teardown

## 0.14.5

- Bumps to `rive_native: 0.1.5`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- Add optional `viewModelInstance` parameter to `File.artboardToBind`, allowing a `ViewModelInstance` to be bound to a `BindableArtboard`. When provided, the view model instance is set on the artboard property in the core runtime.

## 0.14.4

- Bumps to `rive_native: 0.1.4`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed an issue where `RivePanel` intercepted all pointer events. Hit testing now respects each `RiveWidget`'s configured `hitTestBehavior`.

### Build & Platform Updates

- Rive Renderer support for Linux
- Linux is now fully supported. Known issue: arm64 builds are not yet included; for now, build manually: https://rive.app/docs/runtimes/flutter/rive-native#building-rive-native
- Fixes a build issue where scripting build files were missing. We previously did not include the `scripting` folder, which is now required by other build files.
- Fixed a build issue when running ``dart run rive_native:setup --build`.
- Resolves `dart run rive_native:setup` concurrency issue [rive-flutter#609](https://github.com/rive-app/rive-flutter/issues/609). Downloads now use a unique temporary directory to support concurrent CLI runners.

## 0.14.3

- Bumps to `rive_native: 0.1.3`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Build & Platform Updates

- Adds Swift Package Manager support. Resolves issue [557](https://github.com/rive-app/rive-flutter/issues/557)

## 0.14.2

- Bumps to `rive_native: 0.1.2`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.
- Updated the minimum Flutter version to `3.28.0`. The Android platform code requires the new `onSurfaceCleanup` and `onSurfaceAvailable` methods, see [SurfaceProducer](https://api.flutter.dev/javadoc/io/flutter/view/TextureRegistry.SurfaceProducer.Callback.html).
- Add `enumType` string getter to `ViewModelInstanceEnum` which returns the name of the enum (not the property name).
- Add `valueStream<T>` to data binding properties that are observable (implementations of `ViewModelInstanceObservableValue`), which returns a `Stream<T>`. For example:

```
ViewModelInstanceNumber? numberProperty = viewModelInstance!.number('age');
Stream<double> stream = numberProperty!.valueStream;
```

### Fixes

- Fixed iOS/macOS build issues when using custom schemes and flavors. See issue [594](https://github.com/rive-app/rive-flutter/issues/594).

## 0.14.1

- Adds runtime [Rive Scripting](https://rive.app/docs/scripting/getting-started) support.
- Bumps to `rive_native: 0.1.1`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed [585](https://github.com/rive-app/rive-flutter/issues/585) - missing `artboard` `DataType` enum.

## 0.14.0

Major release, see the updated docs and migration guide:

- https://rive.app/docs/runtimes/flutter/flutter
- https://rive.app/docs/runtimes/flutter/migration-guide#version-0-14-0

Bumps to `rive_native: 0.1.0`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed Android build issues in certain environments. See issue [555](https://github.com/rive-app/rive-flutter/issues/555). Build commands are now executed from Gradle instead of CMakeLists, and the setup process automatically skips `rive_native:setup` if the required libraries are already downloaded.
- Fixed [570](https://github.com/rive-app/rive-flutter/issues/570) - `setState` called after dispose. Add cancellation checks to prevent stale state updates.

### Build & Platform Updates

- Android: Added support for skipping automated setup by setting `rive.native.skipSetup=true` in your app's `gradle.properties`. When enabled, you must manually run `dart run rive_native:setup --verbose --clean --platform android` to download the required libraries.

## 0.14.0-dev.14

- Marks methods to access text runs and state machine inputs as deprecated. While this functionality won't be removed in the near future, we encourage adoption of data binding to future-proof your Rive usage.
- Bumps to `rive_native: 0.0.17`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Improved library loading and error message. See issue [566](https://github.com/rive-app/rive-flutter/issues/566)
- Fixed layout issues that occurred on first render when using `Fit.layout` by correcting the order of artboard resizing and advancing calls. Added a new `RiveArtboardLayoutMixin` that provides common layout options for painters, including fit mode, alignment, and scale factor controls.
- Resolves an issue where under some conditions the graphic may not restart the animation ticker. Adds a `isTickerActive` to `RivePainter`.
- Fixed a lifetime issue with `FileAsset`s when the owning Rive `File` is destroyed.
- Only send `textureFrameAvailable` on main (platform) thread (iOS and macOS). This likely resolves crashes observed during Flutter engine teardown when using `Factory.rive`.

## 0.14.0-dev.13

Bumps to `rive_native: 0.0.16`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixes rendering issues on certain Android devices.
- Resolves an issue where under some conditions the graphic may not restart the animation ticker. Adds a `isTickerActive` to `RivePainter`.
- Ensure a Rive graphic is in the correct starting state (matching the Rive Editor play mode not design mode)

### Build & Platform Updates

- Bump minimum supported dependency for Flutter to `3.27.0` and Dart to `3.6.0`

## 0.14.0-dev.12

Bumps to `rive_native: 0.0.15`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed [556](https://github.com/rive-app/rive-flutter/issues/556). `getTransformTo` can return a negative width and height scale resulting in a texture creation with a negative width/height.
- Fixed [561](https://github.com/rive-app/rive-flutter/issues/561) Flutter web not initializing.

## 0.14.0-dev.11

Bumps to `rive_native: 0.0.14`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Graphics memory leak on Android when using the Rive Renderer.

## 0.14.0-dev.10

Bumps to `rive_native: 0.0.13`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

- Added multi-touch support

### Fixes

- Fixed [544](https://github.com/rive-app/rive-flutter/issues/544), which resulted in settled graphics not being visible after backgrounding the app when using `Factory.rive`.
- Fixed [529](https://github.com/rive-app/rive-flutter/issues/529), an assertion/crash on Windows debug builds when accessing `front()` on an empty vector.
- Fixed an issue where graphics would not update after layout when using the Flutter renderer.

### Build & Platform Updates

- Included `pdb` symbol files for `rive_native` on Windows to assist in debugging native errors.

## 0.14.0-dev.9

Bumps to `rive_native: 0.0.12`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

- Added multi-touch support
- Reduced the number of texture allocations made when resizing widgets using `Factory.rive`, improving memory efficiency and performance.
- Enhanced painting and texture creation behavior when resizing widgets or windows with `Factory.rive`, resulting in smoother widget resizing.
- Better aligned the native and web implementations to ensure consistent behavior across all platforms.

### Fixes

- Fixed an issue where `RivePanel` would not render anything after resizing if all graphics are settled.
- Resolved [issue #498](https://github.com/rive-app/rive-flutter/issues/498) where `Fit.scaleDown` was not working correctly with `Factory.rive`.
- Resolved [an issue](https://community.rive.app/c/support/rive-native-rendering-visible-aliasing-jagged-edges) where upscaling Rive widget transforms resulted in blurry textures when using `Factory.rive`.
- Fixed layout problems that occurred when certain `Fit` modes were used and the user switched to a different DPI screen.
- Fixed [487](https://github.com/rive-app/rive-flutter/issues/487) - automatically advances/paints a graphic when updating any view model property or any state machine input.
- Fixed instances where pointer exit was not working

## 0.14.0-dev.8

Bumps to `rive_native: 0.0.11`. Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed a crash in `preCommitCallback` for iOS and macOS.

### Build & Platform Updates

- Builds the native iOS and macOS libraries with Xcode 16.1 (bumped up from 15.4)

## 0.14.0-dev.7

Bumps to `rive_native: 0.0.10`

- Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Features

- Added [RivePanel] - a shared texture to draw multiple `RiveWidget`s to. This can have a big performance benefit when using `Factory.rive`. Read more [here](https://rive.app/docs/runtimes/flutter/flutter#using-rivepanel) and [here](https://rive.app/docs/runtimes/flutter/flutter#rivepanel) .
- Expose `localBounds` on `Component`.

### Fixes

- Fixed [496](https://github.com/rive-app/rive-flutter/issues/496) - playback now properly resumes during pointer interactions, preventing graphics from appearing frozen when users interact with them.
- Fixes an issue where graphics might settle (pause) too soon, by forcing an advance when the `elapsedSeconds` is zero.
- Fixes a potential crash in Android when a native pointer is no longer valid
- Fixed a crash when shutting down on Windows
- Fixed deleting the wrong texture from the wrong WebGL context

## 0.14.0-dev.6

Bumps to `rive_native: 0.0.9`

- Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Add missing `pointerExit` event logic.
- Fixed [507](https://github.com/rive-app/rive-flutter/issues/507) - Tests fail on Linux and Windows as native libs are not discoverable.
- Fixed incorrect key forwarding to child widgets.

## 0.14.0-dev.5

Bumps to `rive_native: 0.0.8`

- Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

- Expose `width` and `height` getters for `ImageAsset`. See issue [501](https://github.com/rive-app/rive-flutter/issues/501). This is only exposed to support older workflows. We now recommend using [Data Binding images](https://rive.app/docs/runtimes/data-binding#images). You can also alternatively expose the width and height of the component through data binding and listen to changes.

### Fixes

- Fixed a memory leak when listening to Rive Events that had Audio events. See issue [494](https://github.com/rive-app/rive-flutter/issues/494)
- Fixed a memory issue on WASM where large .riv files could invalidate our backing TypedArray views. This fix recreates these views if they are detached. See: https://github.com/emscripten-core/emscripten/issues/7294

## 0.14.0-dev.4

Bumps to `rive_native: 0.0.7`

- Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- Fixed running out of GL contexts by recycling HTML canvases
- Fixed an issue on Web (Rive Renderer) where certain graphics would settle (pause) too soon when exiting a settled state.
- Fixed an issue where the state machine would settle/pause too soon when resizing the widget (or native window) and when re entering from a backgrounded state (Android). See issue [496](https://github.com/rive-app/rive-flutter/issues/496)
- Fixed an issue where nothing is drawn on the first frame when `active` is false in `RiveWidgetController`. See issue [495](https://github.com/rive-app/rive-flutter/issues/495)

### Build & Platform Updates

- Linux: Initial Linux support (Flutter renderer).
- Fixed testing libraries not available when using `rive_native` as a Pub package. `rive_native` now copies the native libraries to the local app `build` directory.

## 0.14.0-dev.3

Bumps to `rive_native: 0.0.6`

- Updates the Rive C++ runtime and renderer for the latest features, bug fixes, and performance improvements.

### Fixes

- A dual mutex deadlock on iOS/macOS during window/texture resizing under certain conditions.
- An issue where the Rive Renderer requests a repaint on a disposed render object.

## 0.14.0-dev.2

### Fixes

- Fixed a crash on iOS for the Flutter renderer on cleanup.

## 0.14.0-dev.1

This is a significant update for Rive Flutter. We've completely removed all of the Dart code that was used for the Rive runtime and replaced it with our underlying [C++ Runtime](https://github.com/rive-app/rive-runtime).

This has resulted in significant changes to the underlying API.

Please see the [migration guide](https://rive.app/docs/runtimes/flutter/migration-guide), [Rive Flutter documentation](https://rive.app/docs/runtimes/flutter/flutter), and the updated example app for more information.

The core runtime code is now in [rive_native](https://pub.dev/packages/rive_native). This release uses `v0.0.4` of that package.

### What's New in 0.14.0

This release of Rive Flutter adds:

- The [Rive Renderer](https://rive.app/renderer)
- Support for [Data Binding](https://rive.app/docs/editor/data-binding/overview)
- Support for [Layouts](https://rive.app/docs/editor/layouts/layouts-overview)
- Support for [Scrolling](https://rive.app/docs/editor/layouts/scrolling)
- Support for N-[Slicing](https://rive.app/docs/editor/layouts/n-slicing)
- Support for [Vector Feathering](https://rive.app/blog/introducing-vector-feathering)
- All other features added to Rive that did not make it to the previous versions of Rive Flutter
- Includes the latest fixes and improvements for the Rive C++ runtime
- Adds prebuilt libraries, with the ability to build manually. See the [rive_native](https://pub.dev/packages/rive_native) package for more information
- Removes the `rive_common` package and replaces it with `rive_native`

Now that Rive Flutter makes use of the core Rive C++ runtime, you can expect new Rive features to be supported sooner for Rive Flutter.

**Note:** All your Rive graphics will still look and function the same as they did before.

## Requirements

### Dart and Flutter Versions

This release bumps to these versions:

```yaml
sdk: ">=3.5.0 <4.0.0"
flutter: ">=3.3.0"
```

## 0.13.20

- Fix: Windows/Linux building. Undefined symbol `hb_style_get_value`, see issue [437](https://github.com/rive-app/rive-flutter/issues/437)

## 0.13.19

- Adds the `isTouchScrollEnabled` property to `RiveAnimation` and `Rive` widgets. When `true` allows scrolling behavior to occur on Rive widgets when a touch/drag action is performed on touch-enabled devices. Defaults to `false`, which means Rive will "absorb" the pointer down event and a scroll cannot be triggered if the touch occurred within a Rive Listener area. Setting to `true` will impact Rive's capability to handle multiple gestures simultaneously.
- Bump to latest `rive_common`, v0.4.14.

## 0.13.18

- Bump to latest `rive_common`, v0.4.13. Resolves [issues building rive_common downstream](https://github.com/rive-app/rive-flutter/issues/354#issuecomment-2491004291).

## 0.13.17

- Expose `speedMultiplier` on the `RiveAnimation` and `Rive` widgets. With this you can adjust the playback speed of an animation or state machine. Thanks [tguerin](https://github.com/tguerin) for the contribution. See [423](https://github.com/rive-app/rive-flutter/pull/423)

## 0.13.16

- Avoid audio init on empty assets. See PR [431](https://github.com/rive-app/rive-flutter/pull/431).

## 0.13.15

- Fix audio crashing iOS
- Add new text resizing and layout features. Resolves [422](https://github.com/rive-app/rive-flutter/issues/422).

## 0.13.14

- Reduce audio polling and unneeded runtime calculations around audio. Resolves issue [411](https://github.com/rive-app/rive-flutter/issues/411)

## 0.13.13

- Update Android `minSdkVersion` from 16 to 19
- Update `kotlin_version` from '1.6.10' to '1.7.10'
- Specify the Android NDK version Rive should use by setting `rive.ndk.version` in `gradle.properties`. For example: `rive.ndk.version=26.3.11579264`. See issue [398](https://github.com/rive-app/rive-flutter/issues/398).
- Expand supported `web` package range to `web: ">=0.5.1 <2.0.0"`. Resolves issues [413](https://github.com/rive-app/rive-flutter/issues/413) and [415](https://github.com/rive-app/rive-flutter/issues/415).
- Fix iOS audio issue, see [416](https://github.com/rive-app/rive-flutter/issues/416)
- Various other fixes and improvements to support new Editor features

## 0.13.12

- Fix [410](https://github.com/rive-app/rive-flutter/issues/410) Rive not compatible with Flutter web.

## 0.13.11

- Add `applyWorkaroundToRiveOnOldAndroidVersions`. Experimental workaround when loading native libraries on Android 6 (see [this issue](https://github.com/rive-app/rive-flutter/issues/403)). The method should be called before using any Rive APIs.

## 0.13.10

- Fix [408](https://github.com/rive-app/rive-flutter/issues/408) and [409](https://github.com/rive-app/rive-flutter/issues/409), Rive never reaching a settled state when the widget is not visible (paint method not called).

## 0.13.9

- Preparation for data binding ([databinding](https://github.com/rive-app/rive-flutter/commit/6ceb7a544e7124d303259f7d032641e5b38f7fc1), [data binding data context](https://github.com/rive-app/rive-flutter/commit/6d002300a6f0fd19f6dacac58a499ccc903a214d), [databinding add boolean](https://github.com/rive-app/rive-flutter/commit/90b8c81f0e496502b70db4d550341f5acabbbea6)).
- Layout fixes and improvements ([animations for layouts](https://github.com/rive-app/rive-flutter/commit/8068e48eb2faa2a13eab1ba858b4e0737cf0265b), [layout UX fixes](https://github.com/rive-app/rive-flutter/commit/21bd3765ddc3ef8c3b1f0199f75eae21434cf52b)).
- Android example project [fix](https://github.com/rive-app/rive-flutter/commit/9951f912df4c6f0574f57d5a152cd36e6ad2d7e0).

## 0.13.8

- Add `key` property to `Rive` widget.
- Nested linear animations report events up to parent artboards. Previously, only nested state machines could report events so that listeners in parent artboards could listen for them.

## 0.13.7

- Add `getComponentWhereOrNull` on `Artboard`, to find a component that matches the given predicate. This can be used instead of `forEachComponent` as it allows exiting early.

## 0.13.6

- Add `getBoolInput(name, path)`, `getTriggerInput(name, path)`, and `getNumberInput(name, path)` on `Artboard` to set nested inputs (inputs on nested artboards), see [the documentation](https://rive.app/community/doc/state-machines/docxeznG7iiK#nested-inputs).

## 0.13.5

- Migrates to `dart:js_interop` and `package:web` APIs.
- DEPRECATED: `RiveFile.initializeText` - use `RiveFile.initialize` instead. This now initializes the Rive audio, text, and layout engine. Call `await RiveFile.initialize()` before doing `RiveFile.import`. `RiveFile.asset`, `RiveFile.network`, and `RiveFile.file` will call initialize automatically if it has not been initialized. Alternatively, you can also call `unawaited(RiveFile.initialize());` in the `main` method on app start to make the first graphic load faster.

## 0.13.4

- Fixed an issue with [TickerMode](https://api.flutter.dev/flutter/widgets/TickerMode-class.html) value not pausing a Rive graphic. Thanks to 'jaggernod' for the [contribution](https://github.com/rive-app/rive-flutter/pull/380).
- Bump rive_common to pick up the Privacy manifest for iOS & macOS runtimes

## 0.13.2

- DEPRECATED: `Extension` and `Type` enum on `FileAsset`. You can create a custom maintained version, see example: https://gist.github.com/HayesGordon/5d37d3fb26f54b2c231760c2c8685963
- BREAKING: Removal of previously deprecated methods `assetResolver` on `RiveFile.network` and class `NetworkAssetResolver`
- Add Audio out-of-band, with examples.
- Support for asset audio volume.
- Fixed an issue with audio decoder in web build.
- Adds `play()`/`pause()` and `isPlaying` to an `Artboard`. This completely stops the artboard from playing (including nested artboards) and stops/starts the animation ticker. Pausing an artboard can be used to reduce resources used for Rive graphics that aren't visible on screen.
- Adds `getBoolInput`, `getTriggerInput`, `getNumberInput`, and `triggerInput` on `StateMachineController` to easily retrieve state machine inputs and fire triggers. This can be used instead of `findInput` and `findSMI`, to easily retrieve an `SMIBool`, `SMINumber`, and `SMITrigger` to manipulate a Rive state machine.

## 0.13.1

- Fixed an issue causing crashes on 32 bit devices

## 0.13.0

- Adds support for Audio.
- Object Generator adds the ability to override built-in objects with custom objects.
- Fix [[355](https://github.com/rive-app/rive-flutter/issues/355)] to ensure the Rive render object is attached before handling pointer events.

## 0.12.4

- Adds `behavior` argument to `RiveAnimation` and `Rive`. An enum `RiveHitTestBehavior` specifies how to handle hit testing on an animation. Default is `RiveHitTestBehavior.opaque` - consuming all hit events for the artboard bounds.
- Collapsed nested artboards don't listen to pointer events anymore
- Constraints pointing to collapsed targets are not applied

## 0.12.3

- Support for Nested Inputs and Nested Events. See the docs on [Nested Artboards](https://rive.app/community/doc/nested-artboards/docL5SnBgUng).

## 0.12.2

- Fixes an issue when importing interpolators.
- Increase HTTP dependency range.

## 0.12.1

- Elastic easing.

## 0.12.0

- BREAKING: Changes to `assetLoader` in `RiveFile`. See the Rive docs on [Loading Assets](https://rive.app/community/doc/loading-assets/doct4wVHGPgC) for updated examples.

## 0.11.17

- Timeline based events with new example showing how to play audio when an event fires.
- More events examples: open url, star rating.

## 0.11.16

- Updates to text engine to support newer version of clang on Windows.

## 0.11.15

- New event system! Listen to events reported by a StateMachine via StateMachineController.addEventListener.
- Fixes an issue with animations not playing back correctly when a work area is defined.

## 0.11.14

- Refactor how hit testing is performed in `RiveAnimation` and `Rive` widgets. Pointer events (listeners) can now be enabled on the `Rive` widget by setting `enablePointerEvents` to `true` (default is false).
- Change in how animations advance when using `RiveAnimation` and `Rive` widgets. Now using `Ticker`, which will allow Rive animations to respect `timeDilation` and `TickerMode`. Resolves [187](https://github.com/rive-app/rive-flutter/issues/187), [254](https://github.com/rive-app/rive-flutter/issues/254), [307](https://github.com/rive-app/rive-flutter/issues/307), and [328](https://github.com/rive-app/rive-flutter/issues/328)
- Support for line spacing.

## 0.11.13

- Initializes Rive's text engine only when necessary when calling any of `RiveFile.asset`, `RiveFile.network`, or `RiveFile.file`.
- You'll need to manually call `RiveFile.initializeText` when calling `RiveFile.import` directly to use text features. You can optionally only call this if you know the file needs the text engine, or you can determine if it needs it by calling `RiveFile.needsTextRuntime`.

## 0.11.12

- Fixes a memory leak in the text engine.

## 0.11.11

- Fixes an issue with text clipping when baseline is aligned to origin.

## 0.11.10

- Fixes an issue with the origin on the TransformConstraint affecting non-text objects.

## 0.11.9

- Fix [335](https://github.com/rive-app/rive-flutter/issues/335) \_debugDisposed issue
- Fix issue showing text when the default font is not available at `assets/fonts/Inter-Regular.ttf` ([338](https://github.com/rive-app/rive-flutter/issues/338)). We will set first valid font we encounter in a rive file as default font instead.

## 0.11.8

- Fix text origin changing updating text offset.

## 0.11.7

- Fix for gradients on text.

## 0.11.6

- Follow path constraint.
- Expose `useArtboardSize` in `RiveAnimation` widget. Which is a boolean that determines whether to use the inherent size of the artboard, i.e. the absolute size defined by the artboard, or size the widget based on the available constraints only (sized by parent).
- Add `clipRect` to `RiveAnimation` and `Rive` widgets. Forces the artboard to clip with the provided Rect.
- Fixed `Rive` widget always applying a clip, regardless of `Artboard.clip` value (set in the Editor).
- Support for run targeting with text modifiers.
- Transform constraint can target text origin.

## 0.11.5

- Resolve assets, such as images and fonts, manually. This allows for swapping out image/font assets at runtime, instead of using the embedded versions. See `RiveFile` and `CallbackAssetLoader`.
- Update `http` package to v1.1.0
- Fix [[331](https://github.com/rive-app/rive-flutter/issues/331)] - external control on a Joystick not applied

Deprecated:

- `assetResolver` parameter on `RiveFile.network` and `RiveFile.import`. Use `assetLoader` instead - see `CallbackAssetLoader`.
- `NetworkAssetResolver`, use `CallbackAssetLoader` instead.

## 0.11.4

- Adds interpolation on states feature.

## 0.11.3

- Bumps rive_common to add Android namespace to support Gradle 8 (issue [312](https://github.com/rive-app/rive-flutter/issues/312)).

## 0.11.2

- Add parameter to specify headers on `RiveAnimation.network` widget, and `RiveFile.network`.

## 0.11.1

- Joysticks with custom handle sources.

## 0.11.0

- Joysticks!
- Bumping to latest rive_common with some changes to AABB math api.
- Bumping Dart SDK requirements.

## 0.10.4

- Support for Solos.

## 0.10.3

- Fixes animations with negative speed to play from the end with ping pong and one shot animations.
- Update runtime to consider speed on animation states when playing state machines.
- Fix edge case with spilled time, by clearing spilled time after an advance cycle.

## 0.10.2

- Performance improvement: No longer drawing components with an opacity of 0.
- Updated example, see "Skinning Demo".
- Support for negative speeds on linear animations when played back in state machines.
- Support for overriding speed on animation states.

## 0.10.1

- Fix [[277](https://github.com/rive-app/rive-flutter/issues/277)] and [[278](https://github.com/rive-app/rive-flutter/issues/278)] that resulted in `onInit` being called with each `setState` - thank you [xuelongqy](https://github.com/xuelongqy).

## 0.10.0

- Text support
- Initialise `RiveAnimation` directly: `RiveAnimation.direct(riveFile)`

## 0.9.1

- Support for Nested Inputs.
- Updated corner radius logic (matches new editor changes).

## 0.9.0

- Support for Listeners.
- Fixes for Flutter 3.0 warnings.
- Initial support for NestedStateMachine

## 0.8.4

- Mesh deform support for image assets, including bone binding and skin deformation.
- Fixed an issue with references to missing assets.
- Fixed some warnings.

## 0.8.1

- Support for raster assets!

## 0.7.33

- Fixes issue with nested artboard opacity not updating in sync with the artboard. ['#185](https://github.com/rive-app/rive-flutter/pull/185)

## 0.7.32

- Fixing issues reported by pub.dev ['#180](https://github.com/rive-app/rive-flutter/pull/180)

## 0.7.31

- API Improvements. [`#177`](https://github.com/rive-app/rive-flutter/pull/177)
- Option to frame origin, same as C++ runtime.
- RiveScene renderer and controller for making custom Rive vignettes of Rive content with multiple artboards, custom camera movement, etc.
- New StateMachineController.findSMI to find any StateMachineInput (fixes issue with findInput that cannot distinguish between Boolean and Trigger inputs).

## 0.7.30

Fix for setState being called while mounted in RiveAnimation. [`#172`](https://github.com/rive-app/rive-flutter/pull/172)

## 0.7.29

- Runtime support for Nested Artboards, a new Rive feature launching soon. [`#171`](https://github.com/rive-app/rive-flutter/pull/171)

## 0.7.28

- Ability to disable clipping on artboards. [`#161`](https://github.com/rive-app/rive-flutter/pull/161)

## 0.7.27

- Adds support for translation, scale, and rotation constraints.

## 0.7.26

- Adds support for distance constraints. [`#158`](https://github.com/rive-app/rive-flutter/pull/158)

## 0.7.25

- Fixes an issue with bones bound to paths which are also constrained via IK. [`#157`](https://github.com/rive-app/rive-flutter/pull/157)

## 0.7.24

- Support for distance constraints in Flutter. [`#156`](https://github.com/rive-app/rive-flutter/pull/156)

## 0.7.23

- Support for IK constraints in Flutter. [`#153`](https://github.com/rive-app/rive-flutter/pull/153)

## 0.7.22 - (2021-06-22)

- Stroke don't draw when their thickness is 0.

## 0.7.21 - (2021-06-21)

- Adds onStateChange callback to state machine controllers

## 0.7.20 - (2021-06-19)

- Quick start fixes in README.md

## 0.7.19 - (2021-06-18)

- BREAKING CHANGE: onInit callback now takes an artboard as a parameter
- Adds simple state machine example

## 0.7.18 - (2021-06-14)

- Adds ability to pass controllers into RiveAnimation widgets
- Adds autoplay option to SimpleAnimation controller
- Adds one-shot animation controller
- Updates examples

## 0.7.17 - (2021-06-11)

- Exposes antialiasing option in Rive and RiveAnimation widgets.

## 0.7.16 - (2021-06-11)

- Fixes broken build issue in 0.7.15

## 0.7.15 - (2021-06-10)

- Adds linear animation and state machine getters to RuntimeArtboard.
- RiveAnimation now takes lists of animation and state machine names and plays all of them.
- NOTE: this build is broken

## 0.7.14 - (2021-06-10)

- Fixed an issue with State Machine exit time and one shot animations.

## 0.7.13 - (2021-06-09)

- Fixed an issue with inputs not hooking up to 1D blend states at load time.

## 0.7.12 - (2021-06-02)

- Support for artboard instancing!
- Fixes an issue with 100% exit time not working on loops.

## 0.7.11 - (2021-05-28)

- Adds `RiveAnimation` high level widget.
- Fixes tests and add automated testing on push.
- Updates README.

## 0.7.10 - (2021-05-18)

- Transitions from Any state will correctly mix from the last active state to the incoming one.

## 0.7.9 - (2021-05-08)

- Better error reporting when loading files. Based on feedback from https://github.com/rive-app/rive-flutter/issues/96.
- Clamp between 0% and 100% when using an additive blend state.

## 0.7.8 - (2021-05-07)

- Blend states! Support for 1D and Additive blend states.

## 0.7.7 - (2021-05-04)

- Updates dependency versions

## 0.7.6 - (2021-05-04)

- Fixing an issue with StateMachine changes not being applied on the first frame after playing.

## 0.7.5 - (2021-04-30)

- Fixing an issue with StateMachine exitTime from states with animations that have a work area enabled.

## 0.7.4 - (2021-04-29)

- Fixing race condition that could occur when importing StateMachineInputs.

## 0.7.3 - (2021-04-19)

- Adding support for Rectangle corner radius properties and animation.
- Trigger inputs reset between state changes to avoid multi-firing state changes when a trigger is fired.

## 0.7.2 - (2021-04-12)

- Breaking change! StateMachineInput has been renamed to SMIInput to follow conventions in other runtimes and clearly disambiguate between core.StateMachineInput (the backing type in Rive's core system, which is not explicitly exposed to this runtime) and the input instances which should be used by controllers in the Flutter ecosystem.
- New examples showing use of number, boolean, and trigger inputs.

## 0.7.1 - (2021-04-06)

- Fixes an issue with hold keyframes not loading properly.

## 0.7.0 - (2021-03-31)

- Added support for exit time in the State Machine.
- Loading of Rive files has changed to better support NNBD. This is a breaking change. Rive file's must now be imported from binary data as follows: `final file = RiveFile.import(data);` Please see the examples for sample implementations.

## 0.7.0-nullsafety.0 - (2021-03-29)

- NNBD support.
- State Machine runtime support.
- New binary format 7.0 with improved flexibility which is not compatible with 6.0 files. The Rive editor will be able to export both format 6.0 and 7.0, but please note that 6.0 is now deprecated and all new improvements and bug fixes to the format will be done on 7.0.

## 0.6.8 - (2021-02-12)

- Adds support for Flutter's `getMinIntrinsicWidth` (max, height, etc.), e.g. for `IntrinsicWidth`
  and `IntrinsicHeight` usage.
- Renames `Rive.useIntrinsicSize` to `Rive.useArtboardSize` by deprecating the former. The
  motivation for this is avoiding ambiguity with Flutter's intrinsics contract.
- Fixes issue #28 where the last frame of a one-shot animation isn't displayed.

## 0.6.7 - (2021-01-23)

- Adds support for Rive.useIntrinsicSize to allow Rive widgets to be self sized by their artboard. Set useIntrinsicSize to false when you want the widget to try to occupy the entire space provided by the parent.

## 0.6.6+1 - (2021-01-18)

- Fixes a crashing issue introduced in 0.6.6.

## 0.6.6 - (2021-01-18)

- Adds getters for start/endTime and reset() in LinearAnimationInstance
- Fixes an issue with artboard background gradients when rendering with non-default origin values.
- Fixes an issue with trim paths across open paths.

## 0.6.5 - (2020-12-22)

- Fixing issue with older minor versions crashing when newer minor files included objects with unknown keys. The runtime can now read beyond those.
- Shapes and paths hidden in the editor will not show up at runtime.
- Runtime header now exposes Rive project id.

## 0.6.4 - (2020-12-11)

- Adding support for parametric polygon and star shapes.
- Fixes to trim paths that wrap around the entire shape.
- Expose mix value in SimpleAnimation, allows for mixing multiple animations together.

## 0.6.3 - (2020-11-17)

- Added support for parametric path origins.
- Fixes for rendering artboards with non-zero origin values.

## 0.6.2+3 - (2020-11-11)

- Added Artboard tests.
- Added animationByName(String) function to Artboard.

## 0.6.2+2 - (2020-11-11)

- Added RiveFile tests.
- Added artboardByName(String) function to RiveFile.

## 0.6.2+1 - (2020-11-06)

- Added default noop implementation to `onActivate`, `onDeactivate`, and `dispose`
  in `RiveAnimationController`, which removes the need for noop overrides in subclasses
  like `SimpleAnimation`.

## 0.6.2 - (2020-10-02)

- Exposed major and minor runtime version (issue #15) via riveVersion.
- Exposed major and minor version of loaded files via RiveFile().version.
- SimpleAnimation exposes the underlying LinearAnimationInstance.
- Export Loop enum such that it is available to users of the package.
- Fixed start point of LinearAnimationInstance when using a work area (custom start/end).

## 0.6.1 - (2020-09-30)

- Bumping all runtimes to 0.6.1 to match (no functional changes in the Flutter one).

## 0.6.0+1 - (2020-09-30)

- Fixing a mixing issue with double keyframes.

## 0.6.0 - (2020-09-28)

- Adding a ToC to files indicating included core properties and their backing field types so that they may be skipped by runtimes that do not understand those properties. This will allow newer minor version files to be read by older minor version runtimes.
- New clipping system allowing for recursive shapes to be included as sources by selecting a node for clipping.
- New draw order system using draw targets.

## 0.5.2 - (2020-08-28)

- Adding trim paths.

## 0.5.1 - (2020-08-26)

- Bumping version number to match the runtime file version (5.1).
- Adding support for bones.
- Adding support for bone binding (deformation).

## 0.0.7 - (2020-08-15)

- Adding support for clipping with Rive format version 5.

## 0.0.6 - (2020-08-12)

- Adding support for version 4 with first cut of bones.

## 0.0.5 - (2020-08-07)

- Updating format to only use unsigned integers to overcome a dart2js weakness with signed integers on the web.

## 0.0.4 - (2020-07-28)

- Fundamental changes to runtime format enabling smaller file sizes. Format bumps to version 3.0 as it breaks backwards compatibility.

## 0.0.3 - (2020-07-19)

- Support shorter string encoding. Format bumps to version 2.0 as it breaks backwards compatibility.

## 0.0.1+3 - (2020-07-09)

- Fixing up `flutter analyze` issues thanks to @creativecreatorormaybenot.

## 0.0.1+2 - (2020-07-08)

- Updating meta dependency to one that is compatible with Flutter 😶

## 0.0.1 - (2020-07-08)

- Loading Rive 2 files.
- Use a Rive widget to display them.
- Drive animations with SimpleAnimation or make your own from RiveAnimationController.
