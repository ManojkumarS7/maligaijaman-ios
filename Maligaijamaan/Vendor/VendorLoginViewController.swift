

import UIKit
import Security

class VendorLoginViewController: UIViewController {
    
    // MARK: - Properties
    private let returnToProductPage: Bool
    private var isLoading = false
    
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
    
    private let headerContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 40
        view.layer.shadowColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0).cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 5)
        view.layer.shadowRadius = 10
        view.layer.shadowOpacity = 0.3
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "cart.fill")
        iv.tintColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let appNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Maligaijaman"
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.text = "Vendor Login"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign in to continue"
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let formContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.shadowColor = UIColor.systemGray2.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 10)
        view.layer.shadowRadius = 20
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let emailTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Email Address"
        tf.keyboardType = .emailAddress
        tf.autocorrectionType = .no
        tf.autocapitalizationType = .none
        tf.borderStyle = .none
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let emailContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray4.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let emailIconView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "envelope")
        iv.tintColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let passwordTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Password"
        tf.isSecureTextEntry = true
        tf.borderStyle = .none
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let passwordContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.systemGray4.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let passwordIconView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "lock")
        iv.tintColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private lazy var togglePasswordButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        btn.tintColor = .systemGray
        btn.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var forgotPasswordButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Forgot Password?", for: .normal)
        btn.setTitleColor(UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0), for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.addTarget(self, action: #selector(forgotPasswordTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var loginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Login", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        btn.layer.cornerRadius = 12
        btn.layer.shadowColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 0.3).cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 5)
        btn.layer.shadowRadius = 5
        btn.layer.shadowOpacity = 1.0
        btn.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let orLabel: UILabel = {
        let label = UILabel()
        label.text = "Or continue with"
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .systemGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var phoneLoginButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(" Login with Phone", for: .normal)
        btn.setImage(UIImage(systemName: "phone.fill"), for: .normal)
        btn.setTitleColor(UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0), for: .normal)
        btn.tintColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.layer.cornerRadius = 12
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor
        btn.addTarget(self, action: #selector(phoneLoginTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let signupLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Initialization
    init(returnToProductPage: Bool = false) {
        self.returnToProductPage = returnToProductPage
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        setupKeyboardHandling()
        setupSignupLabel()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Add gradient header
        setupGradientHeader()
        
        // Add all subviews
        contentView.addSubview(headerContainerView)
        headerContainerView.addSubview(logoContainer)
        logoContainer.addSubview(logoImageView)
        headerContainerView.addSubview(appNameLabel)
        
        contentView.addSubview(welcomeLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(formContainerView)
        
        // Email field
        formContainerView.addSubview(emailContainerView)
        emailContainerView.addSubview(emailIconView)
        emailContainerView.addSubview(emailTextField)
        
        // Password field
        formContainerView.addSubview(passwordContainerView)
        passwordContainerView.addSubview(passwordIconView)
        passwordContainerView.addSubview(passwordTextField)
        passwordContainerView.addSubview(togglePasswordButton)
        
        formContainerView.addSubview(forgotPasswordButton)
        formContainerView.addSubview(loginButton)
        loginButton.addSubview(activityIndicator)
        
        contentView.addSubview(orLabel)
        contentView.addSubview(phoneLoginButton)
        contentView.addSubview(signupLabel)
        
        setupConstraints()
    }
    
    private func setupGradientHeader() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0).cgColor,
            UIColor(red: 0.20, green: 0.65, blue: 0.20, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        gradientLayer.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height * 0.25)
        
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: gradientLayer.frame.width, y: 0))
        path.addLine(to: CGPoint(x: gradientLayer.frame.width, y: gradientLayer.frame.height - 40))
        path.addQuadCurve(to: CGPoint(x: 0, y: gradientLayer.frame.height - 40),
                         controlPoint: CGPoint(x: gradientLayer.frame.width / 2, y: gradientLayer.frame.height + 20))
        path.close()
        
        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        gradientLayer.mask = maskLayer
        
        headerContainerView.layer.addSublayer(gradientLayer)
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.barTintColor = UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
    }
    
    private func setupSignupLabel() {
        let text = "Don't have an account? Sign Up"
        let attributedString = NSMutableAttributedString(string: text)
        
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.systemGray
        ]
        
        let signupAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor(red: 0.13, green: 0.59, blue: 0.13, alpha: 1.0)
        ]
        
        attributedString.addAttributes(normalAttributes, range: NSRange(location: 0, length: 23))
        attributedString.addAttributes(signupAttributes, range: NSRange(location: 23, length: 7))
        
        signupLabel.attributedText = attributedString
        signupLabel.isUserInteractionEnabled = true
        signupLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(signupTapped)))
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header Container
            headerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerContainerView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.25),
            
            // Logo Container
            logoContainer.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            logoContainer.centerYAnchor.constraint(equalTo: headerContainerView.centerYAnchor, constant: -20),
            logoContainer.widthAnchor.constraint(equalToConstant: 80),
            logoContainer.heightAnchor.constraint(equalToConstant: 80),
            
            // Logo ImageView
            logoImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: logoContainer.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 40),
            logoImageView.heightAnchor.constraint(equalToConstant: 40),
            
            // App Name Label
            appNameLabel.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 16),
            appNameLabel.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            
            // Welcome Label
            welcomeLabel.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 40),
            welcomeLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // Subtitle Label
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // Form Container
            formContainerView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 40),
            formContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            formContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            // Email Container
            emailContainerView.topAnchor.constraint(equalTo: formContainerView.topAnchor, constant: 24),
            emailContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 24),
            emailContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -24),
            emailContainerView.heightAnchor.constraint(equalToConstant: 50),
            
            // Email Icon
            emailIconView.leadingAnchor.constraint(equalTo: emailContainerView.leadingAnchor, constant: 16),
            emailIconView.centerYAnchor.constraint(equalTo: emailContainerView.centerYAnchor),
            emailIconView.widthAnchor.constraint(equalToConstant: 20),
            emailIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // Email TextField
            emailTextField.leadingAnchor.constraint(equalTo: emailIconView.trailingAnchor, constant: 12),
            emailTextField.trailingAnchor.constraint(equalTo: emailContainerView.trailingAnchor, constant: -16),
            emailTextField.centerYAnchor.constraint(equalTo: emailContainerView.centerYAnchor),
            
            // Password Container
            passwordContainerView.topAnchor.constraint(equalTo: emailContainerView.bottomAnchor, constant: 20),
            passwordContainerView.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 24),
            passwordContainerView.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -24),
            passwordContainerView.heightAnchor.constraint(equalToConstant: 50),
            
            // Password Icon
            passwordIconView.leadingAnchor.constraint(equalTo: passwordContainerView.leadingAnchor, constant: 16),
            passwordIconView.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            passwordIconView.widthAnchor.constraint(equalToConstant: 20),
            passwordIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // Password TextField
            passwordTextField.leadingAnchor.constraint(equalTo: passwordIconView.trailingAnchor, constant: 12),
            passwordTextField.trailingAnchor.constraint(equalTo: togglePasswordButton.leadingAnchor, constant: -8),
            passwordTextField.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            
            // Toggle Password Button
            togglePasswordButton.trailingAnchor.constraint(equalTo: passwordContainerView.trailingAnchor, constant: -16),
            togglePasswordButton.centerYAnchor.constraint(equalTo: passwordContainerView.centerYAnchor),
            togglePasswordButton.widthAnchor.constraint(equalToConstant: 24),
            togglePasswordButton.heightAnchor.constraint(equalToConstant: 24),
            
            // Forgot Password Button
            forgotPasswordButton.topAnchor.constraint(equalTo: passwordContainerView.bottomAnchor, constant: 16),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -24),
            
            // Login Button
            loginButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 20),
            loginButton.leadingAnchor.constraint(equalTo: formContainerView.leadingAnchor, constant: 24),
            loginButton.trailingAnchor.constraint(equalTo: formContainerView.trailingAnchor, constant: -24),
            loginButton.heightAnchor.constraint(equalToConstant: 50),
            loginButton.bottomAnchor.constraint(equalTo: formContainerView.bottomAnchor, constant: -24),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: loginButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: loginButton.centerYAnchor),
            
            // Or Label
            orLabel.topAnchor.constraint(equalTo: formContainerView.bottomAnchor, constant: 30),
            orLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // Phone Login Button
            phoneLoginButton.topAnchor.constraint(equalTo: orLabel.bottomAnchor, constant: 20),
            phoneLoginButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            phoneLoginButton.heightAnchor.constraint(equalToConstant: 44),
            phoneLoginButton.widthAnchor.constraint(equalToConstant: 200),
            
            // Signup Label
            signupLabel.topAnchor.constraint(equalTo: phoneLoginButton.bottomAnchor, constant: 30),
            signupLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            signupLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
        ])
    }
    
    private func setupKeyboardHandling() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: - Actions
    @objc private func togglePasswordVisibility() {
        passwordTextField.isSecureTextEntry.toggle()
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        togglePasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @objc private func forgotPasswordTapped() {
        let forgotPasswordVC = ForgotPasswordViewController()
        navigationController?.pushViewController(forgotPasswordVC, animated: true)
    }
    
    @objc private func loginTapped() {
        guard !isLoading else { return }
        login()
    }
    
    @objc private func phoneLoginTapped() {
        let phoneAuthVC = VendorPhoneAuthViewController()
        navigationController?.pushViewController(phoneAuthVC, animated: true)
    }
    
    @objc private func signupTapped() {
        let signupVC = VendorSignupViewController()
        navigationController?.pushViewController(signupVC, animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardFrame.height, right: 0)
        scrollView.contentInset = contentInset
        scrollView.scrollIndicatorInsets = contentInset
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
    }
        private func login() {
            isLoading = true
    
            guard let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  let password = passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !email.isEmpty, !password.isEmpty else {
                showAlert(message: "Please fill all fields")
                isLoading = false
                return
            }
    
            // Prepare request
            guard let url = URL(string: "\(AppConfig.baseURL)api/vendor_signin.php") else {
                showAlert(message: "Invalid URL")
                isLoading = false
                return
            }
    
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    
            let requestBody = "username=\(email)&password=\(password)"
            request.httpBody = requestBody.data(using: .utf8)
    
            // Make request
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    self?.isLoading = false
    
                    if let error = error {
                        self?.showAlert(message: "Login error: \(error.localizedDescription)")
                        return
                    }
    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        self?.showAlert(message: "Invalid response")
                        return
                    }
    
                    if httpResponse.statusCode == 200 {
                        guard let data = data else {
                            self?.showAlert(message: "No data received")
                            return
                        }
    
                        do {
                            // Print raw response for debugging
                            if let rawString = String(data: data, encoding: .utf8) {
                                print("Raw Response: \(rawString)")
                            }

                            if let responseData = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                                print("Parsed JSON: \(responseData)")

                                if let message = responseData["message"] as? String, message == "Login successful" {
                                    
                                    if let jwt = responseData["jwt"] as? String {
                                        print("JWT: \(jwt)")
                                        UserDefaults.standard.set(jwt, forKey: "jwt")
                                    } else {
                                        print("JWT not found in response")
                                    }

                                    if let secretKey = responseData["secretkey"] as? String {
                                        print("Secret Key: \(secretKey)")
                                        UserDefaults.standard.set(secretKey, forKey: "key")
                                    } else {
                                        print("Secret Key not found in response")
                                    }

                                    if let vendorid = responseData["id"] as? Int {
                                        print("Vendor ID: \(vendorid)")
                                        UserDefaults.standard.set("\(vendorid)", forKey: "vendor_id") // store as String
                                    } else if let vendorid = responseData["id"] as? String {
                                        print("Vendor ID: \(vendorid)")
                                        UserDefaults.standard.set(vendorid, forKey: "vendor_id")
                                    } else {
                                        print("Vendor ID not found in response")
                                    }


                                    UserDefaults.standard.synchronize()
                                    self?.navigateToVendorDashboard()
                                } else {
                                    let errorMessage = responseData["message"] as? String ?? "Login failed"
                                    self?.showAlert(message: errorMessage)
                                }
                            }
                        } catch {
                            self?.showAlert(message: "Error parsing response: \(error.localizedDescription)")
                        
                        }
                    } else {
                        self?.showAlert(message: "Server error: \(httpResponse.statusCode)")
                    }
                }
            }.resume()
        }

        private func navigateToVendorDashboard() {
            // Replace with your AdminDashboard view controller
            let adminDashboard = VendorDashboardViewController()
            let navController = UINavigationController(rootViewController: adminDashboard)
            navController.modalPresentationStyle = .fullScreen
    
            // Replace the current navigation stack
            if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
                sceneDelegate.window?.rootViewController = navController
            }
        }
    
    private func resetLoadingState() {
        isLoading = false
        loginButton.setTitle("Login", for: .normal)
        activityIndicator.stopAnimating()
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

