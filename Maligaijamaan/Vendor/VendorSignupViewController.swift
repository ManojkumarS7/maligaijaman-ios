//
//  VendorSignupViewController.swift
//  Maligaijamaan
//
//  Created by mano on 06/10/25.
//

import UIKit

class VendorSignupViewController: UIViewController {
    
    // MARK: - Properties
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome To Maligaijamaan"
        label.font = UIFont.boldSystemFont(ofSize: 22)
        label.textColor = UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Name"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 24
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let emailTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Email"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .emailAddress
        tf.autocapitalizationType = .none
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 24
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let phoneTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Phone number"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .phonePad
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 24
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let passwordTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Password"
        tf.borderStyle = .roundedRect
        tf.isSecureTextEntry = true
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 24
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        tf.leftViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let sendOTPButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Send OTP", for: .normal)
        btn.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        btn.layer.cornerRadius = 24
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let otpLabel: UILabel = {
        let label = UILabel()
        label.text = "Enter OTP"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let otpStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .horizontal
        sv.distribution = .fillEqually
        sv.spacing = 8
        sv.isHidden = true
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let signupButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Signup", for: .normal)
        btn.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        btn.layer.cornerRadius = 24
        btn.isHidden = true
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
    
    private var otpTextFields: [UITextField] = []
    private var isLoading = false
    private var otpSent = false
    private var storedOTP = ""
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        setupOTPFields()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Vendor Signup"
        view.backgroundColor = .white
        navigationController?.navigationBar.barTintColor = UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(nameTextField)
        contentView.addSubview(emailTextField)
        contentView.addSubview(phoneTextField)
        contentView.addSubview(passwordTextField)
        contentView.addSubview(sendOTPButton)
        contentView.addSubview(otpLabel)
        contentView.addSubview(otpStackView)
        contentView.addSubview(signupButton)
        sendOTPButton.addSubview(activityIndicator)
        
        // Add icons to text fields
        addIconToTextField(nameTextField, systemName: "person.fill")
        addIconToTextField(emailTextField, systemName: "envelope.fill")
        addIconToTextField(phoneTextField, systemName: "phone.fill")
        addIconToTextField(passwordTextField, systemName: "lock.fill")
        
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
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 30),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            nameTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            emailTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            
            phoneTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            phoneTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            phoneTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            phoneTextField.heightAnchor.constraint(equalToConstant: 50),
            
