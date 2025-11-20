//
//  EditProfileViewController.swift
//  Maligaijamaan
//
//  Created by mano on 06/10/25.
//

import UIKit

class EditProfileViewController: UIViewController {
    
    // MARK: - Properties
    private let userId: String
    private let userName: String
    private let username: String
    private let phone: String
    

    
    private var isLoading = false {
        didSet {
            updateLoadingState()
        }
    }
    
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
    
    private let profileCard: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let avatarView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.3)
        view.layer.cornerRadius = 50
        view.clipsToBounds = true
        return view
    }()
    
    private let avatarIcon: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.image = UIImage(systemName: "person.fill")
        iv.tintColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        label.textAlignment = .center
        return label
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .systemGray
        label.textAlignment = .center
        return label
    }()
    
    private let phoneLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .darkGray
        label.textAlignment = .center
        return label
    }()
    
    private let nameTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Name"
        tf.borderStyle = .none
        tf.backgroundColor = .white
        tf.layer.cornerRadius = 16
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0).cgColor
        tf.leftViewMode = .always
        tf.autocapitalizationType = .words
        return tf
    }()
    
    private let usernameTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Username"
        tf.borderStyle = .none
        tf.backgroundColor = .white
        tf.layer.cornerRadius = 16
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0).cgColor
        tf.leftViewMode = .always
        tf.autocapitalizationType = .none
        return tf
    }()
    
    private let phoneTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Phone"
        tf.borderStyle = .none
        tf.backgroundColor = .white
        tf.layer.cornerRadius = 16
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0).cgColor
        tf.leftViewMode = .always
        tf.keyboardType = .phonePad
        return tf
    }()
    
    private let updateButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Update Profile", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.layer.cornerRadius = 16
        return button
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = .systemGreen
        return indicator
    }()
    
    // MARK: - Initializer
    init(id: String, name: String, username: String, phone: String) {
        self.userId = id
        self.userName = name
        self.username = username
        self.phone = phone
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
//        setupNavigation()
        title = "Edit Profile"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        populateData()
        setupActions()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = UIColor.white
        
        // Add subviews
        view.addSubview(scrollView)
        view.addSubview(loadingIndicator)
        scrollView.addSubview(contentView)
        contentView.addSubview(profileCard)
        contentView.addSubview(nameTextField)
        contentView.addSubview(usernameTextField)
        contentView.addSubview(phoneTextField)
        contentView.addSubview(updateButton)
        
        profileCard.addSubview(avatarView)
        avatarView.addSubview(avatarIcon)
        profileCard.addSubview(nameLabel)
        profileCard.addSubview(usernameLabel)
        profileCard.addSubview(phoneLabel)
        
        // Setup text field icons
        nameTextField.leftView = createIconView(systemName: "person.fill")
        usernameTextField.leftView = createIconView(systemName: "at.circle.fill")
        phoneTextField.leftView = createIconView(systemName: "phone.fill")
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content View
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Profile Card
            profileCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            profileCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            profileCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Avatar View
            avatarView.topAnchor.constraint(equalTo: profileCard.topAnchor, constant: 30),
            avatarView.centerXAnchor.constraint(equalTo: profileCard.centerXAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 100),
            avatarView.heightAnchor.constraint(equalToConstant: 100),
            
            // Avatar Icon
            avatarIcon.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarIcon.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            avatarIcon.widthAnchor.constraint(equalToConstant: 60),
            avatarIcon.heightAnchor.constraint(equalToConstant: 60),
            
            // Name Label
            nameLabel.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 15),
            nameLabel.leadingAnchor.constraint(equalTo: profileCard.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: profileCard.trailingAnchor, constant: -20),
            
            // Username Label
            usernameLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 5),
            usernameLabel.leadingAnchor.constraint(equalTo: profileCard.leadingAnchor, constant: 20),
            usernameLabel.trailingAnchor.constraint(equalTo: profileCard.trailingAnchor, constant: -20),
            
            // Phone Label
            phoneLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 10),
            phoneLabel.leadingAnchor.constraint(equalTo: profileCard.leadingAnchor, constant: 20),
            phoneLabel.trailingAnchor.constraint(equalTo: profileCard.trailingAnchor, constant: -20),
            phoneLabel.bottomAnchor.constraint(equalTo: profileCard.bottomAnchor, constant: -30),
            
            // Name TextField
            nameTextField.topAnchor.constraint(equalTo: profileCard.bottomAnchor, constant: 30),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            nameTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Username TextField
            usernameTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            usernameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            usernameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            usernameTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Phone TextField
            phoneTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 20),
            phoneTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            phoneTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            phoneTextField.heightAnchor.constraint(equalToConstant: 56),
            
            // Update Button
            updateButton.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 30),
            updateButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            updateButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            updateButton.heightAnchor.constraint(equalToConstant: 56),
            updateButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
