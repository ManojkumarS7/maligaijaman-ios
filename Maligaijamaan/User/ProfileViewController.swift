
import UIKit
import CoreLocation

// MARK: - User Profile Model
struct UserProfile: Codable {
    let id: String
    let name: String
    let username: String
    let phone: String
    
    init(id: String, name: String, username: String, phone: String) {
        self.id = id
        self.name = name
        self.username = username
        self.phone = phone
    }
}

// MARK: - Profile View Controller
class ProfileViewController: UIViewController {
    
    // MARK: - Properties
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    
    private var isLoggedIn = false
    private var isLoading = true
    private var userProfile: UserProfile?
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = true
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let headerContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 20
        view.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        view.clipsToBounds = true
        return view
    }()

  
        private let profileCardView: UIView = {
            let view = UIView()
            view.backgroundColor = .white
            view.layer.cornerRadius = 20
            view.layer.shadowColor = UIColor.black.cgColor
            view.layer.shadowOffset = CGSize(width: 0, height: 2)
            view.layer.shadowRadius = 8
            view.layer.shadowOpacity = 0.1
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()
        
        private let avatarContainer: UIView = {
            let view = UIView()
            view.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 0.1)
            view.layer.cornerRadius = 40
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()
        
        private let avatarLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
            label.textAlignment = .center
            label.textColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let nameLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
            label.textColor = .darkGray
            label.textAlignment = .center
            label.numberOfLines = 1
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let usernameLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
            label.textColor = .systemGray
            label.textAlignment = .center
            label.numberOfLines = 1
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let phoneLabel: UILabel = {
            let label = UILabel()
            label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
            label.textColor = .systemGray
            label.textAlignment = .center
            label.numberOfLines = 1
            label.translatesAutoresizingMaskIntoConstraints = false
            return label
        }()
        
        private let infoStackView: UIStackView = {
            let sv = UIStackView()
            sv.axis = .vertical
            sv.spacing = 4
            sv.alignment = .center
            sv.distribution = .fill
            sv.translatesAutoresizingMaskIntoConstraints = false
            return sv
        }()
        
        private let dividerView: UIView = {
            let view = UIView()
            view.backgroundColor = .systemGray5
            view.translatesAutoresizingMaskIntoConstraints = false
            return view
        }()
    
    private let menuStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 8
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private lazy var loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Login", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.layer.cornerRadius = 12
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        btn.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    private lazy var logoutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Logout", for: .normal)
        btn.setImage(UIImage(systemName: "rectangle.portrait.and.arrow.right"), for: .normal)
        
        // 🔸 Brand Colors
        let brandOrange = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
//        let borderOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        
        // 🔸 Style
        btn.tintColor = .white
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        btn.backgroundColor = brandOrange
        btn.layer.cornerRadius = 30
        btn.layer.borderWidth = 2
        btn.layer.borderColor = brandOrange.cgColor
        btn.contentEdgeInsets = UIEdgeInsets(top: 14, left: 40, bottom: 14, right: 40)
        
        // 🔸 Shadow for elevation
        btn.layer.shadowColor = brandOrange.cgColor
        btn.layer.shadowOpacity = 0.4
        btn.layer.shadowOffset = CGSize(width: 0, height: 4)
        btn.layer.shadowRadius = 6
        btn.layer.masksToBounds = false
        
        // 🔸 Icon spacing
        btn.semanticContentAttribute = .forceLeftToRight
        btn.imageEdgeInsets = UIEdgeInsets(top: 0, left: -10, bottom: 0, right: 0)
        
        // 🔸 Action
        btn.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        checkLoginStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if isLoggedIn {
            checkLoginStatus()
        }
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .white

        
        view.addSubview(loadingIndicator)
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
    }
    