            passwordTextField.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 20),
            passwordTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            passwordTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),
            
            sendOTPButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 28),
            sendOTPButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            sendOTPButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            sendOTPButton.heightAnchor.constraint(equalToConstant: 50),
            
            activityIndicator.centerXAnchor.constraint(equalTo: sendOTPButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: sendOTPButton.centerYAnchor),
            
            otpLabel.topAnchor.constraint(equalTo: sendOTPButton.bottomAnchor, constant: 16),
            otpLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            otpStackView.topAnchor.constraint(equalTo: otpLabel.bottomAnchor, constant: 12),
            otpStackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            otpStackView.heightAnchor.constraint(equalToConstant: 50),
            
            signupButton.topAnchor.constraint(equalTo: otpStackView.bottomAnchor, constant: 20),
            signupButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            signupButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            signupButton.heightAnchor.constraint(equalToConstant: 50),
            signupButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30)
        ])
    }
    
    private func setupOTPFields() {
        for i in 0..<6 {
            let tf = UITextField()
            tf.textAlignment = .center
            tf.keyboardType = .numberPad
            tf.font = UIFont.systemFont(ofSize: 18, weight: .medium)
            tf.layer.borderWidth = 1
            tf.layer.borderColor = UIColor.lightGray.cgColor
            tf.layer.cornerRadius = 12
            tf.tag = i
            tf.delegate = self
            tf.addTarget(self, action: #selector(otpTextFieldDidChange(_:)), for: .editingChanged)
            tf.translatesAutoresizingMaskIntoConstraints = false
            tf.widthAnchor.constraint(equalToConstant: 42).isActive = true
            
            otpTextFields.append(tf)
            otpStackView.addArrangedSubview(tf)
        }
    }
    
    private func addIconToTextField(_ textField: UITextField, systemName: String) {
        let iconView = UIImageView(image: UIImage(systemName: systemName))
        iconView.tintColor = UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1.0)
        iconView.contentMode = .scaleAspectFit
        iconView.frame = CGRect(x: 12, y: 12, width: 20, height: 20)
        
        if let leftView = textField.leftView {
            leftView.addSubview(iconView)
        }
    }
    
    private func setupActions() {
        sendOTPButton.addTarget(self, action: #selector(sendOTPTapped), for: .touchUpInside)
        signupButton.addTarget(self, action: #selector(signupTapped), for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func sendOTPTapped() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespaces), !email.isEmpty else {
            showAlert(message: "Email cannot be empty")
            return
        }
        
        setLoading(true)
        
        let url = URL(string: "\(AppConfig.baseURL)api/signinotp.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = "email=\(email)".data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let otp = json["otp"] as? String else {
                    self?.showAlert(message: "Failed to send OTP")
                    return
                }
                
                self?.storedOTP = otp
                self?.saveToUserDefaults(key: "otp", value: otp)
                self?.otpSent = true
                self?.updateUIForOTP()
                
                let message = json["message"] as? String ?? "Success"
                self?.showAlert(message: "OTP Sent: \(message)")
            }
        }.resume()
    }
    
    @objc private func signupTapped() {
        guard let email = emailTextField.text?.trimmingCharacters(in: .whitespaces), !email.isEmpty,
              let password = passwordTextField.text?.trimmingCharacters(in: .whitespaces), !password.isEmpty,
              let name = nameTextField.text?.trimmingCharacters(in: .whitespaces), !name.isEmpty else {
            showAlert(message: "Please fill all fields")
            return
        }
        
        // Verify OTP
        let enteredOTP = otpTextFields.map { $0.text ?? "" }.joined()
        guard enteredOTP.count == 6 else {
            showAlert(message: "Please enter complete OTP")
            return
        }
        
        let phone = phoneTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        
        setLoading(true)
        
        // Save to UserDefaults
        saveToUserDefaults(key: "vendor_name", value: name)
        saveToUserDefaults(key: "vendor_email", value: email)
        saveToUserDefaults(key: "vendor_password", value: password)
        saveToUserDefaults(key: "vendor_phone", value: phone)
        
        // Simulate API call delay and navigate
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.setLoading(false)
            self?.showSuccessAndNavigate()
        }
    }
    
    private func showSuccessAndNavigate() {
        let alert = UIAlertController(title: "Success", message: "Signup successful!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Continue", style: .default) { [weak self] _ in
            self?.navigateToStoreInfoPage()
        })
        present(alert, animated: true)
    }
    
    private func navigateToStoreInfoPage() {
        let storeInfoVC = VendorStoreRegViewController()
        navigationController?.pushViewController(storeInfoVC, animated: true)
    }
    
    @objc private func otpTextFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text, text.count == 1 else { return }
        
        let currentIndex = textField.tag
        if currentIndex < otpTextFields.count - 1 {
            otpTextFields[currentIndex + 1].becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    private func updateUIForOTP() {
        sendOTPButton.isHidden = true
        otpLabel.isHidden = false
        otpStackView.isHidden = false
        signupButton.isHidden = false
    }
    
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        sendOTPButton.isEnabled = !loading
        signupButton.isEnabled = !loading
        
        if loading {
            activityIndicator.startAnimating()
            sendOTPButton.setTitle("", for: .normal)
            signupButton.setTitle("", for: .normal)
        } else {
            activityIndicator.stopAnimating()
            sendOTPButton.setTitle("Send OTP", for: .normal)
            signupButton.setTitle("Signup", for: .normal)
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func saveToUserDefaults(key: String, value: String) {
        UserDefaults.standard.set(value, forKey: key)
        UserDefaults.standard.synchronize()
    }
}

// MARK: - UITextFieldDelegate
extension VendorSignupViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if otpTextFields.contains(textField) {
            let currentText = textField.text ?? ""
            let newLength = currentText.count + string.count - range.length
            return newLength <= 1
        }
        return true
    }
}
