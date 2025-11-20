//
//  LaunchViewController.swift
//  Maligaijamaan
//
//  Created by manoj on 04/08/24.
//
import UIKit

class ProfileOptionsViewController: UIViewController {

    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let appGreen = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let appOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    
    private let profileIconContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 40
        view.layer.shadowColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0).cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 5)
        view.layer.shadowOpacity = 0.3
        view.layer.shadowRadius = 10
        return view
    }()
    
    private let profileIcon: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.image = UIImage(systemName: "person")
        iv.tintColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Welcome to Maligaijaman"
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Choose your login option"
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        label.textAlignment = .center
        return label
    }()
    
    private let optionsContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(red: 0.980, green: 0.980, blue: 0.980, alpha: 1.0)
        view.layer.cornerRadius = 30
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        return view
    }()
    
    private let versionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Maligaijaman v1.0"
        label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        label.textColor = UIColor.systemGray
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Show navigation bar when this screen appears
        navigationController?.navigationBar.isHidden = false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
//        gradientLayer.frame = view.bounds
    }
    
    private func setupNavigationBar() {
        title = "Account Options"
        navigationController?.navigationBar.prefersLargeTitles = false
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 48/255, green: 92/255, blue: 40/255, alpha: 1.0)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        navigationController?.navigationBar.tintColor = .white
    }

    private func setupUI() {
        view.backgroundColor = .white// Optional: gives full screen background color
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(profileIconContainer)
        profileIconContainer.addSubview(profileIcon)
        contentView.addSubview(welcomeLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(optionsContainer)
        optionsContainer.addSubview(versionLabel)
        
        optionsContainer.backgroundColor = primaryGreen // make container green
        welcomeLabel.textColor = appOrange
        subtitleLabel.textColor = appOrange
        versionLabel.textColor = .white
        
        setupConstraints()
        setupLoginOptions()
    }

    private func setupConstraints() {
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
            
            profileIconContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            profileIconContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            profileIconContainer.widthAnchor.constraint(equalToConstant: 80),
            profileIconContainer.heightAnchor.constraint(equalToConstant: 80),
            
            profileIcon.centerXAnchor.constraint(equalTo: profileIconContainer.centerXAnchor),
            profileIcon.centerYAnchor.constraint(equalTo: profileIconContainer.centerYAnchor),
            profileIcon.widthAnchor.constraint(equalToConstant: 40),
            profileIcon.heightAnchor.constraint(equalToConstant: 40),
            
            welcomeLabel.topAnchor.constraint(equalTo: profileIconContainer.bottomAnchor, constant: 16),
            welcomeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            welcomeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            optionsContainer.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            optionsContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            optionsContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            optionsContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            optionsContainer.heightAnchor.constraint(greaterThanOrEqualToConstant: 500),
            
            versionLabel.bottomAnchor.constraint(equalTo: optionsContainer.bottomAnchor, constant: -24),
            versionLabel.centerXAnchor.constraint(equalTo: optionsContainer.centerXAnchor)
        ])
    }
    
    private func setupLoginOptions() {
        let userOption = createLoginOption(
            icon: UIImage(systemName: "person.fill")!,
            title: "User Login",
            subtitle: "Access your personal account",
            color: UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        )
        userOption.addTarget(self, action: #selector(userLoginTapped), for: .touchUpInside)
        
        let vendorOption = createLoginOption(
            icon: UIImage(systemName: "bag.fill")!,
            title: "Vendor Login",
            subtitle: "Manage your products and orders",
            color: UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        )
        vendorOption.addTarget(self, action: #selector(vendorLoginTapped), for: .touchUpInside)
        
        let adminOption = createLoginOption(
            icon: UIImage(systemName: "shield.fill")!,
            title: "Admin Login",
            subtitle: "Access admin dashboard",
            color: UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        )
        adminOption.addTarget(self, action: #selector(adminLoginTapped), for: .touchUpInside)
        
        let stackView = UIStackView(arrangedSubviews: [userOption, vendorOption, adminOption])
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.distribution = .fillEqually
        
        optionsContainer.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: optionsContainer.topAnchor, constant: 24),
            stackView.leadingAnchor.constraint(equalTo: optionsContainer.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(equalTo: optionsContainer.trailingAnchor, constant: -24)
        ])
    }
    
    private func createLoginOption(icon: UIImage, title: String, subtitle: String, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
           button.translatesAutoresizingMaskIntoConstraints = false
           button.backgroundColor = .white
           button.layer.cornerRadius = 15
           button.layer.shadowColor = UIColor.black.cgColor
           button.layer.shadowOffset = CGSize(width: 0, height: 5)
           button.layer.shadowOpacity = 0.1
           button.layer.shadowRadius = 10
           
           let iconContainer = UIView()
           iconContainer.translatesAutoresizingMaskIntoConstraints = false
           iconContainer.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
           iconContainer.layer.cornerRadius = 24
           
           let iconView = UIImageView(image: icon)
           iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = UIColor.white
           
           let titleLabel = UILabel()
           titleLabel.translatesAutoresizingMaskIntoConstraints = false
           titleLabel.text = title
           titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
           titleLabel.textColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
           
           let subtitleLabel = UILabel()
           subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
           subtitleLabel.text = subtitle
           subtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
           subtitleLabel.textColor = .darkGray
           
           let arrowIcon = UIImageView(image: UIImage(systemName: "chevron.right"))
           arrowIcon.translatesAutoresizingMaskIntoConstraints = false
           arrowIcon.tintColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
           arrowIcon.contentMode = .scaleAspectFit
        
        iconContainer.addSubview(iconView)
        button.addSubview(iconContainer)
        button.addSubview(titleLabel)
        button.addSubview(subtitleLabel)
        button.addSubview(arrowIcon)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 80),
            
            iconContainer.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 48),
            iconContainer.heightAnchor.constraint(equalToConstant: 48),
            
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: button.topAnchor, constant: 20),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(equalTo: arrowIcon.leadingAnchor, constant: -8),
            
            arrowIcon.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
            arrowIcon.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            arrowIcon.widthAnchor.constraint(equalToConstant: 16),
            arrowIcon.heightAnchor.constraint(equalToConstant: 16)
        ])
        
        return button
    }
    
    // MARK: - Actions
    @objc private func userLoginTapped() {
        // Navigate to User Login
        let userLoginVC = LoginViewController()
        navigationController?.pushViewController(userLoginVC, animated: true)
    }
    
    @objc private func vendorLoginTapped() {
        // Navigate to Vendor Login
        let vendorLoginVC = VendorLoginViewController()
        navigationController?.pushViewController(vendorLoginVC, animated: true)
    }
    
    @objc private func adminLoginTapped() {
        // Navigate to Admin Login
        let adminLoginVC = AdminLoginViewController()
        navigationController?.pushViewController(adminLoginVC, animated: true)
    }
}

