import Flutter
import UIKit

/// Statements shared into Paisa Flow from another app.
///
/// iOS hands a shared file over as a URL the app may only read for a
/// moment, and on a cold start it arrives before Dart is up to be told.
/// So the file is copied straight away into a folder only this app can
/// open, and the copy is what Dart is given. The copy is thrown away once
/// the import is settled.
final class SharedStatementsBridge {
  static let shared = SharedStatementsBridge()

  /// The only things the importer can read.
  private static let extensions: Set<String> = ["pdf", "xls", "xlsx", "csv", "tsv"]

  /// Where the copies live, inside the app's own temporary folder.
  private static let folder = "shared_statements"

  private var channel: FlutterMethodChannel?

  /// Files waiting for Dart to come and get them.
  private var waiting: [[String: String]] = []

  private init() {}

  /// Hooks Dart up, once the engine is running.
  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "paisaflow/shared", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self?.waiting ?? [])
      self?.waiting = []
    }
    self.channel = channel
    sweep()
  }

  /// Takes on everything the share sheet handed over.
  func take(_ urls: [URL]) {
    let files = urls.compactMap(copy)
    guard !files.isEmpty else { return }
    // Park them and say so. Dart comes and gets them, so it is never told
    // about files at a moment when it isn't listening — which on a cold
    // start, where the share is what opened the app, it isn't.
    waiting.append(contentsOf: files)
    channel?.invokeMethod("pull", arguments: nil)
  }

  private func copy(_ url: URL) -> [String: String]? {
    let name = url.lastPathComponent
    guard Self.extensions.contains(url.pathExtension.lowercased()) else { return nil }
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent(Self.folder)
    // Its own file, so two shares of "statement.pdf" don't collide.
    let copy = folder
      .appendingPathComponent("\(Int(Date().timeIntervalSince1970 * 1000))-\(name)")
    // An in-place share only lets us read for as long as we hold on.
    let scoped = url.startAccessingSecurityScopedResource()
    defer { if scoped { url.stopAccessingSecurityScopedResource() } }
    do {
      try manager.createDirectory(at: folder, withIntermediateDirectories: true)
      if manager.fileExists(atPath: copy.path) {
        try manager.removeItem(at: copy)
      }
      try manager.copyItem(at: url, to: copy)
    } catch {
      return nil
    }
    // A file the system put in Documents/Inbox for us is ours to tidy;
    // leaving it there would show it in the Files app.
    if url.path.contains("/Inbox/") {
      try? manager.removeItem(at: url)
    }
    return ["name": name, "path": copy.path]
  }

  /// Throws away any copy left behind by a share that never finished —
  /// one the app was killed in the middle of, say. Settling a share is a
  /// matter of minutes, so nothing has any business still being here.
  private func sweep() {
    let manager = FileManager.default
    let folder = manager.temporaryDirectory.appendingPathComponent(Self.folder)
    let stale = Date().addingTimeInterval(-60 * 60)
    let contents = try? manager.contentsOfDirectory(
      at: folder, includingPropertiesForKeys: [.contentModificationDateKey])
    for file in contents ?? [] {
      let modified = try? file.resourceValues(forKeys: [.contentModificationDateKey])
        .contentModificationDate
      if let modified = modified, modified < stale {
        try? manager.removeItem(at: file)
      }
    }
  }
}

class SceneDelegate: FlutterSceneDelegate {
  /// A cold start: the share is what opened the app.
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    SharedStatementsBridge.shared.take(connectionOptions.urlContexts.map(\.url))
  }

  /// A share while the app was already running.
  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    SharedStatementsBridge.shared.take(URLContexts.map(\.url))
  }
}
