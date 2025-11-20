//
//  Tabbarviewcontroller.swift
//  Maligaijamaan
//
//  Created by mano on 04/10/25.
//

import UIKit

// MARK: - Main Tab Bar Controller
class MainTabBarController: UITabBarController {
    
    private let gradientStart = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let gradientEnd =  UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let selectedColor = UIColor(red: 255/255, green: 112/255, blue: 67/255, alpha: 1.0)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyGradientToTabBar()
    }
    
    private func setupTabBar() {
        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = UIColor.white.withAlphaComponent(0.6)
//        tabBar.selectedItem?.badgeColor = UIColor.green
        tabBar.isTranslucent = false
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -2)
        tabBar.layer.shadowRadius = 8
        tabBar.layer.shadowOpacity = 0.1
    }
    
    private func applyGradientToTabBar() {
        // Remove any existing gradient layers
        tabBar.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = tabBar.bounds
        gradientLayer.colors = [gradientStart.cgColor, gradientEnd.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        
        tabBar.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupViewControllers() {
        // Home
        let homeVC = HomeViewController()
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )
        homeNav.navigationBar.isHidden = true
        
        // Cart
        let cartVC = CartViewController()
        let cartNav = UINavigationController(rootViewController: cartVC)
        cartNav.tabBarItem = UITabBarItem(
            title: "Cart",
            image: UIImage(systemName: "cart"),
            selectedImage: UIImage(systemName: "cart.fill")
        )
        
        // Wishlist
        let wishlistVC = WishlistViewController()
        let wishlistNav = UINavigationController(rootViewController: wishlistVC)
        wishlistNav.tabBarItem = UITabBarItem(
            title: "Wishlist",
            image: UIImage(systemName: "heart"),
            selectedImage: UIImage(systemName: "heart.fill")
        )
        
        // Profile
        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = UITabBarItem(
            title: "Profile",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
        
        viewControllers = [homeNav, cartNav, wishlistNav, profileNav]
    }
}
