import UIKit


// MARK: - Main Signup View Controller
class SignupViewController: UIViewController {
    
    // MARK: - Properties
    private let defaults = UserDefaults.standard
    private var isLoading = false
    private var otpSent = false
    private var storedOtp = ""
    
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
    
    private let headerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 35
        view.layer.shadowColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0).cgColor
        view.layer.shadowOpacity = 0.3
        view.layer.shadowOffset = CGSize(width: 0, height: 5)
        view.layer.shadowRadius = 10
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.image = UIImage(systemName: "cart.fill")
        iv.tintColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Create Account"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()
    
    private let welcomeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Join Maligaijaman"
        label.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        label.textColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Create your account to get started"
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .systemGray
        label.textAlignment = .center
        return label
    }()
    
    private let formContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.shadowColor = UIColor.gray.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 10)
        view.layer.shadowRadius = 20
        return view
    }()
    
    private lazy var nameTextField: UITextField = {
        let tf = createTextField(placeholder: "Full Name", icon: "person")
        tf.autocapitalizationType = .words
        return tf
    }()
    
    private lazy var emailTextField: UITextField = {
        let tf = createTextField(placeholder: "Email Address", icon: "envelope")
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        return tf
    }()
    
    private lazy var phoneTextField: UITextField = {
        let tf = createTextField(placeholder: "Phone Number", icon: "phone")
        tf.keyboardType = .phonePad
        return tf
    }()
    
    private lazy var passwordTextField: UITextField = {
        let tf = createTextField(placeholder: "Password", icon: "lock")
        tf.isSecureTextEntry = true
        return tf
    }()
    
    private let togglePasswordButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setImage(UIImage(systemName: "eye.slash"), for: .normal)
        btn.tintColor = .systemGray
        return btn
    }()
    
    private let sendOtpButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle("Send OTP", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        btn.backgroundColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        btn.layer.shadowColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 0.3).cgColor
        btn.layer.shadowOpacity = 1
        btn.layer.shadowOffset = CGSize(width: 0, height: 3)
        btn.layer.shadowRadius = 5
        return btn
    }()
    
    private let otpStackView: UIStackView = {
        let sv = UIStackView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .vertical
        sv.spacing = 16
        sv.isHidden = true
        return sv
    }()
    
    private let otpLabel: UILabel = {
        let label = UILabel()
        label.text = "Enter OTP sent to your email"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray
        label.textAlignment = .center
        return label
    }()
    
    private let otpFieldsStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.distribution = .fillEqually
        sv.spacing = 8
        return sv
    }()
    
    private var otpTextFields: [UITextField] = []
    
    private let signupButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle("Create Account", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        btn.backgroundColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        btn.layer.shadowColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 0.3).cgColor
        btn.layer.shadowOpacity = 1
        btn.layer.shadowOffset = CGSize(width: 0, height: 3)
        btn.layer.shadowRadius = 5
        return btn
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let loginPromptLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        setupOtpFields()
        setupLoginPrompt()
        setupKeyboardHandling()
        
        // Tap to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.98, green: 0.98, blue: 0.98, alpha: 1.0)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        setupHeader()
        setupForm()
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func setupHeader() {
        contentView.addSubview(headerView)
        headerView.addSubview(logoContainer)
        logoContainer.addSubview(logoImageView)
        headerView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 180),
            
            logoContainer.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            logoContainer.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 40),
            logoContainer.widthAnchor.constraint(equalToConstant: 70),
            logoContainer.heightAnchor.constraint(equalToConstant: 70),
            
            logoImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: logoContainer.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 35),
            logoImageView.heightAnchor.constraint(equalToConstant: 35),
            
            titleLabel.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor)
        ])
        
        // Add gradient after layout
        DispatchQueue.main.async {
            self.addGradientToHeader()
        }
    }
    
    private func addGradientToHeader() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0).cgColor,
            UIColor(red: 0.2, green: 0.7, blue: 0.2, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 180)
        
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: UIScreen.main.bounds.width, y: 0))
        path.addLine(to: CGPoint(x: UIScreen.main.bounds.width, y: 140))
        path.addQuadCurve(to: CGPoint(x: 0, y: 140), controlPoint: CGPoint(x: UIScreen.main.bounds.width / 2, y: 180))
        path.close()
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.path = path.cgPath
        gradientLayer.mask = shapeLayer
        
        headerView.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupForm() {
        contentView.addSubview(welcomeLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(formContainer)
        contentView.addSubview(loginPromptLabel)
        
        formContainer.addSubview(nameTextField)
        formContainer.addSubview(emailTextField)
        formContainer.addSubview(phoneTextField)
        formContainer.addSubview(passwordTextField)
        formContainer.addSubview(togglePasswordButton)
        formContainer.addSubview(sendOtpButton)
        formContainer.addSubview(activityIndicator)
        formContainer.addSubview(otpStackView)
        
        otpStackView.addArrangedSubview(otpLabel)
        otpStackView.addArrangedSubview(otpFieldsStackView)
        otpStackView.addArrangedSubview(signupButton)
        
        NSLayoutConstraint.activate([
            welcomeLabel.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 20),
            welcomeLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            subtitleLabel.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            formContainer.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 30),
            formContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            formContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            nameTextField.topAnchor.constraint(equalTo: formContainer.topAnchor, constant: 24),
            nameTextField.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            nameTextField.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            nameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            emailTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            emailTextField.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            emailTextField.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            
            phoneTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            phoneTextField.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            phoneTextField.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            phoneTextField.heightAnchor.constraint(equalToConstant: 50),
            
            passwordTextField.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 20),
            passwordTextField.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            passwordTextField.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            togglePasswordButton.centerYAnchor.constraint(equalTo: passwordTextField.centerYAnchor),
            togglePasswordButton.trailingAnchor.constraint(equalTo: passwordTextField.trailingAnchor, constant: -12),
            togglePasswordButton.widthAnchor.constraint(equalToConstant: 30),
            togglePasswordButton.heightAnchor.constraint(equalToConstant: 30),
            
            sendOtpButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 30),
            sendOtpButton.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            sendOtpButton.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            sendOtpButton.heightAnchor.constraint(equalToConstant: 50),
            sendOtpButton.bottomAnchor.constraint(equalTo: formContainer.bottomAnchor, constant: -24),
            
            activityIndicator.centerXAnchor.constraint(equalTo: sendOtpButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: sendOtpButton.centerYAnchor),
            
            otpStackView.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 16),
            otpStackView.leadingAnchor.constraint(equalTo: formContainer.leadingAnchor, constant: 24),
            otpStackView.trailingAnchor.constraint(equalTo: formContainer.trailingAnchor, constant: -24),
            otpStackView.bottomAnchor.constraint(equalTo: formContainer.bottomAnchor, constant: -24),
            
            otpFieldsStackView.heightAnchor.constraint(equalToConstant: 50),
            signupButton.heightAnchor.constraint(equalToConstant: 50),
            
            loginPromptLabel.topAnchor.constraint(equalTo: formContainer.bottomAnchor, constant: 30),
            loginPromptLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loginPromptLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            loginPromptLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            loginPromptLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupOtpFields() {
        for i in 0..<6 {
            let textField = UITextField()
            textField.translatesAutoresizingMaskIntoConstraints = false
            textField.textAlignment = .center
            textField.keyboardType = .numberPad
            textField.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
            textField.layer.cornerRadius = 10
            textField.layer.borderWidth = 1
            textField.layer.borderColor = UIColor.systemGray4.cgColor
            textField.tag = i
            textField.delegate = self
            textField.addTarget(self, action: #selector(otpTextFieldDidChange(_:)), for: .editingChanged)
            
            otpTextFields.append(textField)
            otpFieldsStackView.addArrangedSubview(textField)
        }
    }
    
    private func setupLoginPrompt() {
        let text = "Already have an account? Login"
        let attributedString = NSMutableAttributedString(string: text)
        
        attributedString.addAttribute(.foregroundColor, value: UIColor.systemGray, range: NSRange(location: 0, length: 25))
        attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 14), range: NSRange(location: 0, length: 25))
        
        attributedString.addAttribute(.foregroundColor, value: UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0), range: NSRange(location: 25, length: 5))
        attributedString.addAttribute(.font, value: UIFont.systemFont(ofSize: 14, weight: .semibold), range: NSRange(location: 25, length: 5))
        
        loginPromptLabel.attributedText = attributedString
        loginPromptLabel.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(loginTapped))
        loginPromptLabel.addGestureRecognizer(tapGesture)
    }
    
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: - TextField Factory
    private func createTextField(placeholder: String, icon: String) -> UITextField {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = placeholder
        textField.borderStyle = .none
        textField.layer.cornerRadius = 12
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        textField.font = UIFont.systemFont(ofSize: 16)
        
        // Left icon
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        iconView.contentMode = .scaleAspectFit
        
        let iconContainerView = UIView(frame: CGRect(x: 0, y: 0, width: 45, height: 30))
        iconView.frame = CGRect(x: 12, y: 5, width: 20, height: 20)
        iconContainerView.addSubview(iconView)
        
        textField.leftView = iconContainerView
        textField.leftViewMode = .always
        
        // Padding
        textField.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        textField.rightViewMode = .always
        
        textField.delegate = self
        
        return textField
    }
    
    // MARK: - Actions
    private func setupActions() {
        sendOtpButton.addTarget(self, action: #selector(sendOtpTapped), for: .touchUpInside)
        signupButton.addTarget(self, action: #selector(signupTapped), for: .touchUpInside)
        togglePasswordButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
    }
    
    @objc private func sendOtpTapped() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespaces), !email.isEmpty else {
            showAlert(message: "Email cannot be empty")
            return
        }
        
        sendOtp(email: email)
    }
    
    @objc private func signupTapped() {
        verifyOtpAndSignup()
    }
    
    @objc private func togglePasswordVisibility() {
        passwordTextField.isSecureTextEntry.toggle()
        let imageName = passwordTextField.isSecureTextEntry ? "eye.slash" : "eye"
        togglePasswordButton.setImage(UIImage(systemName: imageName), for: .normal)
    }
    
    @objc private func loginTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func otpTextFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text, text.count == 1 else {
            return
        }
        
        let index = textField.tag
        if index < otpTextFields.count - 1 {
            otpTextFields[index + 1].becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
    }
    
    // MARK: - Keyboard Handling
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            return
        }
        
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardSize.height + 20, right: 0)
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
    }
    
    // MARK: - API Calls
    private func sendOtp(email: String) {
        setLoading(true)
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/signinotp.php") else {
            showAlert(message: "Invalid URL")
            setLoading(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "email=\(email)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.setLoading(false)
                
                if let error = error {
                    self.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self.showAlert(message: "No data received")
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("OTP Response: \(json)")
                        
                        if let otp = json["otp"] as? String {
                            self.storedOtp = otp
//                            self.keychain.set(otp, forKey: "otp")
                            UserDefaults.standard.set(otp, forKey: "otp")
                            print("OTP received: \(otp)")
                            
                            self.otpSent = true
                            self.sendOtpButton.isHidden = true
                            self.otpStackView.isHidden = false
                            
                            let message = json["message"] as? String ?? "Success"
                            self.showSuccess(message: "OTP Sent: \(message)")
                        } else if let error = json["error"] as? String {
                            self.showAlert(message: "Error: \(error)")
                        } else {
                            self.showAlert(message: "Error: OTP not received from server")
                        }
                    }
                } catch {
                    self.showAlert(message: "Error parsing response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func verifyOtpAndSignup() {
        let enteredOtp = otpTextFields.map { $0.text ?? "" }.joined()
        
        guard !enteredOtp.isEmpty else {
            showAlert(message: "OTP cannot be empty")
            return
        }
        
        guard enteredOtp.count == 6 else {
            showAlert(message: "Please enter complete 6-digit OTP")
            return
        }
        
        guard let storedOtp = defaults.string(forKey: "otp") else  {
            showAlert(message: "OTP not found. Please request a new OTP.")
            return
        }
        
        if enteredOtp == storedOtp {
            signupUser()
        } else {
            showAlert(message: "Invalid OTP")
        }
    }
    
    private func signupUser() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespaces),
              let password = passwordTextField.text?.trimmingCharacters(in: .whitespaces),
              let name = nameTextField.text?.trimmingCharacters(in: .whitespaces),
              !email.isEmpty, !password.isEmpty, !name.isEmpty else {
            showAlert(message: "Please fill all required fields")
            return
        }
        
        let phone = phoneTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        
        setLoading(true)
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/signupapi.php") else {
            showAlert(message: "Invalid URL")
            setLoading(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        let parameters = [
            "name": name,
            "email": email,
            "password": password,
            "phone": phone
        ]
        
        for (key, value) in parameters {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.setLoading(false)
                
                if let error = error {
                    self.showAlert(message: "Signup error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self.showAlert(message: "Invalid response")
                    return
                }
                
                print("Status code: \(httpResponse.statusCode)")
                
                guard let data = data else {
                    self.showAlert(message: "No data received")
                    return
                }
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Response body: \(responseString)")
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("Parsed response: \(json)")
                        
                        if let message = json["message"] as? String,
                           (message == "User registered successfully" || message == "Signup successful") {
                            
                            // Store JWT token if available
                            if let jwt = json["jwt"] as? String {
                                self.defaults.set(jwt, forKey: "jwt")
                                print("JWT token stored")
                            }
                            
                            // Store secret key if available
                            if let secretKey = json["secretkey"] as? String {
                                self.defaults.set(secretKey, forKey: "key")
                                print("Secret key stored")
                            }
                            
                            self.showSuccess(message: "Signup successful!") {
                                self.navigationController?.popViewController(animated: true)
                            }
                        } else {
                            let errorMessage = json["message"] as? String ?? json["error"] as? String ?? "Signup failed"
                            self.showAlert(message: errorMessage)
                        }
                    }
                } catch {
                    self.showAlert(message: "Error parsing response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    // MARK: - Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading {
            activityIndicator.startAnimating()
            sendOtpButton.setTitle("", for: .normal)
            signupButton.setTitle("", for: .normal)
            sendOtpButton.isEnabled = false
            signupButton.isEnabled = false
        } else {
            activityIndicator.stopAnimating()
            sendOtpButton.setTitle("Send OTP", for: .normal)
            signupButton.setTitle("Create Account", for: .normal)
            sendOtpButton.isEnabled = true
            signupButton.isEnabled = true
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        // Style the alert
        alert.view.tintColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        
        present(alert, animated: true)
    }
    
    private func showSuccess(message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        
        // Style the alert
        alert.view.tintColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0)
        
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension SignupViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor(red: 0.13, green: 0.55, blue: 0.13, alpha: 1.0).cgColor
        textField.layer.borderWidth = 2
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        textField.layer.borderWidth = 1
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameTextField:
            emailTextField.becomeFirstResponder()
        case emailTextField:
            phoneTextField.becomeFirstResponder()
        case phoneTextField:
            passwordTextField.becomeFirstResponder()
        case passwordTextField:
            textField.resignFirstResponder()
            if !otpSent {
                sendOtpTapped()
            }
        default:
            textField.resignFirstResponder()
        }
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // For OTP fields, only allow single digit
        if otpTextFields.contains(textField) {
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            
            // Only allow numbers and max 1 character
            if updatedText.count > 1 {
                return false
            }
            
            if !string.isEmpty && !CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string)) {
                return false
            }
        }
        
        return true
    }
}

// MARK: - Data Extension
//extension Data {
//    mutating func append(_ string: String) {
//        if let data = string.data(using: .utf8) {
//            append(data)
//        }
//    }
//}
