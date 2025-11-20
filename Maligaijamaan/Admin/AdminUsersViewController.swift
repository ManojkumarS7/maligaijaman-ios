//
//  AdminUsersViewController.swift
//  Maligaijamaan
//
//  Created by mano on 05/10/25.
//

import UIKit

// MARK: - User Model
struct User: Codable {
    let name: String?
    let email: String?
    let phone: String?
    
    var displayName: String {
        return name ?? ""
    }
    
    var displayEmail: String {
        return email ?? ""
    }
    
    var displayPhone: String {
        return phone ?? ""
    }
    
    var avatarLetter: String {
        return displayName.isEmpty ? "?" : String(displayName.prefix(1)).uppercased()
    }
}

// MARK: - AdminUsersViewController
class AdminUsersViewController: UIViewController {
    
    // MARK: - Properties
    private var users: [User] = []
    private var isLoading = false
    
    private let brandColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    
    // MARK: - UI Components
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        table.separatorStyle = .none
        table.delegate = self
        table.dataSource = self
        table.register(UserCell.self, forCellReuseIdentifier: "UserCell")
        table.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        return table
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.color = brandColor
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var refreshControl: UIRefreshControl = {
        let refresh = UIRefreshControl()
        refresh.tintColor = brandColor
        refresh.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        return refresh
    }()
    
    private lazy var floatingButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = brandColor
        button.setImage(UIImage(systemName: "plus"), for: .normal)
        button.tintColor = .white
        button.layer.cornerRadius = 28
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.3
        button.layer.shadowRadius = 4
        button.addTarget(self, action: #selector(addUserTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchUsers()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Users"
        view.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        
        // Navigation bar styling
        navigationController?.navigationBar.barTintColor = brandColor
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 17)
        ]
        navigationController?.navigationBar.isTranslucent = false
        
        // Add subviews
        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        view.addSubview(floatingButton)
        
        tableView.refreshControl = refreshControl
        
        // Constraints
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            floatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            floatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            floatingButton.widthAnchor.constraint(equalToConstant: 56),
            floatingButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    // MARK: - API
    private func fetchUsers() {
        guard !isLoading else { return }
        
        isLoading = true
        if users.isEmpty {
            activityIndicator.startAnimating()
        }
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/user_list.php") else {
            showError("Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.activityIndicator.stopAnimating()
                self.refreshControl.endRefreshing()
                
                if let error = error {
                    self.showError("Failed to fetch users: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self.showError("No data received")
                    return
                }
                
                do {
                    let decodedUsers = try JSONDecoder().decode([User].self, from: data)
                    self.users = decodedUsers
                    self.tableView.reloadData()
                } catch {
                    self.showError("Failed to decode users: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    // MARK: - Actions
    @objc private func handleRefresh() {
        fetchUsers()
    }
    
    @objc private func addUserTapped() {
        let addUserVC = AddUserViewController()
//        addUserVC.delegate = self
        let navController = UINavigationController(rootViewController: addUserVC)
        present(navController, animated: true)
    }
    
    // MARK: - Helpers
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccess(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
}

// MARK: - UITableViewDelegate & DataSource
extension AdminUsersViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell", for: indexPath) as! UserCell
        cell.configure(with: users[indexPath.row], brandColor: brandColor)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let userDetailVC = UserDetailViewController(user: users[indexPath.row])
        userDetailVC.delegate = self
        navigationController?.pushViewController(userDetailVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - AddUserDelegate
extension AdminUsersViewController: AddUserDelegate {
    func didAddUser() {
        fetchUsers()
        showSuccess("User list updated successfully")
    }
}

// MARK: - UserDetailDelegate
extension AdminUsersViewController: UserDetailDelegate {
    func didUpdateUser() {
        fetchUsers()
    }
}

// MARK: - UserCell
class UserCell: UITableViewCell {
    
    private let cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.1
        view.layer.shadowRadius = 3
        return view
    }()
    
    private let avatarView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 24
        return view
    }()
    
    private let avatarLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .boldSystemFont(ofSize: 18)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = UIColor(white: 0.3, alpha: 1.0)
        return label
    }()
    
    private let phoneLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor(white: 0.2, alpha: 1.0)
        label.textAlignment = .right
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(cardView)
        cardView.addSubview(avatarView)
        avatarView.addSubview(avatarLabel)
        cardView.addSubview(nameLabel)
        cardView.addSubview(emailLabel)
        cardView.addSubview(phoneLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            avatarView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            avatarView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 48),
            avatarView.heightAnchor.constraint(equalToConstant: 48),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            
            nameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 16),
            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: phoneLabel.leadingAnchor, constant: -8),
            
            emailLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            emailLabel.trailingAnchor.constraint(lessThanOrEqualTo: phoneLabel.leadingAnchor, constant: -8),
            
            phoneLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            phoneLabel.centerYAnchor.constraint(equalTo: cardView.centerYAnchor)
        ])
    }
    
    func configure(with user: User, brandColor: UIColor) {
        avatarView.backgroundColor = brandColor
        avatarLabel.text = user.avatarLetter
        nameLabel.text = user.displayName
        nameLabel.textColor = brandColor
        emailLabel.text = user.displayEmail
        phoneLabel.text = user.displayPhone
        
        // Add border to card
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = brandColor.withAlphaComponent(0.3).cgColor
    }
}

