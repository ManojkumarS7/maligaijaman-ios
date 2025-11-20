//
//  ReferFriendViewController.swift
//  Maligaijamaan
//
//  Created by mano on 02/07/25.
//

import UIKit
import Foundation

class ReferFriendViewController: UIViewController {
    
    // MARK: - Properties
    private var selectedTabIndex = 3 // Profile tab selected by default
    private var referralCode = ""
    private var isLoading = true
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    // Main referral container
    private let referralContainerView = UIView()
    private let referralImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let referralCodeContainer = UIView()
    private let referralCodeLabel = UILabel()
    private let copyButton = UIButton(type: .system)
    private let shareButton = UIButton(type: .system)
    
    // How it works container
    private let howItWorksContainerView = UIView()
    private let howItWorksTitleLabel = UILabel()
    private let stepsStackView = UIStackView()
    
    private let tabBar = UITabBar()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        loadReferralCode()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = UIColor.white
        title = "Refer Friend"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
//        setupNavigationBar()
        setupScrollView()
        setupLoadingIndicator()
        setupReferralContainer()
        setupHowItWorksContainer()
//        setupTabBar()
    }
    
    private func setupNavigationBar() {
        title = "Refer a Friend"
        
        // Create custom navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.black,
            .font: UIFont.boldSystemFont(ofSize: 24)
        ]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        // Back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .black
    }
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }
    
    private func setupLoadingIndicator() {
        loadingIndicator.color = UIColor(red: 1.0, green: 0.77, blue: 0.19, alpha: 1.0)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
    }
    
    private func setupReferralContainer() {
        referralContainerView.backgroundColor = .white
        referralContainerView.layer.cornerRadius = 10
        referralContainerView.layer.shadowColor = UIColor.gray.cgColor
        referralContainerView.layer.shadowOpacity = 0.2
        referralContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        referralContainerView.layer.shadowRadius = 5
        referralContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Referral image
        referralImageView.image = UIImage(systemName: "gift.circle.fill")
        referralImageView.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        referralImageView.contentMode = .scaleAspectFit
        referralImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Title
        titleLabel.text = "Invite Friends & Earn Rewards"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 22)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Description
        descriptionLabel.text = "Share your referral code with friends. When they sign up, both of you will get ₹50 off on your next purchase!"
        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textAlignment = .center
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Referral code container
        referralCodeContainer.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        referralCodeContainer.layer.cornerRadius = 8
        referralCodeContainer.layer.borderWidth = 1
        referralCodeContainer.layer.borderColor = UIColor.systemGray4.cgColor
        referralCodeContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Referral code label
        referralCodeLabel.font = UIFont.boldSystemFont(ofSize: 20)
        referralCodeLabel.textColor = .black
        referralCodeLabel.textAlignment = .center
        referralCodeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Copy button
        copyButton.setImage(UIImage(systemName: "doc.on.doc"), for: .normal)
        copyButton.tintColor = UIColor(red: 1.0, green: 0.77, blue: 0.19, alpha: 1.0)
        copyButton.addTarget(self, action: #selector(copyReferralCodeTapped), for: .touchUpInside)
        copyButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Share button
        shareButton.setTitle("Share Now", for: .normal)
        shareButton.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        shareButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        shareButton.setTitleColor(.black, for: .normal)
        shareButton.tintColor = .black
        shareButton.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        shareButton.layer.cornerRadius = 30
        shareButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
        shareButton.addTarget(self, action: #selector(shareReferralCodeTapped), for: .touchUpInside)
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(referralContainerView)
        referralContainerView.addSubview(referralImageView)
        referralContainerView.addSubview(titleLabel)
        referralContainerView.addSubview(descriptionLabel)
        referralContainerView.addSubview(referralCodeContainer)
        referralCodeContainer.addSubview(referralCodeLabel)
        referralCodeContainer.addSubview(copyButton)
        referralContainerView.addSubview(shareButton)
    }
    
    private func setupHowItWorksContainer() {
        howItWorksContainerView.backgroundColor = .white
        howItWorksContainerView.layer.cornerRadius = 10
        howItWorksContainerView.layer.shadowColor = UIColor.gray.cgColor
        howItWorksContainerView.layer.shadowOpacity = 0.2
        howItWorksContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        howItWorksContainerView.layer.shadowRadius = 5
        howItWorksContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        howItWorksTitleLabel.text = "How it works"
        howItWorksTitleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        howItWorksTitleLabel.textColor = .black
        howItWorksTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        stepsStackView.axis = .vertical
        stepsStackView.spacing = 15
        stepsStackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Create steps
        let step1 = createReferralStep(
            number: "1",
            title: "Share your code",
            description: "Send your unique referral code to friends via WhatsApp, SMS, email, etc."
        )
        
        let step2 = createReferralStep(
            number: "2",
            title: "Friend signs up",
            description: "They enter your code during registration"
        )
        
        let step3 = createReferralStep(
            number: "3",
            title: "Both get rewarded",
            description: "You both receive ₹50 off your next order"
        )
        
        stepsStackView.addArrangedSubview(step1)
        stepsStackView.addArrangedSubview(step2)
        stepsStackView.addArrangedSubview(step3)
        
        contentView.addSubview(howItWorksContainerView)
        howItWorksContainerView.addSubview(howItWorksTitleLabel)
        howItWorksContainerView.addSubview(stepsStackView)
    }
    
    private func createReferralStep(number: String, title: String, description: String) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Number circle
        let numberContainer = UIView()
        numberContainer.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        numberContainer.layer.cornerRadius = 15
        numberContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let numberLabel = UILabel()
        numberLabel.text = number
        numberLabel.font = UIFont.boldSystemFont(ofSize: 14)
        numberLabel.textColor = .black
        numberLabel.textAlignment = .center
        numberLabel.translatesAutoresizingMaskIntoConstraints = false
        
        numberContainer.addSubview(numberLabel)
        
        // Text container
        let textContainer = UIView()
        textContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        textContainer.addSubview(titleLabel)
        textContainer.addSubview(descriptionLabel)
        
        containerView.addSubview(numberContainer)
        containerView.addSubview(textContainer)
        
        NSLayoutConstraint.activate([
            // Number container
            numberContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            numberContainer.topAnchor.constraint(equalTo: containerView.topAnchor),
            numberContainer.widthAnchor.constraint(equalToConstant: 30),
            numberContainer.heightAnchor.constraint(equalToConstant: 30),
            
            // Number label
            numberLabel.centerXAnchor.constraint(equalTo: numberContainer.centerXAnchor),
            numberLabel.centerYAnchor.constraint(equalTo: numberContainer.centerYAnchor),
            
            // Text container
            textContainer.leadingAnchor.constraint(equalTo: numberContainer.trailingAnchor, constant: 15),
            textContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            textContainer.topAnchor.constraint(equalTo: containerView.topAnchor),
            textContainer.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            // Title label
            titleLabel.topAnchor.constraint(equalTo: textContainer.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: textContainer.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: textContainer.trailingAnchor),
            
            // Description label
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            descriptionLabel.leadingAnchor.constraint(equalTo: textContainer.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: textContainer.trailingAnchor),
            descriptionLabel.bottomAnchor.constraint(equalTo: textContainer.bottomAnchor)
        ])
        
        return containerView
    }
    
