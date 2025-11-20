//
//  AppDelegate.swift
//  Maligaijamaan
//
//  Created by manoj on 02/08/24.
//

import UIKit
import AppTrackingTransparency
import AdSupport

@main
    class AppDelegate: UIResponder, UIApplicationDelegate {


   
        // In AppDelegate.swift - application didFinishLaunchingWithOptions
        func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
            
            // Request tracking permission after app launch
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.requestTrackingPermission()
            }
            
            return true
        }

        private func requestTrackingPermission() {
            if #available(iOS 14, *) {
                ATTrackingManager.requestTrackingAuthorization { status in
                    switch status {
                    case .authorized:
                        print("Tracking authorized")
                        // User granted permission
                    case .denied:
                        print("Tracking denied")
                        // User denied permission
                    case .notDetermined:
                        print("Tracking not determined")
                        // Permission not yet requested
                    case .restricted:
                        print("Tracking restricted")
                        // Permission restricted
                    @unknown default:
                        print("Unknown tracking status")
                    }
                }
            }
        }
        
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

