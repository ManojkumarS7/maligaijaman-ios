//
//  VendorPhoneAuthViewController.swift
//  Maligaijamaan
//
//  Created by mano on 02/11/25.
//


import UIKit

class VendorPhoneAuthViewController: UIViewController {
    
    // MARK: - Properties
    private var returnToProductPage: Bool = false
    private var otpSent: Bool = false
    private var isLoading: Bool = false
    private var generatedOtp: String?
    private var userResponse: [String: Any]?
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Card View
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowRadius = 16
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    // Header Icon
    private let headerIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "lock.shield.fill")
        imageView.tintColor = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 1.0) // #43A047
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    // Title Label
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 1.0)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // Text Fields Container
    private let textFieldContainer: UIView = {
        let view = UIView()
        return view
    }()
    
    // Phone TextField with improved styling
    private let phoneTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Enter your phone number"
        textField.borderStyle = .none
        textField.keyboardType = .phonePad
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.97, alpha: 1.0)
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 50))
        textField.leftViewMode = .always
        
        let phoneIcon = UIImageView(image: UIImage(systemName: "phone.fill"))
        phoneIcon.tintColor = .gray
        phoneIcon.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        phoneIcon.contentMode = .scaleAspectFit
        
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        iconContainer.addSubview(phoneIcon)
        phoneIcon.center = iconContainer.center
        
        textField.rightView = iconContainer
        textField.rightViewMode = .always
        
        return textField
    }()
    
    // OTP TextField with improved styling
    private let otpTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Enter OTP code"
        textField.borderStyle = .none
        textField.keyboardType = .numberPad
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.backgroundColor = UIColor(red: 0.97, green: 0.97, blue: 0.97, alpha: 1.0)
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 50))
        textField.leftViewMode = .always
        
        let lockIcon = UIImageView(image: UIImage(systemName: "lock.fill"))
        lockIcon.tintColor = .gray
        lockIcon.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        lockIcon.contentMode = .scaleAspectFit
        
        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        iconContainer.addSubview(lockIcon)
        lockIcon.center = iconContainer.center
        
        textField.rightView = iconContainer
        textField.rightViewMode = .always
        textField.isHidden = true
        
        return textField
    }()
    
    // Send OTP Button with improved styling
    private let sendOtpButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Send Verification Code", for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.layer.cornerRadius = 14
        button.layer.shadowColor = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 0.5).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        return button
    }()
    
    // Verify OTP Button with improved styling
    private let verifyOtpButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Verify & Continue", for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        button.layer.cornerRadius = 14
        button.layer.shadowColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.3
        button.isHidden = true
        return button
    }()
    
    // Change Phone Button
    private let changePhoneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Change Phone Number", for: .normal)
        button.setTitleColor(UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.isHidden = true
        return button
    }()
    
    // Error Label with improved styling
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .red
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.backgroundColor = UIColor(red: 1.0, green: 0.92, blue: 0.92, alpha: 1.0)
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.isHidden = true
        return label
    }()
    
    // Activity Indicator
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.color = .white
        return indicator
    }()
    
    // Success Checkmark
    private let successCheckmark: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        imageView.tintColor = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        imageView.alpha = 0
        return imageView
    }()
    
    // MARK: - Initializer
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
        setupConstraints()
        setupActions()
        updateUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Update gradient frame
        updateGradientBackground()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        // Set navigation bar
        title = "Phone Verification"
        navigationController?.navigationBar.tintColor = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 1.0)
        
        // Setup gradient background
        updateGradientBackground()
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        cardView.translatesAutoresizingMaskIntoConstraints = false
        headerIcon.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        textFieldContainer.translatesAutoresizingMaskIntoConstraints = false
        phoneTextField.translatesAutoresizingMaskIntoConstraints = false
        otpTextField.translatesAutoresizingMaskIntoConstraints = false
        sendOtpButton.translatesAutoresizingMaskIntoConstraints = false
        verifyOtpButton.translatesAutoresizingMaskIntoConstraints = false
        changePhoneButton.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        successCheckmark.translatesAutoresizingMaskIntoConstraints = false
        
        // Set initial title
        titleLabel.text = "Enter Your Phone Number"
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(cardView)
        
        cardView.addSubview(headerIcon)
        cardView.addSubview(titleLabel)
        cardView.addSubview(textFieldContainer)
        
        textFieldContainer.addSubview(phoneTextField)
        textFieldContainer.addSubview(otpTextField)
        
        cardView.addSubview(sendOtpButton)
        cardView.addSubview(verifyOtpButton)
        cardView.addSubview(changePhoneButton)
        cardView.addSubview(errorLabel)
        
        sendOtpButton.addSubview(activityIndicator)
        cardView.addSubview(successCheckmark)
        
        // Set text field heights
        phoneTextField.heightAnchor.constraint(equalToConstant: 56).isActive = true
        otpTextField.heightAnchor.constraint(equalToConstant: 56).isActive = true
        sendOtpButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
        verifyOtpButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
    }
    
    private func updateGradientBackground() {
        // Remove existing gradient layers
        view.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        
        // Create gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.65, green: 0.84, blue: 0.65, alpha: 0.6).cgColor, // Light green
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0.0, 0.7]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll View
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
            
            // Card View
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            cardView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -40),
            
            // Header Icon
            headerIcon.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 32),
            headerIcon.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            headerIcon.widthAnchor.constraint(equalToConstant: 80),
            headerIcon.heightAnchor.constraint(equalToConstant: 80),
            
            // Title Label
            titleLabel.topAnchor.constraint(equalTo: headerIcon.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            
            // Text Field Container
            textFieldContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            textFieldContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            textFieldContainer.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            
            // Phone TextField
            phoneTextField.topAnchor.constraint(equalTo: textFieldContainer.topAnchor),
            phoneTextField.leadingAnchor.constraint(equalTo: textFieldContainer.leadingAnchor),
            phoneTextField.trailingAnchor.constraint(equalTo: textFieldContainer.trailingAnchor),
            
            // OTP TextField
            otpTextField.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 16),
            otpTextField.leadingAnchor.constraint(equalTo: textFieldContainer.leadingAnchor),
            otpTextField.trailingAnchor.constraint(equalTo: textFieldContainer.trailingAnchor),
            otpTextField.bottomAnchor.constraint(equalTo: textFieldContainer.bottomAnchor),
            
            // Send OTP Button
            sendOtpButton.topAnchor.constraint(equalTo: textFieldContainer.bottomAnchor, constant: 32),
            sendOtpButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            sendOtpButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            
            // Verify OTP Button
            verifyOtpButton.topAnchor.constraint(equalTo: textFieldContainer.bottomAnchor, constant: 32),
            verifyOtpButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            verifyOtpButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            
            // Change Phone Button
            changePhoneButton.topAnchor.constraint(equalTo: verifyOtpButton.bottomAnchor, constant: 16),
            changePhoneButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            changePhoneButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Error Label
            errorLabel.topAnchor.constraint(equalTo: changePhoneButton.bottomAnchor, constant: 20),
            errorLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -24),
            errorLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -32),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: sendOtpButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: sendOtpButton.centerYAnchor),
            
            // Success Checkmark
            successCheckmark.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            successCheckmark.topAnchor.constraint(equalTo: headerIcon.topAnchor),
            successCheckmark.widthAnchor.constraint(equalToConstant: 80),
            successCheckmark.heightAnchor.constraint(equalToConstant: 80)
        ])
    }
    
    private func setupActions() {
        sendOtpButton.addTarget(self, action: #selector(sendOtpTapped), for: .touchUpInside)
        verifyOtpButton.addTarget(self, action: #selector(verifyOtpTapped), for: .touchUpInside)
        changePhoneButton.addTarget(self, action: #selector(changePhoneTapped), for: .touchUpInside)
    }
    
    // MARK: - UI Updates
    private func updateUI() {
        if otpSent {
            titleLabel.text = "Enter Verification Code"
            otpTextField.isHidden = false
            verifyOtpButton.isHidden = false
            changePhoneButton.isHidden = false
            sendOtpButton.isHidden = true
            phoneTextField.isEnabled = false
            phoneTextField.alpha = 0.7
            headerIcon.image = UIImage(systemName: "message.fill")
        } else {
            titleLabel.text = "Enter Your Phone Number"
            otpTextField.isHidden = true
            verifyOtpButton.isHidden = true
            changePhoneButton.isHidden = true
            sendOtpButton.isHidden = false
            phoneTextField.isEnabled = true
            phoneTextField.alpha = 1.0
            headerIcon.image = UIImage(systemName: "lock.shield.fill")
        }
        
        // Update button states
        sendOtpButton.isEnabled = !isLoading
        verifyOtpButton.isEnabled = !isLoading
        
        if isLoading {
            activityIndicator.startAnimating()
            sendOtpButton.setTitle("", for: .normal)
            verifyOtpButton.setTitle("", for: .normal)
            sendOtpButton.alpha = 0.7
            verifyOtpButton.alpha = 0.7
        } else {
            activityIndicator.stopAnimating()
            sendOtpButton.setTitle("Send Verification Code", for: .normal)
            verifyOtpButton.setTitle("Verify & Continue", for: .normal)
            sendOtpButton.alpha = 1.0
            verifyOtpButton.alpha = 1.0
        }
        
        // Show/hide error
        errorLabel.isHidden = (errorLabel.text == nil)
    }
    
    // MARK: - Actions
    @objc private func sendOtpTapped() {
        sendPhoneNumberToAPI()
    }
    
    @objc private func verifyOtpTapped() {
        verifyOtpAndLogin()
    }
    
    @objc private func changePhoneTapped() {
        otpSent = false
        phoneTextField.isEnabled = true
        phoneTextField.text = ""
        otpTextField.text = ""
        generatedOtp = nil
        userResponse = nil
        hideError()
        updateUI()
    }
    
    // MARK: - API Methods (Keep your existing implementation)
    private func sendPhoneNumberToAPI() {
        guard let phone = phoneTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !phone.isEmpty else {
            showError("Please enter a phone number")
            return
        }
        
        setLoading(true)
        hideError()
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.comotp/vendor-otp.php") else {
            setLoading(false)
            showError("Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "phone=\(phone)"
        request.httpBody = bodyString.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showError("Error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    self?.showError("Invalid Mobile Number")
                    return
                }
                
                guard let data = data,
                      let responseString = String(data: data, encoding: .utf8) else {
                    self?.showError("Invalid response")
                    return
                }
                
                self?.parseOtpResponse(responseString)
            }
        }.resume()
    }
    
    private func parseOtpResponse(_ responseString: String) {
        let parts = responseString.components(separatedBy: "}")
        guard parts.count >= 2 else {
            showError("Unexpected API response format")
            return
        }
        
        let jsonStr = "\(parts[1])}"
        guard let jsonData = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
              let otp = json["OTP"] else {
            showError("Failed to parse response")
            return
        }
        
        generatedOtp = String(describing: otp)
        userResponse = json
        
        // Update UI for OTP entry
        otpSent = true
        updateUI()
        showSuccessMessage("Verification code sent successfully")
    }
    
    private func verifyOtpAndLogin() {
        guard let enteredOtp = otpTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !enteredOtp.isEmpty else {
            showError("Please enter the OTP")
            return
        }
        
        guard enteredOtp == generatedOtp else {
            showError("Incorrect OTP")
            return
        }
        
        guard let userResponse = userResponse else {
            showError("Unexpected error occurred")
            return
        }
        
        // Save credentials to Keychain
        if let jwt = userResponse["jwt"] as? String {
            saveToKeychain(key: "jwt", value: jwt)
        }
        
        if let secretKey = userResponse["secretkey"] as? String {
            saveToKeychain(key: "key", value: secretKey)
        }
        
        if let userId = userResponse["id"] {
            saveToKeychain(key: "user_id", value: String(describing: userId))
        }
        
        onAuthSuccess()
    }
    
    // MARK: - Keychain Helper
    private func saveToKeychain(key: String, value: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: value.data(using: .utf8) ?? Data()
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    // MARK: - Navigation
    private func onAuthSuccess() {
        setLoading(false)
        
        // Show success animation
        UIView.animate(withDuration: 0.3) {
            self.successCheckmark.alpha = 1.0
            self.headerIcon.alpha = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if self.returnToProductPage {
                self.navigationController?.popViewController(animated: true)
            } else {
                // Navigate to main screen
                let mainVC = HomeViewController() // Replace with your actual main view controller
                let navController = UINavigationController(rootViewController: mainVC)
                navController.modalPresentationStyle = .fullScreen
                self.present(navController, animated: true)
            }
        }
    }
    
    // MARK: - UI Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        updateUI()
    }
    
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        
        // Shake animation for error
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.6
        animation.values = [-10, 10, -10, 10, -5, 5, -2, 2, 0]
        errorLabel.layer.add(animation, forKey: "shake")
    }
    
    private func hideError() {
        errorLabel.text = nil
        errorLabel.isHidden = true
    }
    
    private func showSuccessMessage(_ message: String) {
        let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
