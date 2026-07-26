import UIKit
import Flutter
import FirebaseCore
import FirebaseMessaging
import UserNotifications

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Configure Firebase
    FirebaseApp.configure()
    
    // Configure Flutter
    GeneratedPluginRegistrant.register(with: self)
    
    // Setup push notifications
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    
    application.registerForRemoteNotifications()
    
    // Setup method channel for native features
    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "com.fintrack/platform",
      binaryMessenger: controller.binaryMessenger
    )
    
    channel.setMethodCallHandler { [weak self] (call, result) in
      switch call.method {
      case "getDeviceInfo":
        let deviceInfo: [String: Any] = [
          "model": UIDevice.current.model,
          "systemName": UIDevice.current.systemName,
          "systemVersion": UIDevice.current.systemVersion,
          "name": UIDevice.current.name,
          "identifierForVendor": UIDevice.current.identifierForVendor?.uuidString ?? ""
        ]
        result(deviceInfo)
        
      case "isNotificationListenerEnabled":
        // iOS doesn't allow reading other apps' notifications
        result(false)
        
      case "requestNotificationListenerPermission":
        // iOS doesn't allow this
        result(FlutterError(
          code: "UNSUPPORTED",
          message: "iOS does not support reading notifications from other apps",
          details: nil
        ))
        
      case "openSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        result(nil)
        
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // Handle push notification registration
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
    print("APNs token: \(token)")
    
    // Pass token to Firebase Messaging
    Messaging.messaging().apnsToken = deviceToken
    
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }
  
  // Handle notification in foreground
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.alert, .badge, .sound])
  }
  
  // Handle notification tap
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let userInfo = response.notification.request.content.userInfo
    handleNotificationTap(userInfo: userInfo)
    completionHandler()
  }
  
  private func handleNotificationTap(userInfo: [AnyHashable: Any]) {
    // Handle notification tap and navigate to appropriate screen
    if let transactionId = userInfo["transaction_id"] as? String {
      // Navigate to transaction detail
      print("Navigate to transaction: \(transactionId)")
    }
  }
}
