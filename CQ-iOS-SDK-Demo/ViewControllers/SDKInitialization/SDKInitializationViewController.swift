//
//  SDKInitializationViewController.swift
//  CQ-iOS-SDK-Demo
//
//  Created by Sanket on 08/04/24.
//

import UIKit
import ClearQuoteSDK

final class SDKInitializationViewController: SDKDemoBaseViewController {

    @IBOutlet weak var ipSdkKey: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "SDK Initialization"
        
#if DEBUG
        ipSdkKey.text = "ef6b384f-00f5-4034-976b-7ace1fc38d99.cquat"
#endif
    }
    
    @IBAction private func onClickSaveBtn() {
        // Get SDK key
        let key = ipSdkKey.text?.trimmingCharacters(in: .whitespaces) ?? ""
        
        // Init sdk
        ClearQuote.shared.initSDK(
            baseVC: self,
            key: key,
            result: { isInitialized, code, message in
                // Success
                if (isInitialized) {
                    // Navigate to start inspection page
                    // ClearQuote.shared.enableErrorTracking()
                    // ClearQuote.shared.setUserForErrorTracking(
                    //     user: CQSDKUserDetails(
                    //         userId: "stany1",
                    //         username: "stanydsouza",
                    //         name: "Stany Dsouza"
                    //     )
                    // )
                    UIUtils.shared.navigateToHome(classRef: self)
                }
                
                // Failure
                else {
                    // Get labels
                    let t1 = "Is ClearQuote SDK Initialized: \(isInitialized)"
                    let t2 = "Message : \(message)"
                    let t3 = "Code : \(code)"
                    
                    // Open the dialog
                    UIUtils.shared.openInspectionResultDialog(
                        baseVC: self,
                        t1: t1,
                        t2: t2,
                        t3: t3
                    )
                }
            }
        )
    }
}
