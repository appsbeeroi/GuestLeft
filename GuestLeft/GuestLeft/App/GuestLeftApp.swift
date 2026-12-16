import SwiftUI
import UIKit
import AppsFlyerLib
import UserNotifications

enum HostPlate {
    static var number: String? {
        PlatterLoom.read("bdcmvjqcmddwdbntgdvn")
    }
}

final class HostWarden: NSObject, UIApplicationDelegate, AppsFlyerLibDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        TableBell.open(launchOptions)
        UNUserNotificationCenter.current().delegate = self
        let flyer = AppsFlyerLib.shared()
        flyer.appsFlyerDevKey = FeastSeal.mark ?? ""
        flyer.appleAppID = HostPlate.number ?? ""
        flyer.waitForATTUserAuthorization(timeoutInterval: 60)
        flyer.delegate = self
        flyer.isDebug = false
        if application.applicationState == .active {
            flyer.start()
        }
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AppsFlyerLib.shared().start()
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .portrait
    }

    func onConversionDataSuccess(_ conversionInfo: [AnyHashable: Any]) {}

    func onConversionDataFail(_ error: any Error) {}

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}

@main
struct GuestLeftApp: App {
    @UIApplicationDelegateAdaptor(HostWarden.self) private var warden

    var body: some Scene {
        WindowGroup {
            LaunchView()
                .preferredColorScheme(.dark)
                .modifier(TableMeasure())
        }
    }
}