//    private func setupTabBar() {
//        tabBar.backgroundColor = .white
//        tabBar.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
//        tabBar.unselectedItemTintColor = .systemGray
//        tabBar.delegate = self
//        tabBar.translatesAutoresizingMaskIntoConstraints = false
//        
//        let homeItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0)
//        let cartItem = UITabBarItem(title: "Cart", image: UIImage(systemName: "cart"), tag: 1)
//        let wishlistItem = UITabBarItem(title: "Wishlist", image: UIImage(systemName: "heart"), tag: 2)
//        let profileItem = UITabBarItem(title: "Profile", image: UIImage(systemName: "person"), tag: 3)
//        
//        tabBar.items = [homeItem, cartItem, wishlistItem, profileItem]
//        tabBar.selectedItem = profileItem
//        
//        view.addSubview(tabBar)
//    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: tabBar.topAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Referral container
            referralContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            referralContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            referralContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Referral image
            referralImageView.topAnchor.constraint(equalTo: referralContainerView.topAnchor, constant: 40),
            referralImageView.centerXAnchor.constraint(equalTo: referralContainerView.centerXAnchor),
            referralImageView.widthAnchor.constraint(equalToConstant: 150),
            referralImageView.heightAnchor.constraint(equalToConstant: 150),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: referralImageView.bottomAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: referralContainerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: referralContainerView.trailingAnchor, constant: -20),
            
            // Description
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 15),
            descriptionLabel.leadingAnchor.constraint(equalTo: referralContainerView.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: referralContainerView.trailingAnchor, constant: -20),
            
            // Referral code container
            referralCodeContainer.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 30),
            referralCodeContainer.leadingAnchor.constraint(equalTo: referralContainerView.leadingAnchor, constant: 20),
            referralCodeContainer.trailingAnchor.constraint(equalTo: referralContainerView.trailingAnchor, constant: -20),
            referralCodeContainer.heightAnchor.constraint(equalToConstant: 60),
            
            // Referral code label
            referralCodeLabel.leadingAnchor.constraint(equalTo: referralCodeContainer.leadingAnchor, constant: 25),
            referralCodeLabel.centerYAnchor.constraint(equalTo: referralCodeContainer.centerYAnchor),
            referralCodeLabel.trailingAnchor.constraint(equalTo: copyButton.leadingAnchor, constant: -10),
            
            // Copy button
            copyButton.trailingAnchor.constraint(equalTo: referralCodeContainer.trailingAnchor, constant: -15),
            copyButton.centerYAnchor.constraint(equalTo: referralCodeContainer.centerYAnchor),
            copyButton.widthAnchor.constraint(equalToConstant: 44),
            copyButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Share button
            shareButton.topAnchor.constraint(equalTo: referralCodeContainer.bottomAnchor, constant: 30),
            shareButton.centerXAnchor.constraint(equalTo: referralContainerView.centerXAnchor),
            shareButton.widthAnchor.constraint(equalToConstant: 200),
            shareButton.heightAnchor.constraint(equalToConstant: 50),
            shareButton.bottomAnchor.constraint(equalTo: referralContainerView.bottomAnchor, constant: -40),
            
            // How it works container
            howItWorksContainerView.topAnchor.constraint(equalTo: referralContainerView.bottomAnchor, constant: 20),
            howItWorksContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            howItWorksContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            howItWorksContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
            
            // How it works title
            howItWorksTitleLabel.topAnchor.constraint(equalTo: howItWorksContainerView.topAnchor, constant: 20),
            howItWorksTitleLabel.leadingAnchor.constraint(equalTo: howItWorksContainerView.leadingAnchor, constant: 20),
            howItWorksTitleLabel.trailingAnchor.constraint(equalTo: howItWorksContainerView.trailingAnchor, constant: -20),
            
            // Steps stack view
            stepsStackView.topAnchor.constraint(equalTo: howItWorksTitleLabel.bottomAnchor, constant: 15),
            stepsStackView.leadingAnchor.constraint(equalTo: howItWorksContainerView.leadingAnchor, constant: 20),
            stepsStackView.trailingAnchor.constraint(equalTo: howItWorksContainerView.trailingAnchor, constant: -20),
            stepsStackView.bottomAnchor.constraint(equalTo: howItWorksContainerView.bottomAnchor, constant: -20),
            
            // Tab bar
            tabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func copyReferralCodeTapped() {
        UIPasteboard.general.string = referralCode
        showAlert(message: "Referral code copied to clipboard!", isSuccess: true)
    }
    
    @objc private func shareReferralCodeTapped() {
        let shareText = "Join Maligaijamaan with my referral code: \(referralCode) and get special discounts on your first order! Download the app now: https://play.google.com/store/apps/details?id=com.maligaijamaan.app"
        
        let activityViewController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        // For iPad
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = shareButton
            popover.sourceRect = shareButton.bounds
        }
        
        present(activityViewController, animated: true)
    }
    
    // MARK: - Helper Methods
    private func loadReferralCode() {
        isLoading = true
        updateLoadingState()
        
        DispatchQueue.global().async {
            // Simulate loading delay
            Thread.sleep(forTimeInterval: 1.0)
            
            DispatchQueue.main.async {
                self.generateReferralCode()
            }
        }
    }
    
    private func generateReferralCode() {
        // Check if user is logged in
        guard let userId = UserDefaults.standard.string(forKey: "userId") else {
            referralCode = "Please login to get your referral code"
            isLoading = false
            updateLoadingState()
            return
        }
        
        // Generate referral code based on user ID
        let paddedUserId = String(format: "%04d", Int(userId) ?? 0)
        referralCode = "MJ\(paddedUserId)"
        
        isLoading = false
        updateLoadingState()
        updateReferralCodeDisplay()
    }
    
    private func updateLoadingState() {
        if isLoading {
            loadingIndicator.startAnimating()
            scrollView.isHidden = true
        } else {
            loadingIndicator.stopAnimating()
            scrollView.isHidden = false
        }
    }
    
    private func updateReferralCodeDisplay() {
        referralCodeLabel.text = referralCode
        
        // Enable/disable buttons based on whether user has valid referral code
        let hasValidCode = !referralCode.contains("Please login") && !referralCode.contains("Error")
        copyButton.isEnabled = hasValidCode
        shareButton.isEnabled = hasValidCode
        
        if !hasValidCode {
            copyButton.alpha = 0.5
            shareButton.alpha = 0.5
        } else {
            copyButton.alpha = 1.0
            shareButton.alpha = 1.0
        }
    }
    
    private func showAlert(message: String, isSuccess: Bool = false) {
        let alert = UIAlertController(
            title: isSuccess ? "Success" : "Info",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITabBarDelegate
extension ReferFriendViewController: UITabBarDelegate {
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        guard item.tag != selectedTabIndex else { return }
        
        selectedTabIndex = item.tag
        
        // Handle navigation based on selected tab
        switch item.tag {
        case 0: // Home
            navigateToMainScreen(initialIndex: 0, removeFromStack: true)
        case 1: // Cart
            navigateToMainScreen(initialIndex: 1, removeFromStack: false)
        case 2: // Wishlist
            navigateToMainScreen(initialIndex: 2, removeFromStack: false)
        case 3: // Profile
            navigationController?.popViewController(animated: true)
        default:
            break
        }
    }
    
    private func navigateToMainScreen(initialIndex: Int, removeFromStack: Bool) {
        // This would navigate to your main screen controller
        // Implementation depends on your app's navigation structure
        if removeFromStack {
            navigationController?.popToRootViewController(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}
