// 
// AppDelegate.swift
// CQ-iOS-SDK-Demo
//
// Created by Stany Dsouza on 16/05/26.
//

import UIKit
import BackgroundTasks
import ClearQuoteSDK
import IQKeyboardManagerSwift

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    private let syncTaskIdentifier = "com.clearquote.cq-sdk-demo.sync"

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Touch ClearQuote.shared before any XIB loads so SDK fonts
        // (e.g. Exo2-SemiBold used in StartInspectionViewController.xib) are registered.
        // ClearQuote manages its own keyboard toolbar only while its screens are visible.
        IQKeyboardManager.shared.enable = true
        ClearQuote.shared.isKeyboardManagerEnabled = false
        //ClearQuote.shared.locationUsage = .foregroundOnly
        #if DEBUG
        ClearQuote.shared.logsEnabled = true
        #else
        _ = ClearQuote.shared
        #endif
        registerBackgroundTasks()
        return true
    }

    // MARK: - UISceneSession Lifecycle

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

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        CQSDKConstants.backgroundCompletionHandler = completionHandler
    }
}

extension AppDelegate {
    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: syncTaskIdentifier, using: nil) { task in
            guard let processingTask = task as? BGProcessingTask else { return }
            self.handleSyncTask(task: processingTask)
        }
        scheduleSyncTask()
    }

    func scheduleSyncTask() {
        let request = BGProcessingTaskRequest(identifier: syncTaskIdentifier)
        request.requiresNetworkConnectivity = true
        request.requiresExternalPower = false
        request.earliestBeginDate = Date(timeIntervalSinceNow: 2 * 60)

        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            //
        }
    }

    func handleSyncTask(task: BGProcessingTask) {
        scheduleSyncTask()

        ClearQuote.shared.startReachabilityNotifier { [weak task] success in
            task?.setTaskCompleted(success: success)
            ClearQuote.shared.stopReachabilityNotifier()
        }

        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
    }
}