//    private func setupLoggedInUI() {
//        // Clear previous views
//
//        
//        NSLayoutConstraint.activate([
//            headerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor),
//            headerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
//            headerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
//            headerContainerView.heightAnchor.constraint(equalToConstant: 250),
//            
//            avatarView.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
//            avatarView.centerYAnchor.constraint(equalTo: headerContainerView.centerYAnchor, constant: -10),
//            avatarView.widthAnchor.constraint(equalToConstant: 70),
//            avatarView.heightAnchor.constraint(equalToConstant: 70),
//            
//            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
//            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
//            
//            nameLabel.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 10),
//            nameLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
//            nameLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
//            
//            usernameLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
//            usernameLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
//            usernameLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
//            
//            phoneLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 4),
//            phoneLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
//            phoneLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
//            
//            menuStackView.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 20),
//            menuStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
//            menuStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
//            
//            logoutButton.topAnchor.constraint(equalTo: menuStackView.bottomAnchor, constant: 30),
//            logoutButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
//            logoutButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
//        ])
//        
//        setupMenuItems()
//        populateUserData()
//        
//        // Animate fade in
//        contentView.alpha = 0
//        UIView.animate(withDuration: 0.6) {
//            self.contentView.alpha = 1
//        }
//    }
     private func setupLoggedInUI() {
    // Clear previous views
    contentView.subviews.forEach { $0.removeFromSuperview() }
    
    // Add profile card
    contentView.addSubview(profileCardView)
    profileCardView.addSubview(avatarContainer)
    avatarContainer.addSubview(avatarLabel)
    profileCardView.addSubview(infoStackView)
    profileCardView.addSubview(dividerView)
    
    // Setup info stack
    infoStackView.addArrangedSubview(nameLabel)
    infoStackView.addArrangedSubview(usernameLabel)
    infoStackView.addArrangedSubview(phoneLabel)
    
    // Add menu and logout button
    contentView.addSubview(menuStackView)
    contentView.addSubview(logoutButton)
    
    NSLayoutConstraint.activate([
        // Profile Card
        profileCardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
        profileCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
        profileCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
        profileCardView.heightAnchor.constraint(equalToConstant: 200),
        
        // Avatar Container
        avatarContainer.centerXAnchor.constraint(equalTo: profileCardView.centerXAnchor),
        avatarContainer.topAnchor.constraint(equalTo: profileCardView.topAnchor, constant: 24),
        avatarContainer.widthAnchor.constraint(equalToConstant: 80),
        avatarContainer.heightAnchor.constraint(equalToConstant: 80),
        
        // Avatar Label
        avatarLabel.centerXAnchor.constraint(equalTo: avatarContainer.centerXAnchor),
        avatarLabel.centerYAnchor.constraint(equalTo: avatarContainer.centerYAnchor),
        
        // Info Stack
        infoStackView.topAnchor.constraint(equalTo: avatarContainer.bottomAnchor, constant: 16),
        infoStackView.leadingAnchor.constraint(equalTo: profileCardView.leadingAnchor, constant: 16),
        infoStackView.trailingAnchor.constraint(equalTo: profileCardView.trailingAnchor, constant: -16),
        
        // Divider
        dividerView.topAnchor.constraint(equalTo: infoStackView.bottomAnchor, constant: 16),
        dividerView.leadingAnchor.constraint(equalTo: profileCardView.leadingAnchor, constant: 24),
        dividerView.trailingAnchor.constraint(equalTo: profileCardView.trailingAnchor, constant: -24),
        dividerView.heightAnchor.constraint(equalToConstant: 1),
        
        // Menu Stack
        menuStackView.topAnchor.constraint(equalTo: profileCardView.bottomAnchor, constant: 24),
        menuStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
        menuStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
        
        // Logout Button
        logoutButton.topAnchor.constraint(equalTo: menuStackView.bottomAnchor, constant: 30),
        logoutButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
        logoutButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
    ])
    
    setupMenuItems()
    populateUserData()
    
    // Animate fade in
    contentView.alpha = 0
    UIView.animate(withDuration: 0.6) {
        self.contentView.alpha = 1
    }
}
    private func setupGradientHeader() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            primaryGreen.cgColor,
            primaryGreen.withAlphaComponent(0.8).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 250)
        gradientLayer.cornerRadius = 20
        gradientLayer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        
        headerContainerView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupMenuItems() {
        menuStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let menuItems: [(icon: String, title: String, color: UIColor, action: Selector)] = [
            ("person.fill", "Edit Profile", primaryGreen, #selector(editProfileTapped)),
            ("bag.fill", "My Orders", .systemOrange, #selector(myOrdersTapped)),
            ("bubble.left.and.bubble.right.fill", "Feedback", .systemPurple, #selector(feedbackTapped)),
            ("person.2.fill", "Refer a Friend", .systemTeal, #selector(referFriendTapped)),
            ("info.circle.fill", "About", .systemBlue, #selector(aboutTapped))
        ]
        
        for item in menuItems {
            let menuTile = createMenuTile(icon: item.icon, title: item.title, color: item.color, action: item.action)
            menuStackView.addArrangedSubview(menuTile)
        }
    }
    
    private func createMenuTile(icon: String, title: String, color: UIColor, action: Selector) -> UIView {
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 14
        container.layer.shadowColor = UIColor(red: 233/255, green: 118/255, blue: 43/255, alpha: 1.0).cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 2)
        container.layer.shadowRadius = 4
        container.layer.shadowOpacity = 0.5
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let iconContainer = UIView()
        iconContainer.backgroundColor = color.withAlphaComponent(0.15)
        iconContainer.layer.cornerRadius = 20
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iconView = UIImageView()
        iconView.image = UIImage(systemName: icon)
        iconView.tintColor = color
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = primaryGreen
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let arrowIcon = UIImageView()
        arrowIcon.image = UIImage(systemName: "chevron.right")
        arrowIcon.tintColor = .systemGray3
        arrowIcon.contentMode = .scaleAspectFit
        arrowIcon.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(iconContainer)
        iconContainer.addSubview(iconView)
        container.addSubview(titleLabel)
        container.addSubview(arrowIcon)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: action)
        container.addGestureRecognizer(tapGesture)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 70),
            
            iconContainer.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),
            
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            titleLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            
            arrowIcon.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            arrowIcon.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            arrowIcon.widthAnchor.constraint(equalToConstant: 16),
            arrowIcon.heightAnchor.constraint(equalToConstant: 16),
        ])
        
        return container
    }
    
    private func setupNotLoggedInUI() {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        contentView.addSubview(loginButton)
        
        NSLayoutConstraint.activate([
            loginButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loginButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            loginButton.widthAnchor.constraint(equalToConstant: 200),
            loginButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
    
    private func populateUserData() {
           guard let profile = userProfile else { return }
           
           // Set avatar initial with better styling
           let initial = profile.name.first?.uppercased() ?? profile.username.first?.uppercased() ?? "U"
           avatarLabel.text = initial
           
           // Set user info with better formatting
           nameLabel.text = profile.name
           usernameLabel.text = "@\(profile.username)"
           
           // Format phone number if needed
//           let formattedPhone = formatPhoneNumber(profile.phone)
        phoneLabel.text = profile.phone
           
           // Add subtle animation to avatar
           avatarContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
           UIView.animate(withDuration: 0.5, delay: 0.2, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: .curveEaseOut) {
               self.avatarContainer.transform = .identity
           }
       }
       
    
    private func checkLoginStatus() {
        isLoading = true
        loadingIndicator.startAnimating()
        
        // Change from Keychain to UserDefaults
        let jwt = UserDefaults.standard.string(forKey: "jwt")
        let secretKey = UserDefaults.standard.string(forKey: "key")
        let userid = UserDefaults.standard.string(forKey: "user_id")
        
        isLoggedIn = jwt != nil && secretKey != nil && userid != nil
        
        if isLoggedIn {
            fetchUserProfile { [weak self] result in
                guard let self = self else { return }
                
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.loadingIndicator.stopAnimating()
                    
                    switch result {
                    case .success(let profile):
                        self.userProfile = profile
                        self.setupLoggedInUI()
                    case .failure(let error):
                        print("Error fetching profile: \(error)")
                        self.setupNotLoggedInUI()
                    }
                }
            }
        } else {
            isLoading = false
            loadingIndicator.stopAnimating()
            setupNotLoggedInUI()
        }
    }
    
    private func fetchUserProfile(completion: @escaping (Result<UserProfile, Error>) -> Void) {
        guard let userid = UserDefaults.standard.string(forKey: "user_id") else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "User ID not found"])))
            return
        }
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/profile.php?id=\(userid)") else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                return
            }
            
            do {
                if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
                   let firstObject = jsonArray.first {
                    let profile = try self.parseUserProfile(from: firstObject)
                    completion(.success(profile))
                } else if let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                          let dataObject = jsonObject["data"] as? [String: Any] {
                    let profile = try self.parseUserProfile(from: dataObject)
                    completion(.success(profile))
                } else {
                    completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    private func parseUserProfile(from json: [String: Any]) throws -> UserProfile {
        let id = json["id"] as? String ?? String(json["id"] as? Int ?? 0)
        let name = json["name"] as? String ?? ""
        let username = json["username"] as? String ?? ""
        let phone = json["phone"] as? String ?? ""
        
        return UserProfile(id: id, name: name, username: username, phone: phone)
    }
    
    // MARK: - Actions
    @objc private func loginTapped() {
        let loginVC = LoginViewController(returnToProductPage: false)
        let navController = UINavigationController(rootViewController: loginVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true) { [weak self] in
            self?.checkLoginStatus()
        }
    }
    
    @objc private func logoutTapped() {
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            self?.handleLogout()
        })
        
        present(alert, animated: true)
    }
    

    
    private func handleLogout() {
        // Change from Keychain to UserDefaults
        UserDefaults.standard.removeObject(forKey: "jwt")
        UserDefaults.standard.removeObject(forKey: "key")
        UserDefaults.standard.removeObject(forKey: "user_id")
        UserDefaults.standard.removeObject(forKey: "name")
        
        // Optional: Synchronize immediately
        UserDefaults.standard.synchronize()
        
        isLoggedIn = false
        userProfile = nil
        setupNotLoggedInUI()
    }
    
    @objc private func editProfileTapped() {
        guard userProfile != nil else { return }

        let editVC = EditProfileViewController(
            id: userProfile!.id,
            name: userProfile!.name,
            username: userProfile!.username,
            phone: userProfile!.phone
        )
        navigationController?.pushViewController(editVC, animated: true)
        
    }
    
    @objc private func myOrdersTapped() {
        let ordersVC = MyOrdersViewController()
        navigationController?.pushViewController(ordersVC, animated: true)
    }
    
    @objc private func feedbackTapped() {
        let feedbackVC = FeedbackViewController()
        navigationController?.pushViewController(feedbackVC, animated: true)
    }
    
    @objc private func referFriendTapped() {
        let referVC = ReferFriendViewController()
        navigationController?.pushViewController(referVC, animated: true)
    }
    
    @objc private func aboutTapped() {
        let aboutVC = AboutViewController()
        navigationController?.pushViewController(aboutVC, animated: true)
    }
}
