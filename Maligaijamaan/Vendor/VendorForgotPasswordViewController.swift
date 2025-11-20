//
//  VendorForgotPasswordViewController.swift
//  Maligaijamaan
//
//  Created by mano on 02/11/25.
//

import UIKit

class VendorForgotPasswordViewController: UIViewController, UITextFieldDelegate {
    
    // MARK: - Properties
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let titleLabel = UILabel()
    private let cardView = UIView()
    
    private let emailTextField = UITextField()
    private let sendOTPButton = UIButton(type: .system)
    
    private let otpLabel = UILabel()
    private let otpStackView = UIStackView()
    private var otpTextFields: [UITextField] = []
    private let verifyOTPButton = UIButton(type: .system)
    private let resendOTPButton = UIButton(type: .system)
    
    private let newPasswordTextField = UITextField()
    private let confirmPasswordTextField = UITextField()
    private let resetPasswordButton = UIButton(type: .system)
    
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    private var isLoading = false
    private var otpSent = false
    private var otpVerified = false
    private var storedOtp = ""
    
    private let primaryGreen = UIColor(red: 0.26, green: 0.63, blue: 0.28, alpha: 1.0)
    private let accentGreen = UIColor(red: 0.40, green: 0.73, blue: 0.42, alpha: 1.0)
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupKeyboardDismissal()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(white: 0.96, alpha: 1.0)
        
        // Navigation Bar
        navigationController?.navigationBar.barTintColor = UIColor(red: 0.30, green: 0.70, blue: 0.30, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        // Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Title Label
        titleLabel.text = "Forgot Password"
        titleLabel.font = UIFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = primaryGreen
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        
        // Card View
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 20
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowRadius = 4
        cardView.layer.shadowOpacity = 0.1
        cardView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(cardView)
        
        setupEmailSection()
        setupOTPSection()
        setupPasswordSection()
        setupActivityIndicator()
    }
    
