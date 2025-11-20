//
//  VendorProfileViewController.swift
//  Maligaijamaan
//
//  Created by mano on 01/07/25.
//

//import UIKit
//import Security
//
//// MARK: - Models
//struct VendorProfile {
//    let username: String
//    let email: String
//    let phone: String
//    
//    init(username: String, email: String, phone: String = "") {
//        self.username = username
//        self.email = email
//        self.phone = phone
//    }
//    
//    init?(json: [String: Any]) {
//        guard let username = json["name"] as? String ?? json["username"] as? String,
//              let email = json["username"] as? String ?? json["email"] as? String else {
//            return nil
//        }
//        
//        self.username = username
//        self.email = email
//        self.phone = json["phone"] as? String ?? ""
//    }
//}
//
//// MARK: - Secure Storage Helper
//class SecureStorage {
//    static let shared = SecureStorage()
//    private init() {}
//    
//    func save(key: String, value: String) {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecValueData as String: value.data(using: .utf8)!
//        ]
//        
//        SecItemDelete(query as CFDictionary)
//        SecItemAdd(query as CFDictionary, nil)
//    }
//    
//    func read(key: String) -> String? {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword,
//            kSecAttrAccount as String: key,
//            kSecReturnData as String: kCFBooleanTrue!,
//            kSecMatchLimit as String: kSecMatchLimitOne
//        ]
//        
//        var dataTypeRef: AnyObject?
//        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
//        
//        if status == errSecSuccess, let data = dataTypeRef as? Data {
//            return String(data: data, encoding: .utf8)
//        }
//        return nil
//    }
//    
//    func deleteAll() {
//        let query: [String: Any] = [
//            kSecClass as String: kSecClassGenericPassword
//        ]
//        
//        SecItemDelete(query as CFDictionary)
//    }
//}
//
//// MARK: - View Controller
//class VendorProfileViewController: UIViewController {
//    
//    // MARK: - Properties
//    private let storage = SecureStorage.shared
//    private var isLoggedIn = false
//    private var isLoading = true
//    private var vendorProfile: VendorProfile?
//    
//    // MARK: - UI Components
//    private let scrollView: UIScrollView = {
//        let sv = UIScrollView()
//        sv.translatesAutoresizingMaskIntoConstraints = false
//        return sv
//    }()
//    
//    private let contentView: UIView = {
//        let view = UIView()
//        view.translatesAutoresizingMaskIntoConstraints = false
//        return view
//    }()
//    
//    private let loadingIndicator: UIActivityIndicatorView = {
//        let indicator = UIActivityIndicatorView(style: .large)
//        indicator.translatesAutoresizingMaskIntoConstraints = false
//        indicator.hidesWhenStopped = true
//        return indicator
//    }()
//    
//    private let profileHeaderView: UIView = {
//        let view = UIView()
//        view.translatesAutoresizingMaskIntoConstraints = false
//        view.backgroundColor = UIColor.white // #FFC530
//        return view
//    }()
//    
//    private let profileContainerView: UIView = {
//        let view = UIView()
//        view.translatesAutoresizingMaskIntoConstraints = false
//        view.backgroundColor = .white
//        view.layer.cornerRadius = 10
//        view.layer.shadowColor = UIColor.gray.cgColor
//        view.layer.shadowOpacity = 0.2
//        view.layer.shadowOffset = CGSize(width: 0, height: 1)
//        view.layer.shadowRadius = 5
//        return view
//    }()
//    
//    private let profileImageView: UIView = {
//        let view = UIView()
//        view.translatesAutoresizingMaskIntoConstraints = false
//        view.backgroundColor = .white
//        view.layer.cornerRadius = 30
//        view.layer.borderWidth = 2
//        view.layer.borderColor = UIColor.black.cgColor
//        return view
//    }()
//    
//    private let profileInitialLabel: UILabel = {
//        let label = UILabel()
//        label.translatesAutoresizingMaskIntoConstraints = false
//        label.font = UIFont.boldSystemFont(ofSize: 32)
//        label.textAlignment = .center
//        return label
//    }()
//    
//    private let usernameLabel: UILabel = {
//        let label = UILabel()
//        label.translatesAutoresizingMaskIntoConstraints = false
//        label.font = UIFont.boldSystemFont(ofSize: 20)
//        return label
//    }()
//    
//    private let phoneLabel: UILabel = {
//        let label = UILabel()
//        label.translatesAutoresizingMaskIntoConstraints = false
//        label.font = UIFont.systemFont(ofSize: 16)
//        return label
//    }()
//    
//    private let emailLabel: UILabel = {
//        let label = UILabel()
//        label.translatesAutoresizingMaskIntoConstraints = false
//        label.font = UIFont.systemFont(ofSize: 16)
//        return label
//    }()
//    
//    private let shopInfoButton = createMenuButton(title: "Shop information")
//    private let aboutButton = createMenuButton(title: "About")
//    private let logoutButton = createMenuButton(title: "Logout", color: UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0))
//    
//    private static func createMenuButton(title: String, color: UIColor = .black) -> UIButton {
//        let button = UIButton()
//        button.translatesAutoresizingMaskIntoConstraints = false
//        button.setTitle(title, for: .normal)
//        button.setTitleColor(color, for: .normal)
//        button.contentHorizontalAlignment = .left
//        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
//        return button
//    }
//    
//    private func createDivider() -> UIView {
//        let view = UIView()
//        view.translatesAutoresizingMaskIntoConstraints = false
//        view.backgroundColor = UIColor.lightGray.withAlphaComponent(0.5)
//        return view
//    }
//    
//    // MARK: - Lifecycle
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        setupUI()
//        setupNavigationBar()
//        checkLoginStatus()
//    }
//    
//    // MARK: - Setup
//    private func setupNavigationBar() {
//        title = "Profile"
//        navigationController?.navigationBar.barTintColor = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0)
//        navigationController?.navigationBar.titleTextAttributes = [
//            .font: UIFont.boldSystemFont(ofSize: 24),
//            .foregroundColor: UIColor.black
//        ]
//    }
//    
//    private func setupUI() {
//        view.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.95, alpha: 1.0)
//        
//        view.addSubview(scrollView)
//        scrollView.addSubview(contentView)
//        contentView.addSubview(profileHeaderView)
//        contentView.addSubview(profileContainerView)
//        
//        profileHeaderView.addSubview(profileImageView)
//        profileImageView.addSubview(profileInitialLabel)
//        profileHeaderView.addSubview(usernameLabel)
//        profileHeaderView.addSubview(phoneLabel)
//        profileHeaderView.addSubview(emailLabel)
//        
//        // Add buttons to container view
//        let stackView = UIStackView()
//        stackView.translatesAutoresizingMaskIntoConstraints = false
//        stackView.axis = .vertical
//        stackView.spacing = 0
//        
//        stackView.addArrangedSubview(shopInfoButton)
//        stackView.addArrangedSubview(createDivider())
//        stackView.addArrangedSubview(aboutButton)
//        stackView.addArrangedSubview(createDivider())
//        stackView.addArrangedSubview(logoutButton)
//        
//        profileContainerView.addSubview(stackView)
//        
//        // Add loading indicator
//        view.addSubview(loadingIndicator)
//        
//        // Setup constraints
//        NSLayoutConstraint.activate([
//            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
//            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
//            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//            
//            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
//            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
//            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
//            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
//            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
//            
//            profileHeaderView.topAnchor.constraint(equalTo: contentView.topAnchor),
//            profileHeaderView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
//            profileHeaderView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
//            profileHeaderView.heightAnchor.constraint(equalToConstant: 140),
//            
//            profileImageView.leadingAnchor.constraint(equalTo: profileHeaderView.leadingAnchor, constant: 20),
//            profileImageView.centerYAnchor.constraint(equalTo: profileHeaderView.centerYAnchor),
//            profileImageView.widthAnchor.constraint(equalToConstant: 60),
//            profileImageView.heightAnchor.constraint(equalToConstant: 60),
//            
//            profileInitialLabel.centerXAnchor.constraint(equalTo: profileImageView.centerXAnchor),
//            profileInitialLabel.centerYAnchor.constraint(equalTo: profileImageView.centerYAnchor),
//            
//            usernameLabel.topAnchor.constraint(equalTo: profileImageView.topAnchor, constant: 5),
//            usernameLabel.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 20),
//            usernameLabel.trailingAnchor.constraint(equalTo: profileHeaderView.trailingAnchor, constant: -20),
//            
//            phoneLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 5),
//            phoneLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
//            phoneLabel.trailingAnchor.constraint(equalTo: usernameLabel.trailingAnchor),
//            
//            emailLabel.topAnchor.constraint(equalTo: phoneLabel.bottomAnchor, constant: 3),
//            emailLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
//            emailLabel.trailingAnchor.constraint(equalTo: usernameLabel.trailingAnchor),
//            
//            profileContainerView.topAnchor.constraint(equalTo: profileHeaderView.bottomAnchor, constant: 20),
//            profileContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
//            profileContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
//            profileContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
//            
//            stackView.topAnchor.constraint(equalTo: profileContainerView.topAnchor),
//            stackView.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor, constant: 20),
//            stackView.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor, constant: -20),
//            stackView.bottomAnchor.constraint(equalTo: profileContainerView.bottomAnchor),
//            
//            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
//        ])
//        
//        // Add button actions
//        shopInfoButton.addTarget(self, action: #selector(shopInfoTapped), for: .touchUpInside)
//        aboutButton.addTarget(self, action: #selector(aboutTapped), for: .touchUpInside)
//        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
//    }
//    
//    // MARK: - Actions
//    @objc private func shopInfoTapped() {
//        let storeInfoVC = VendorStoreInfoViewController()
//        navigationController?.pushViewController(storeInfoVC, animated: true)
//    }
//    
//    @objc private func aboutTapped() {
//        let aboutVC = AboutViewController()
//        navigationController?.pushViewController(aboutVC, animated: true)
//    }
//    
//    @objc private func logoutTapped() {
//        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
//        alert.addAction(UIAlertAction(title: "Yes", style: .destructive, handler: { _ in
//            self.handleLogout()
//        }))
//        present(alert, animated: true)
//    }
//    
//    // MARK: - Networking
//    private func checkLoginStatus() {
//        loadingIndicator.startAnimating()
//        
//        let jwt = UserDefaults.standard.string(forKey: "jwt")
//        let secretKey = UserDefaults.standard.string(forKey: "key")
//        
//        isLoggedIn = jwt != nil && secretKey != nil
//        
//        if isLoggedIn {
//            fetchUserProfile()
//        } else {
//            loadingIndicator.stopAnimating()
//            showLoginPrompt()
//        }
//    }
//    
//    private func fetchUserProfile() {
//        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
//              let secretKey = UserDefaults.standard.string(forKey: "key") else {
//            showLoginPrompt()
//            return
//        }
//        
//        let urlString = "https://maligaijaman.rdegi.com/api/vendor_profile.php?jwt=\(jwt)&secretkey=\(secretKey)"
//        guard let url = URL(string: urlString) else {
//            showError(message: "Invalid URL")
//            return
//        }
//        
//        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
//            guard let self = self else { return }
//            
//            DispatchQueue.main.async {
//                self.loadingIndicator.stopAnimating()
//            }
//            
//            if let error = error {
//                DispatchQueue.main.async {
//                    self.showError(message: error.localizedDescription)
//                }
//                return
//            }
//            
//            guard let data = data else {
//                DispatchQueue.main.async {
//                    self.showError(message: "No data received")
//                }
//                return
//            }
//            
//            do {
//                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
//                    print("Response JSON: \(json)")
//                    
//                    let userData = json["data"] as? [String: Any] ?? json
//                    if let profile = VendorProfile(json: userData) {
//                        DispatchQueue.main.async {
//                            self.vendorProfile = profile
//                            self.updateUI(with: profile)
//                            
//                            if let vendorId = json["id"] {
//                                self.storage.save(key: "vendor_id", value: "\(vendorId)")
//                            }
//                        }
//                    } else {
//                        DispatchQueue.main.async {
//                            self.showError(message: "Failed to parse profile data")
//                        }
//                    }
//                }
//            } catch {
//                DispatchQueue.main.async {
//                    self.showError(message: "Failed to parse response: \(error.localizedDescription)")
//                }
//            }
//        }.resume()
//    }
//    
//    // MARK: - UI Updates
//    private func updateUI(with profile: VendorProfile) {
//        profileInitialLabel.text = profile.username.isEmpty ? "U" : String(profile.username.prefix(1)).uppercased()
//        usernameLabel.text = profile.username
//        emailLabel.text = profile.email
//        phoneLabel.text = profile.phone.isEmpty ? "+91 8564XXXXX" : profile.phone
//    }
//    
//    private func showLoginPrompt() {
//        // Clear any existing subviews
//        contentView.subviews.forEach { $0.removeFromSuperview() }
//        
//        let loginPromptView = UIView()
//        loginPromptView.translatesAutoresizingMaskIntoConstraints = false
//        contentView.addSubview(loginPromptView)
//        
//        let icon = UIImageView(image: UIImage(systemName: "person.crop.circle"))
//        icon.translatesAutoresizingMaskIntoConstraints = false
//        icon.tintColor = .gray
//        icon.contentMode = .scaleAspectFit
//        loginPromptView.addSubview(icon)
//        
//        let messageLabel = UILabel()
//        messageLabel.translatesAutoresizingMaskIntoConstraints = false
//        messageLabel.text = "Please login to view your profile"
//        messageLabel.font = UIFont.boldSystemFont(ofSize: 18)
//        messageLabel.textAlignment = .center
//        loginPromptView.addSubview(messageLabel)
//        
//        let loginButton = UIButton(type: .system)
//        loginButton.translatesAutoresizingMaskIntoConstraints = false
//        loginButton.setTitle("Login", for: .normal)
//        loginButton.backgroundColor = UIColor(red: 0.678, green: 0.922, blue: 0.588, alpha: 1.0) // Light green
//        loginButton.setTitleColor(.white, for: .normal)
//        loginButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
//        loginButton.layer.cornerRadius = 8
//        loginButton.contentEdgeInsets = UIEdgeInsets(top: 15, left: 50, bottom: 15, right: 50)
//        loginButton.addTarget(self, action: #selector(navigateToLogin), for: .touchUpInside)
//        loginPromptView.addSubview(loginButton)
//        
//        NSLayoutConstraint.activate([
//            loginPromptView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
//            loginPromptView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
//            loginPromptView.widthAnchor.constraint(equalTo: contentView.widthAnchor),
//            
//            icon.topAnchor.constraint(equalTo: loginPromptView.topAnchor),
//            icon.centerXAnchor.constraint(equalTo: loginPromptView.centerXAnchor),
//            icon.widthAnchor.constraint(equalToConstant: 100),
//            icon.heightAnchor.constraint(equalToConstant: 100),
//            
//            messageLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 20),
//            messageLabel.leadingAnchor.constraint(equalTo: loginPromptView.leadingAnchor, constant: 20),
//            messageLabel.trailingAnchor.constraint(equalTo: loginPromptView.trailingAnchor, constant: -20),
//            
//            loginButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 20),
//            loginButton.centerXAnchor.constraint(equalTo: loginPromptView.centerXAnchor),
//            loginButton.bottomAnchor.constraint(equalTo: loginPromptView.bottomAnchor)
//        ])
//    }
//    
//    @objc private func navigateToLogin() {
//        let loginVC = LoginViewController()
//    
//        navigationController?.pushViewController(loginVC, animated: true)
//    }
//    
//    private func handleLogout() {
//        storage.deleteAll()
//        isLoggedIn = false
//        showLoginPrompt()
//    }
//    
//    private func showError(message: String) {
//        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
//        alert.addAction(UIAlertAction(title: "OK", style: .default))
//        present(alert, animated: true)
//    }
//}
//
////// MARK: - Supporting View Controllers (Stubs)
////class VendorStoreInfoPageViewController: UIViewController {
////    override func viewDidLoad() {
////        super.viewDidLoad()
////        view.backgroundColor = .white
////        title = "Shop Information"
////    }
////}
//
//class AboutViewController: UIViewController {
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .white
//        title = "About"
//    }
//}
//


