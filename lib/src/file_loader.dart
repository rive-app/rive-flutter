import 'package:rive/rive.dart' as rive;
import 'package:rive/src/errors.dart';

/// {@template FileLoader}
/// A class that loads a Rive file from an asset, URL, or file.
///
/// To be used with [RiveWidgetBuilder].
///
/// - The [riveFactory] parameter is the Rive factory to use to decode the Rive
/// file, and determines the desired renderer to use.
///
/// This class caches the loaded file, and returns the same file instance
/// for subsequent calls to [file].
/// {@endtemplate}
class FileLoader {
  final rive.Factory riveFactory;
  final rive.File? _providedFile;
  final String? _asset;
  final String? _url;
  Future<rive.File>? _load;
  rive.File? _loadedFile;
  int _disposeCount = 0;

  /// {@macro FileLoader}
  /// - The [asset] parameter is the asset to load the Rive file from.
  /// - The [package] parameter is the name of the package that contains
  ///   [asset], for Rive files bundled with a dependency. The file is then
  ///   loaded from `packages/<package>/<asset>`, like `Image.asset`.
  FileLoader.fromAsset(
    String asset, {
    required this.riveFactory,
    String? package,
  })  : _asset = package == null ? asset : 'packages/$package/$asset',
        _providedFile = null,
        _url = null;

  /// {@macro FileLoader}
  /// - The [url] parameter is the URL to load the Rive file from.
  FileLoader.fromUrl(String url, {required this.riveFactory})
      : _url = url,
        _providedFile = null,
        _asset = null;

  /// {@macro FileLoader}
  /// - The [file] parameter is the file to load the Rive file from.
  FileLoader.fromFile(rive.File file, {required this.riveFactory})
      : _providedFile = file,
        _asset = null,
        _url = null;

  /// Loads the file, or returns the one already loaded.
  ///
  /// Throws a [RiveFileLoaderException] if loading fails, or if [dispose] runs
  /// before the load finishes.
  Future<rive.File> file() async {
    if (_providedFile != null) {
      _loadedFile = _providedFile;
      return _providedFile;
    }

    // One shared load: concurrent callers get the same file or the same error.
    return _load ??= _loadFile();
  }

  Future<rive.File> _loadFile() async {
    final disposeCount = _disposeCount;
    try {
      rive.File? file;

      if (_asset != null) {
        try {
          file = await rive.File.asset(_asset, riveFactory: riveFactory);
        } catch (e) {
          // Handle the case where the asset doesn't exist or has empty data
          throw RiveFileLoaderException(
              'Failed to load Rive file from asset: $_asset. Error: $e');
        }
        if (file == null) {
          throw RiveFileLoaderException(
              'Failed to decode Rive file from asset: $_asset');
        }
      } else if (_url != null) {
        try {
          file = await rive.File.url(_url, riveFactory: riveFactory);
        } catch (e) {
          // Handle the case where the URL fails to load
          throw RiveFileLoaderException(
              'Failed to load Rive file from URL: $_url. Error: $e');
        }
        if (file == null) {
          throw RiveFileLoaderException(
              'Failed to decode Rive file from URL: $_url');
        }
      } else {
        throw RiveFileLoaderException(
            'No asset, URL, or file provided to RiveFileLoader');
      }

      // dispose() ran while the file was loading: nothing owns it anymore.
      if (_disposeCount != disposeCount) {
        file.dispose();
        throw RiveFileLoaderException(
            'FileLoader was disposed before the Rive file finished loading');
      }

      _loadedFile = file;
      return file;
    } on RiveFileLoaderException {
      rethrow;
    } on Exception catch (e) {
      throw RiveFileLoaderException('Unexpected error loading Rive file: $e');
    }
  }

  /// Returns the file synchronously if it's already available.
  ///
  /// This will return the file immediately if:
  /// - The FileLoader was created with [FileLoader.fromFile]
  /// - The file has been loaded via [FileLoader.file] and is cached
  ///
  /// Returns `null` if the file is not yet available.
  rive.File? get fileSync => _providedFile ?? _loadedFile;

  /// Returns whether the file is currently available synchronously.
  bool get isFileAvailable => fileSync != null;

  void dispose() {
    _disposeCount++;
    _providedFile?.dispose();
    _loadedFile?.dispose();
    _loadedFile = null;
    _load = null;
  }
}