    private func setupEmailSection() {
        emailTextField.placeholder = "Email"
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        emailTextField.borderStyle = .roundedRect
        emailTextField.layer.cornerRadius = 16
        emailTextField.layer.borderWidth = 1
        emailTextField.layer.borderColor = UIColor.lightGray.cgColor
        emailTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 50))
        emailTextField.leftViewMode = .always
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let emailIcon = UIImageView(image: UIImage(systemName: "envelope"))
        emailIcon.tintColor = UIColor(red: 0.0, green: 0.59, blue: 0.53, alpha: 1.0)
        emailIcon.frame = CGRect(x: 10, y: 15, width: 20, height: 20)
        emailTextField.leftView?.addSubview(emailIcon)
        
        cardView.addSubview(emailTextField)
        
        sendOTPButton.setTitle("Send OTP", for: .normal)
        sendOTPButton.backgroundColor = primaryGreen
        sendOTPButton.setTitleColor(.white, for: .normal)
        sendOTPButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        sendOTPButton.layer.cornerRadius = 16
        sendOTPButton.translatesAutoresizingMaskIntoConstraints = false
        sendOTPButton.addTarget(self, action: #selector(sendOTPTapped), for: .touchUpInside)
        cardView.addSubview(sendOTPButton)
    }
    
    private func setupOTPSection() {
        otpLabel.text = "Enter OTP"
        otpLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        otpLabel.textAlignment = .center
        otpLabel.isHidden = true
        otpLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(otpLabel)
        
        otpStackView.axis = .horizontal
        otpStackView.distribution = .fillEqually
        otpStackView.spacing = 8
        otpStackView.isHidden = true
        otpStackView.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(otpStackView)
        
        for i in 0..<6 {
            let textField = UITextField()
            textField.textAlignment = .center
            textField.keyboardType = .numberPad
            textField.borderStyle = .roundedRect
            textField.layer.cornerRadius = 12
            textField.layer.borderWidth = 1
            textField.layer.borderColor = UIColor.lightGray.cgColor
            textField.tag = i
            textField.delegate = self
            textField.addTarget(self, action: #selector(otpTextFieldChanged), for: .editingChanged)
            otpTextFields.append(textField)
            otpStackView.addArrangedSubview(textField)
        }
        
        verifyOTPButton.setTitle("Verify OTP", for: .normal)
        verifyOTPButton.backgroundColor = accentGreen
        verifyOTPButton.setTitleColor(.white, for: .normal)
        verifyOTPButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        verifyOTPButton.layer.cornerRadius = 16
        verifyOTPButton.isHidden = true
        verifyOTPButton.translatesAutoresizingMaskIntoConstraints = false
        verifyOTPButton.addTarget(self, action: #selector(verifyOTPTapped), for: .touchUpInside)
        cardView.addSubview(verifyOTPButton)
        
        resendOTPButton.setTitle("Resend OTP", for: .normal)
        resendOTPButton.setTitleColor(UIColor(red: 0.0, green: 0.59, blue: 0.53, alpha: 1.0), for: .normal)
        resendOTPButton.isHidden = true
        resendOTPButton.translatesAutoresizingMaskIntoConstraints = false
        resendOTPButton.addTarget(self, action: #selector(sendOTPTapped), for: .touchUpInside)
        cardView.addSubview(resendOTPButton)
    }
    
    private func setupPasswordSection() {
        newPasswordTextField.placeholder = "New Password"
        newPasswordTextField.isSecureTextEntry = true
        newPasswordTextField.borderStyle = .roundedRect
        newPasswordTextField.layer.cornerRadius = 16
        newPasswordTextField.layer.borderWidth = 1
        newPasswordTextField.layer.borderColor = UIColor.lightGray.cgColor
        newPasswordTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 50))
        newPasswordTextField.leftViewMode = .always
        newPasswordTextField.isHidden = true
        newPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let lockIcon = UIImageView(image: UIImage(systemName: "lock"))
        lockIcon.tintColor = UIColor(red: 0.0, green: 0.59, blue: 0.53, alpha: 1.0)
        lockIcon.frame = CGRect(x: 10, y: 15, width: 20, height: 20)
        newPasswordTextField.leftView?.addSubview(lockIcon)
        
        cardView.addSubview(newPasswordTextField)
        
        confirmPasswordTextField.placeholder = "Confirm Password"
        confirmPasswordTextField.isSecureTextEntry = true
        confirmPasswordTextField.borderStyle = .roundedRect
        confirmPasswordTextField.layer.cornerRadius = 16
        confirmPasswordTextField.layer.borderWidth = 1
        confirmPasswordTextField.layer.borderColor = UIColor.lightGray.cgColor
        confirmPasswordTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 50))
        confirmPasswordTextField.leftViewMode = .always
        confirmPasswordTextField.isHidden = true
        confirmPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        let lockOutlineIcon = UIImageView(image: UIImage(systemName: "lock.open"))
        lockOutlineIcon.tintColor = UIColor(red: 0.0, green: 0.59, blue: 0.53, alpha: 1.0)
        lockOutlineIcon.frame = CGRect(x: 10, y: 15, width: 20, height: 20)
        confirmPasswordTextField.leftView?.addSubview(lockOutlineIcon)
        
        cardView.addSubview(confirmPasswordTextField)
        
        resetPasswordButton.setTitle("Reset Password", for: .normal)
        resetPasswordButton.backgroundColor = primaryGreen
        resetPasswordButton.setTitleColor(.white, for: .normal)
        resetPasswordButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        resetPasswordButton.layer.cornerRadius = 16
        resetPasswordButton.isHidden = true
        resetPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        resetPasswordButton.addTarget(self, action: #selector(resetPasswordTapped), for: .touchUpInside)
        cardView.addSubview(resetPasswordButton)
    }
    
    private func setupActivityIndicator() {
        activityIndicator.color = primaryGreen
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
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
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 60),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            cardView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            emailTextField.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            emailTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            emailTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            
            sendOTPButton.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            sendOTPButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            sendOTPButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            sendOTPButton.heightAnchor.constraint(equalToConstant: 50),
            
            otpLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            otpLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            
            otpStackView.topAnchor.constraint(equalTo: otpLabel.bottomAnchor, constant: 12),
            otpStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            otpStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            otpStackView.heightAnchor.constraint(equalToConstant: 50),
            
            verifyOTPButton.topAnchor.constraint(equalTo: otpStackView.bottomAnchor, constant: 20),
            verifyOTPButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            verifyOTPButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            verifyOTPButton.heightAnchor.constraint(equalToConstant: 50),
            
            resendOTPButton.topAnchor.constraint(equalTo: verifyOTPButton.bottomAnchor, constant: 10),
            resendOTPButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            resendOTPButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20),
            
            newPasswordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            newPasswordTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            newPasswordTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            newPasswordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            confirmPasswordTextField.topAnchor.constraint(equalTo: newPasswordTextField.bottomAnchor, constant: 16),
            confirmPasswordTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            resetPasswordButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 20),
            resetPasswordButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            resetPasswordButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            resetPasswordButton.heightAnchor.constraint(equalToConstant: 50),
            resetPasswordButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Actions
    @objc private func sendOTPTapped() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !email.isEmpty else {
            showAlert(message: "Email cannot be empty")
            return
        }
        
        setLoading(true)
        
        // API URL - replace with your actual base URL
        let urlString = "https://cabnew.staging-rdegi.com/api/vendor_mail.php"
        guard let url = URL(string: urlString) else {
            showAlert(message: "Invalid URL")
            setLoading(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "username=\(email)"
        request.httpBody = bodyString.data(using: .utf8)
        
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
                        if let otp = json["otp"] as? String {
                            self.storedOtp = otp
                            UserDefaults.standard.set(otp, forKey: "reset_otp")
                            self.updateUIForOTPSent()
                            
                            let message = json["message"] as? String ?? "Success"
                            self.showAlert(message: "OTP Sent: \(message)", success: true)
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
    
    @objc private func verifyOTPTapped() {
        let enteredOTP = otpTextFields.map { $0.text ?? "" }.joined()
        
        guard !enteredOTP.isEmpty else {
            showAlert(message: "OTP cannot be empty")
            return
        }
        
        guard let storedOTP = UserDefaults.standard.string(forKey: "reset_otp") else {
            showAlert(message: "OTP not found. Please request a new OTP.")
            return
        }
        
        if enteredOTP == storedOTP {
            otpVerified = true
            updateUIForOTPVerified()
            showAlert(message: "OTP verified successfully", success: true)
        } else {
            showAlert(message: "Invalid OTP. Please enter the correct one.")
        }
    }
    
    @objc private func resetPasswordTapped() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let newPassword = newPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            showAlert(message: "Please fill all password fields")
            return
        }
        
        if newPassword.isEmpty || confirmPassword.isEmpty {
            showAlert(message: "Please fill all password fields")
            return
        }
        
        if newPassword != confirmPassword {
            showAlert(message: "Passwords do not match")
            return
        }
        
        setLoading(true)
        
        // API URL - replace with your actual base URL
        let urlString = "https://cabnew.staging-rdegi.com/api/forgetpassword.php"
        guard let url = URL(string: urlString) else {
            showAlert(message: "Invalid URL")
            setLoading(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "username=\(email)&password=\(newPassword)"
        request.httpBody = bodyString.data(using: .utf8)
        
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
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        
                        if message.lowercased().contains("password updated") {
                            self.showAlert(message: "Password reset successful!", success: true) {
                                // Navigate to login screen
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                    // Navigate to LoginViewController
                                    // let loginVC = LoginViewController()
                                    // self.navigationController?.setViewControllers([loginVC], animated: true)
                                    self.navigationController?.popToRootViewController(animated: true)
                                }
                            }
                        } else {
                            self.showAlert(message: message)
                        }
                    }
                } catch {
                    self.showAlert(message: "Error parsing response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    @objc private func otpTextFieldChanged(_ textField: UITextField) {
        guard let text = textField.text, text.count == 1 else { return }
        
        let currentIndex = textField.tag
        if currentIndex < otpTextFields.count - 1 {
            otpTextFields[currentIndex + 1].becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
    }
    
    // MARK: - Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
        
        sendOTPButton.isEnabled = !loading
        verifyOTPButton.isEnabled = !loading
        resetPasswordButton.isEnabled = !loading
        resendOTPButton.isEnabled = !loading
    }
    
    private func updateUIForOTPSent() {
        otpSent = true
        
        emailTextField.isEnabled = false
        sendOTPButton.isHidden = true
        
        otpLabel.isHidden = false
        otpStackView.isHidden = false
        verifyOTPButton.isHidden = false
        resendOTPButton.isHidden = false
        
        otpTextFields.first?.becomeFirstResponder()
    }
    
    private func updateUIForOTPVerified() {
        otpLabel.isHidden = true
        otpStackView.isHidden = true
        verifyOTPButton.isHidden = true
        resendOTPButton.isHidden = true
        
        newPasswordTextField.isHidden = false
        confirmPasswordTextField.isHidden = false
        resetPasswordButton.isHidden = false
    }
    
    private func showAlert(message: String, success: Bool = false, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: success ? "Success" : "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}

//// MARK: - UITextFieldDelegate
//extension ForgotPasswordViewController: UITextFieldDelegate {
//    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//        // OTP fields should only accept single digit
//        if otpTextFields.contains(textField) {
//            let currentText = textField.text ?? ""
//            guard let stringRange = Range(range, in: currentText) else { return false }
//            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
//            return updatedText.count <= 1
//        }
//        return true
//    }
//    
//    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
//        textField.resignFirstResponder()
//        return true
//    }
//}