import UIKit
import Security

// MARK: - Models
struct VendorProfile {
    let username: String
    let email: String
    let phone: String
    
    init(username: String, email: String, phone: String = "") {
        self.username = username
        self.email = email
        self.phone = phone
    }
    
    init?(json: [String: Any]) {
        guard let username = json["name"] as? String ?? json["username"] as? String,
              let email = json["username"] as? String ?? json["email"] as? String else {
            return nil
        }
        
        self.username = username
        self.email = email
        self.phone = json["phone"] as? String ?? ""
    }
}

// MARK: - Secure Storage Helper
class SecureStorage {
    static let shared = SecureStorage()
    private init() {}
    
    func save(key: String, value: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: value.data(using: .utf8)!
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }
    
    func deleteAll() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - View Controller
class VendorProfileViewController: UIViewController {
    
    // MARK: - Properties
    private let storage = SecureStorage.shared
    private var isLoggedIn = false
    private var isLoading = true
    private var vendorProfile: VendorProfile?
    
    // MARK: - Colors
    private let primaryGreen = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let primaryOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    private let lightOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.1)
    private let backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1.0)
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return indicator
    }()
    
    private let profileHeaderView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        return view
    }()
    
    private let profileContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 8
        return view
    }()
    
    private let profileImageView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 35
        view.layer.borderWidth = 3
        view.layer.borderColor = UIColor.white.cgColor
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()
    
    private let profileInitialLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 24)
        label.textAlignment = .center
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 22)
        label.textColor = .white
        return label
    }()
    
    private let phoneLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        return label
    }()
    
    private let infoIconView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.2)
        view.layer.cornerRadius = 6
        return view
    }()
    
    private let infoIconLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "ℹ️"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textAlignment = .center
        return label
    }()
    
    private let shopInfoButton = createMenuButton(title: "Shop Information")
    private let aboutButton = createMenuButton(title: "About")
    private let logoutButton = createMenuButton(title: "Logout", color: UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0))
    
    private static func createMenuButton(title: String,  color: UIColor = .black) -> UIButton {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
//        button.setTitle("  \(icon)  \(title)", for: .normal)
        button.setTitleColor(color, for: .normal)
        button.contentHorizontalAlignment = .left
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        button.backgroundColor = .white
        button.contentEdgeInsets = UIEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
        return button
    }
    
    private func createDivider() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.lightGray.withAlphaComponent(0.3)
        return view
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        checkLoginStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh profile when view appears
        if isLoggedIn {
            checkLoginStatus()
        }
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "Profile"
        navigationController?.navigationBar.barTintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [
            .font: UIFont.boldSystemFont(ofSize: 20),
            .foregroundColor: UIColor.white
        ]
        
        // Make navigation bar opaque with green color
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
    }
    
    private func setupUI() {
        view.backgroundColor = backgroundColor
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(profileHeaderView)
        contentView.addSubview(profileContainerView)
        
        profileHeaderView.addSubview(profileImageView)
        profileImageView.addSubview(profileInitialLabel)
        profileHeaderView.addSubview(usernameLabel)
        profileHeaderView.addSubview(phoneLabel)
        profileHeaderView.addSubview(emailLabel)
        
        // Add info icon
        profileHeaderView.addSubview(infoIconView)
        infoIconView.addSubview(infoIconLabel)
        
        // Add buttons to container view
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.layer.cornerRadius = 16
        stackView.clipsToBounds = true
        
        stackView.addArrangedSubview(shopInfoButton)
        stackView.addArrangedSubview(createDivider())
        stackView.addArrangedSubview(aboutButton)
        stackView.addArrangedSubview(createDivider())
        stackView.addArrangedSubview(logoutButton)
        
        profileContainerView.addSubview(stackView)
        
        // Add loading indicator
        view.addSubview(loadingIndicator)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            profileHeaderView.topAnchor.constraint(equalTo: contentView.topAnchor),
            profileHeaderView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            profileHeaderView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            profileHeaderView.heightAnchor.constraint(equalToConstant: 180),
            
            profileImageView.leadingAnchor.constraint(equalTo: profileHeaderView.leadingAnchor, constant: 25),
            profileImageView.centerYAnchor.constraint(equalTo: profileHeaderView.centerYAnchor, constant: 10),
            profileImageView.widthAnchor.constraint(equalToConstant: 70),
            profileImageView.heightAnchor.constraint(equalToConstant: 70),
            
            profileInitialLabel.centerXAnchor.constraint(equalTo: profileImageView.centerXAnchor),
            profileInitialLabel.centerYAnchor.constraint(equalTo: profileImageView.centerYAnchor),
            
            usernameLabel.topAnchor.constraint(equalTo: profileImageView.topAnchor, constant: 5),
            usernameLabel.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 20),
            usernameLabel.trailingAnchor.constraint(equalTo: profileHeaderView.trailingAnchor, constant: -20),
            
            phoneLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8),
            phoneLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
            phoneLabel.trailingAnchor.constraint(equalTo: usernameLabel.trailingAnchor),
            
            emailLabel.topAnchor.constraint(equalTo: phoneLabel.bottomAnchor, constant: 4),
            emailLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
            emailLabel.trailingAnchor.constraint(equalTo: usernameLabel.trailingAnchor),
            
            infoIconView.topAnchor.constraint(equalTo: profileHeaderView.topAnchor, constant: 15),
            infoIconView.trailingAnchor.constraint(equalTo: profileHeaderView.trailingAnchor, constant: -20),
            infoIconView.widthAnchor.constraint(equalToConstant: 30),
            infoIconView.heightAnchor.constraint(equalToConstant: 30),
            
            infoIconLabel.centerXAnchor.constraint(equalTo: infoIconView.centerXAnchor),
            infoIconLabel.centerYAnchor.constraint(equalTo: infoIconView.centerYAnchor),
            
            profileContainerView.topAnchor.constraint(equalTo: profileHeaderView.bottomAnchor, constant: -30),
            profileContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            profileContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            profileContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            stackView.topAnchor.constraint(equalTo: profileContainerView.topAnchor, constant: 60),
            stackView.leadingAnchor.constraint(equalTo: profileContainerView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: profileContainerView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: profileContainerView.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        // Add button actions
        shopInfoButton.addTarget(self, action: #selector(shopInfoTapped), for: .touchUpInside)
        aboutButton.addTarget(self, action: #selector(aboutTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        
        // Add tap gesture to info icon
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(infoIconTapped))
        infoIconView.addGestureRecognizer(tapGesture)
        infoIconView.isUserInteractionEnabled = true
    }
    
    // MARK: - Actions
    @objc private func shopInfoTapped() {
        animateButtonTap(shopInfoButton)
        let storeInfoVC = VendorStoreInfoViewController()
        navigationController?.pushViewController(storeInfoVC, animated: true)
    }
    
    @objc private func aboutTapped() {
        animateButtonTap(aboutButton)
        let aboutVC = AboutViewController()
        navigationController?.pushViewController(aboutVC, animated: true)
    }
    
    @objc private func logoutTapped() {
        animateButtonTap(logoutButton)
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Yes", style: .destructive, handler: { _ in
            self.handleLogout()
        }))
        present(alert, animated: true)
    }
    
    @objc private func infoIconTapped() {
        // Show profile info or edit profile
        let alert = UIAlertController(title: "Profile Info", message: "Tap on profile section to edit your information", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func animateButtonTap(_ button: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            button.backgroundColor = self.lightOrange
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                button.backgroundColor = .white
            }
        }
    }
    
    // MARK: - Networking
    private func checkLoginStatus() {
        loadingIndicator.startAnimating()
        
        let jwt = UserDefaults.standard.string(forKey: "jwt")
        let secretKey = UserDefaults.standard.string(forKey: "key")
        
        isLoggedIn = jwt != nil && secretKey != nil
        
        if isLoggedIn {
            fetchUserProfile()
        } else {
            loadingIndicator.stopAnimating()
            showLoginPrompt()
        }
    }
    
    private func fetchUserProfile() {
        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
              let secretKey = UserDefaults.standard.string(forKey: "key") else {
            showLoginPrompt()
            return
        }
        
        let urlString = "\(AppConfig.baseURL)api/vendor_profile.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else {
            showError(message: "Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.loadingIndicator.stopAnimating()
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showError(message: error.localizedDescription)
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showError(message: "No data received")
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    print("Response JSON: \(json)")
                    
                    let userData = json["data"] as? [String: Any] ?? json
                    if let profile = VendorProfile(json: userData) {
                        DispatchQueue.main.async {
                            self.vendorProfile = profile
                            self.updateUI(with: profile)
                            
                            if let vendorId = json["id"] {
                                self.storage.save(key: "vendor_id", value: "\(vendorId)")
                            }
                        }
                    } else {
                        DispatchQueue.main.async {
                            self.showError(message: "Failed to parse profile data")
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showError(message: "Failed to parse response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    // MARK: - UI Updates
    private func updateUI(with profile: VendorProfile) {
        profileInitialLabel.text = profile.username.isEmpty ? "U" : String(profile.username.prefix(1)).uppercased()
        usernameLabel.text = profile.username
        emailLabel.text = profile.email
        phoneLabel.text = profile.phone.isEmpty ? "+91 8564XXXXX" : profile.phone
    }
    
    private func showLoginPrompt() {
        // Clear any existing subviews
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        let loginPromptView = UIView()
        loginPromptView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(loginPromptView)
        
        let icon = UIImageView(image: UIImage(systemName: "person.crop.circle.badge.exclamationmark"))
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.tintColor = primaryOrange
        icon.contentMode = .scaleAspectFit
        loginPromptView.addSubview(icon)
        
        let messageLabel = UILabel()
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.text = "Please login to view your profile"
        messageLabel.font = UIFont.boldSystemFont(ofSize: 18)
        messageLabel.textColor = .darkGray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        loginPromptView.addSubview(messageLabel)
        
        let loginButton = UIButton(type: .system)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        loginButton.setTitle("Login", for: .normal)
        loginButton.backgroundColor = primaryGreen
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        loginButton.layer.cornerRadius = 12
        loginButton.contentEdgeInsets = UIEdgeInsets(top: 15, left: 50, bottom: 15, right: 50)
        loginButton.addTarget(self, action: #selector(navigateToLogin), for: .touchUpInside)
        loginButton.layer.shadowColor = primaryGreen.cgColor
        loginButton.layer.shadowOpacity = 0.3
        loginButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        loginButton.layer.shadowRadius = 8
        loginPromptView.addSubview(loginButton)
        
        NSLayoutConstraint.activate([
            loginPromptView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loginPromptView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -50),
            loginPromptView.widthAnchor.constraint(equalTo: contentView.widthAnchor),
            loginPromptView.heightAnchor.constraint(equalToConstant: 300),
            
            icon.topAnchor.constraint(equalTo: loginPromptView.topAnchor, constant: 20),
            icon.centerXAnchor.constraint(equalTo: loginPromptView.centerXAnchor),
            icon.widthAnchor.constraint(equalToConstant: 120),
            icon.heightAnchor.constraint(equalToConstant: 120),
            
            messageLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 25),
            messageLabel.leadingAnchor.constraint(equalTo: loginPromptView.leadingAnchor, constant: 40),
            messageLabel.trailingAnchor.constraint(equalTo: loginPromptView.trailingAnchor, constant: -40),
            
            loginButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 30),
            loginButton.centerXAnchor.constraint(equalTo: loginPromptView.centerXAnchor),
            loginButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func navigateToLogin() {
        let loginVC = LoginViewController()
        navigationController?.pushViewController(loginVC, animated: true)
    }
    
    private func handleLogout() {
        storage.deleteAll()
        UserDefaults.standard.removeObject(forKey: "jwt")
        UserDefaults.standard.removeObject(forKey: "key")
        isLoggedIn = false
        vendorProfile = nil
        showLoginPrompt()
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

//// MARK: - Supporting View Controllers (Stubs)
//class VendorStoreInfoViewController: UIViewController {
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .white
//        title = "Shop Information"
//        
//        // Set navigation bar colors
//        navigationController?.navigationBar.tintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
//    }
//}

class AboutViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = "About"
        
        // Set navigation bar colors
        navigationController?.navigationBar.tintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        
        let aboutLabel = UILabel()
        aboutLabel.translatesAutoresizingMaskIntoConstraints = false
        aboutLabel.text = "About Our App\n\nThis is a vendor application for managing your shop and profile."
        aboutLabel.numberOfLines = 0
        aboutLabel.textAlignment = .center
        aboutLabel.font = UIFont.systemFont(ofSize: 16)
        aboutLabel.textColor = .darkGray
        
        view.addSubview(aboutLabel)
        
        NSLayoutConstraint.activate([
            aboutLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            aboutLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            aboutLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            aboutLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
}