// MARK: - Protocols
protocol AddUserDelegate: AnyObject {
    func didAddUser()
}

protocol UserDetailDelegate: AnyObject {
    func didUpdateUser()
}

//// MARK: - Placeholder ViewControllers
//class AddUserViewController: UIViewController {
//    weak var delegate: AddUserDelegate?
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        view.backgroundColor = .white
//        title = "Add User"
//        
//        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(dismissVC))
//        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveUser))
//    }
//    
//    @objc private func dismissVC() {
//        dismiss(animated: true)
//    }
//    
//    @objc private func saveUser() {
//        // Implement save logic
//        delegate?.didAddUser()
//        dismiss(animated: true)
//    }
//}
//

// MARK: - UserDetailViewController
class UserDetailViewController: UIViewController {
    
    weak var delegate: UserDetailDelegate?
    private let user: User
    private let brandColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    private var isLoading = false
    
    // Text Fields
    private lazy var nameTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.text = user.displayName
        return tf
    }()
    
    private lazy var emailTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.text = user.name ?? user.email ?? ""
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        return tf
    }()
    
    private lazy var phoneTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.text = user.displayPhone
        tf.keyboardType = .phonePad
        return tf
    }()
    
    private lazy var passwordTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.isSecureTextEntry = true
        tf.placeholder = "Leave empty to keep current"
        return tf
    }()
    
    private lazy var scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.1
        view.layer.shadowRadius = 4
        return view
    }()
    
    private lazy var updateButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = brandColor
        button.setTitle("Update", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 12
        button.addTarget(self, action: #selector(updateUserTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupKeyboardDismissal()
    }
    
    private func setupUI() {
        title = "User Details"
        view.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        
        navigationController?.navigationBar.barTintColor = brandColor
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 17)
        ]
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .trash,
            target: self,
            action: #selector(deleteUserTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = .white
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(cardView)
        
        let nameContainer = createInputContainer(
            label: "Name",
            icon: UIImage(systemName: "person"),
            textField: nameTextField
        )
        let emailContainer = createInputContainer(
            label: "Email",
            icon: UIImage(systemName: "envelope"),
            textField: emailTextField
        )
        let phoneContainer = createInputContainer(
            label: "Phone",
            icon: UIImage(systemName: "phone"),
            textField: phoneTextField
        )
        let passwordContainer = createInputContainer(
            label: "Password",
            icon: UIImage(systemName: "lock"),
            textField: passwordTextField
        )
        
        cardView.addSubview(nameContainer)
        cardView.addSubview(emailContainer)
        cardView.addSubview(phoneContainer)
        cardView.addSubview(passwordContainer)
        cardView.addSubview(updateButton)
        updateButton.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            nameContainer.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            nameContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            nameContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            emailContainer.topAnchor.constraint(equalTo: nameContainer.bottomAnchor, constant: 16),
            emailContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            emailContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            phoneContainer.topAnchor.constraint(equalTo: emailContainer.bottomAnchor, constant: 16),
            phoneContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            phoneContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            passwordContainer.topAnchor.constraint(equalTo: phoneContainer.bottomAnchor, constant: 16),
            passwordContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            passwordContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            updateButton.topAnchor.constraint(equalTo: passwordContainer.bottomAnchor, constant: 30),
            updateButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            updateButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            updateButton.heightAnchor.constraint(equalToConstant: 50),
            updateButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20),
            
            activityIndicator.centerXAnchor.constraint(equalTo: updateButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: updateButton.centerYAnchor)
        ])
    }
    
    private func createInputContainer(label: String, icon: UIImage?, textField: UITextField) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .white
        container.layer.cornerRadius = 16
        container.layer.borderWidth = 1.2
        container.layer.borderColor = brandColor.withAlphaComponent(0.3).cgColor
        
        let iconView = UIImageView(image: icon)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = brandColor
        iconView.contentMode = .scaleAspectFit
        
        let labelView = UILabel()
        labelView.translatesAutoresizingMaskIntoConstraints = false
        labelView.text = label
        labelView.font = .systemFont(ofSize: 12, weight: .medium)
        labelView.textColor = brandColor
        
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        
        container.addSubview(iconView)
        container.addSubview(labelView)
        container.addSubview(textField)
        
        NSLayoutConstraint.activate([
            container.heightAnchor.constraint(equalToConstant: 70),
            
            iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),
            
            labelView.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            labelView.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            labelView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            
            textField.topAnchor.constraint(equalTo: labelView.bottomAnchor, constant: 4),
            textField.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            textField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            textField.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])
        
        return container
    }
    
    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func updateUserTapped() {
        guard !isLoading else { return }
        updateUser()
    }
    
    @objc private func deleteUserTapped() {
        showDeleteConfirmation()
    }
    
    private func updateUser() {
        //        guard let userId = user. else { return }
        
        isLoading = true
        updateButton.setTitle("", for: .normal)
        activityIndicator.startAnimating()
        updateButton.isEnabled = false
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/update_adminuser.php") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        let parameters: [String: String] = [
//            "id": userid,
            "name": nameTextField.text ?? "",
            "username": emailTextField.text ?? "",
            "phone": phoneTextField.text ?? "",
            "password": passwordTextField.text ?? ""
        ]
        
        for (key, value) in parameters {
            if key == "password" && value.isEmpty { continue }
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.activityIndicator.stopAnimating()
                self.updateButton.setTitle("Update", for: .normal)
                self.updateButton.isEnabled = true
                
                if let error = error {
                    self.showError("Failed to update user: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    self.showSuccess("User updated successfully")
                    self.delegate?.didUpdateUser()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.navigationController?.popViewController(animated: true)
                    }
                } else {
                    self.showError("Failed to update user")
                }
            }
        }.resume()
    }
    
//    private func deleteUser() {
//        guard let userId = user.id else { return }
//        guard let url = URL(string: "https://maligaijaman.rdegi.com/api/delete_user.php") else { return }
//        
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
//        
//        let body = "id=\(userId)"
////        request.httpBody = body.data(using: .utf8)
//        
//        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
//            guard let self = self else { return }
//            
//            DispatchQueue.main.async {
//                if let error = error {
//                    self.showError("Failed to delete user: \(error.localizedDescription)")
//                    return
//                }
//                
//                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
//                    self.showSuccess("User deleted successfully")
//                    self.delegate?.didUpdateUser()
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//                        self.navigationController?.popViewController(animated: true)
//                    }
//                } else {
//                    self.showError("Failed to delete user")
//                }
//            }
//        }.resume()
//    }
//    
    private func showDeleteConfirmation() {
        let alert = UIAlertController(
            title: "Delete User",
            message: "Are you sure you want to delete this user?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
//            self?.deleteUser()
        })
        
        present(alert, animated: true)
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccess(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle : .alert)
    }
}
