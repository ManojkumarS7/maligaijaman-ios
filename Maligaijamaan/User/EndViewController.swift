//
//  Untitled.swift
//  Maligaijamaan
//
//  Created by mano on 25/09/24.
//

import UIKit

class EndViewController : UIViewController {
    
    
    @IBAction func backToHomeButtonTapped(_ sender: Any) {
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            
         
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let launchViewController = storyboard.instantiateViewController(withIdentifier: "HomeViewController") as? HomeViewController {
                
            
                window.rootViewController = UINavigationController(rootViewController: launchViewController)
                window.makeKeyAndVisible()
            }
        }
        
    }
    
    
}
