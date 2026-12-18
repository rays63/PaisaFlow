import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // A statement shared into the app has to reach Dart, which only
    // exists once the engine does.
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "PaisaFlowSharedStatements")
    {
      SharedStatementsBridge.shared.attach(messenger: registrar.messenger())
    }
  }
}
