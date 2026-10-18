import Flutter
import UIKit
import GoogleMaps
import FirebaseAuth

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    application.registerForRemoteNotifications()
    GMSServices.provideAPIKey("AIzaSyCPiRgYO62XXxcOgx1CXYJEhNfY31KRkeQ")
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Firebase Phone Auth verifies the app through a silent APNs push. With the
  // UIScene lifecycle Firebase's automatic swizzling can miss these callbacks,
  // so forward them to FirebaseAuth explicitly.
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    Auth.auth().setAPNSToken(deviceToken, type: .unknown)
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    if Auth.auth().canHandleNotification(userInfo) {
      completionHandler(.noData)
      return
    }
    super.application(
      application,
      didReceiveRemoteNotification: userInfo,
      fetchCompletionHandler: completionHandler
    )
  }

  // FlutterAppDelegate only answers "yes" to this selector when a plugin
  // handles it, so Firebase Auth's probe ("is the delegate forwarding remote
  // notifications?") never reached our override. Answer explicitly.
  override func responds(to aSelector: Selector!) -> Bool {
    if aSelector == #selector(UIApplicationDelegate.application(_:didReceiveRemoteNotification:fetchCompletionHandler:)) {
      return true
    }
    return super.responds(to: aSelector)
  }


  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