//    private func setupNavigation() {
//        title = "Edit Profile"
//        navigationController?.navigationBar.tintColor = .black
//        navigationController?.navigationBar.barTintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
//        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.black]
//        
////        if #available(iOS 13.0, *) {
////            let appearance = UINavigationBarAppearance()
////            appearance.configureWithOpaqueBackground()
////            appearance.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.8)
////            appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
////            navigationController?.navigationBar.standardAppearance = appearance
////            navigationController?.navigationBar.scrollEdgeAppearance = appearance
////        }
//    }
    
    private func populateData() {
        nameLabel.text = userName
        usernameLabel.text = username
        phoneLabel.text = phone
        
        nameTextField.text = userName
        usernameTextField.text = username
        phoneTextField.text = phone
    }
    
    private func setupActions() {
        updateButton.addTarget(self, action: #selector(updateButtonTapped), for: .touchUpInside)
        
        // Add focus border color change
        nameTextField.delegate = self
        usernameTextField.delegate = self
        phoneTextField.delegate = self
    }
    
    private func createIconView(systemName: String) -> UIView {
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 56))
        let iconImageView = UIImageView(frame: CGRect(x: 15, y: 18, width: 20, height: 20))
        iconImageView.image = UIImage(systemName: systemName)
        iconImageView.tintColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        iconImageView.contentMode = .scaleAspectFit
        containerView.addSubview(iconImageView)
        return containerView
    }
    
    // MARK: - Actions
    @objc private func updateButtonTapped() {
        guard validateFields() else { return }
        updateProfile()
    }
    
    private func validateFields() -> Bool {
        guard let name = nameTextField.text?.trimmingCharacters(in: .whitespaces), !name.isEmpty else {
            showAlert(message: "Please enter name")
            return false
        }
        
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces), !username.isEmpty else {
            showAlert(message: "Please enter username")
            return false
        }
        
        guard let phone = phoneTextField.text?.trimmingCharacters(in: .whitespaces), !phone.isEmpty else {
            showAlert(message: "Please enter phone")
            return false
        }
        
        return true
    }
    
    private func updateProfile() {
        isLoading = true
        
        // ✅ Use the global AppConfig.baseURL
        guard let url = URL(string: "\(AppConfig.baseURL)api/edit_profile.php") else {
            showAlert(message: "Invalid URL")
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let parameters = [
            "id": userId,
            "name": nameTextField.text?.trimmingCharacters(in: .whitespaces) ?? "",
            "username": usernameTextField.text?.trimmingCharacters(in: .whitespaces) ?? "",
            "phone": phoneTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        ]
        
        request.httpBody = parameters.percentEncoded()
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self?.showAlert(message: "No data received")
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let status = json["status"] as? String {
                        
                        if status == "success" {
                            self?.showSuccessAndDismiss()
                        } else {
                            let message = json["message"] as? String ?? "Failed to update profile"
                            self?.showAlert(message: message)
                        }
                    }
                } catch {
                    self?.showAlert(message: "Failed to parse response")
                }
            }
        }.resume()
    }

    private func updateLoadingState() {
        if isLoading {
            loadingIndicator.startAnimating()
            scrollView.isHidden = true
            updateButton.isEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            scrollView.isHidden = false
            updateButton.isEnabled = true
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAndDismiss() {
        let alert = UIAlertController(title: nil, message: "Profile updated successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension EditProfileViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor
        textField.layer.borderWidth = 2
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor
        textField.layer.borderWidth = 1
    }
}

// MARK: - Dictionary Extension for URL Encoding
extension Dictionary {
    func percentEncoded() -> Data? {
        return map { key, value in
            let escapedKey = "\(key)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            let escapedValue = "\(value)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            return "\(escapedKey)=\(escapedValue)"
        }
        .joined(separator: "&")
        .data(using: .utf8)
    }
}
