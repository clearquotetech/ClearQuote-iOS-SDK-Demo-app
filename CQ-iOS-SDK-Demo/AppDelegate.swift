// 
// AppDelegate.swift
// CQ-iOS-SDK-Demo
//
// Created by Stany Dsouza on 16/05/26.
//

import UIKit
import ClearQuoteSDK
import IQKeyboardManagerSwift

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Touch ClearQuote.shared before the storyboard loads so SDK fonts
        // (e.g. Exo2-SemiBold used in Main.storyboard) are registered.
        
        IQKeyboardManager.shared.enable = true
        ClearQuote.shared.isKeyboardManagerEnabled = false
        //ClearQuote.shared.locationUsage = .foregroundOnly
        #if DEBUG
        ClearQuote.shared.logsEnabled = true
        #endif
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
}
