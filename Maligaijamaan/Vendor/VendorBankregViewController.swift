//
//  VendorBankregViewController.swift
//  Maligaijamaan
//
//  Created by mano on 30/06/25.
//

import UIKit

class BankInformationViewController: UIViewController {
    
    // MARK: - UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    
    private let accountNameTextField = UITextField()
    private let accountNumberTextField = UITextField()
    private let bankNameTextField = UITextField()
    private let branchTextField = UITextField()
    private let ifscTextField = UITextField()
    private let continueButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    private var isLoading = false {
        didSet {
            updateLoadingState()
        }
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupNavigationBar()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure stack view
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.distribution = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure text fields
        setupTextField(accountNameTextField, placeholder: "Account Holder Name", keyboardType: .default)
        setupTextField(accountNumberTextField, placeholder: "Account Number", keyboardType: .numberPad)
        setupTextField(bankNameTextField, placeholder: "Bank Name", keyboardType: .default)
        setupTextField(branchTextField, placeholder: "Branch", keyboardType: .default)
        setupTextField(ifscTextField, placeholder: "IFSC Code", keyboardType: .default)
        
        // Configure button
        continueButton.setTitle("Continue to Business ID", for: .normal)
        continueButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.layer.cornerRadius = 8
        continueButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        
        // Configure activity indicator
        activityIndicator.color = .white
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        
        // Add views to hierarchy
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)
        continueButton.addSubview(activityIndicator)
        
        // Add text fields to stack view
        stackView.addArrangedSubview(accountNameTextField)
        stackView.addArrangedSubview(accountNumberTextField)
        stackView.addArrangedSubview(bankNameTextField)
        stackView.addArrangedSubview(branchTextField)
        stackView.addArrangedSubview(ifscTextField)
        stackView.addArrangedSubview(UIView()) // Spacer
        stackView.addArrangedSubview(continueButton)
    }
    
    private func setupTextField(_ textField: UITextField, placeholder: String, keyboardType: UIKeyboardType) {
        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect
        textField.keyboardType = keyboardType
        textField.autocapitalizationType = .words
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        
        // Add padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 44))
        textField.leftView = paddingView
        textField.leftViewMode = .always
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view constraints
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view constraints
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Stack view constraints
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            // Continue button constraints
            continueButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Activity indicator constraints
            activityIndicator.centerXAnchor.constraint(equalTo: continueButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: continueButton.centerYAnchor)
        ])
    }
    
    private func setupNavigationBar() {
        title = "Bank Information"
        navigationController?.navigationBar.backgroundColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .black
    }
    
    // MARK: - Actions
    @objc private func continueButtonTapped() {
        if validateForm() {
            submitBankInformation()
        }
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        var isValid = true
        var errorMessage = ""
        
        if accountNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "Account Holder Name is required.\n"
            isValid = false
        }
        
        if accountNumberTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "Account Number is required.\n"
            isValid = false
        }
        
        if bankNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "Bank Name is required.\n"
            isValid = false
        }
        
        if branchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "Branch is required.\n"
            isValid = false
        }
        
        if ifscTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "IFSC Code is required.\n"
            isValid = false
        }
        
        if !isValid {
            showAlert(title: "Validation Error", message: errorMessage.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        
        return isValid
    }
    
    // MARK: - Data Management
    private func submitBankInformation() {
        isLoading = true
        
        // Simulate async operation
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                // Save to UserDefaults
                let userDefaults = UserDefaults.standard
                
                userDefaults.set(self.accountNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "acc_holder_name")
                userDefaults.set(self.accountNumberTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "acc_no")
                userDefaults.set(self.bankNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "bank_name")
                userDefaults.set(self.branchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "branch")
                userDefaults.set(self.ifscTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "ifsc")
                
                // Force synchronization
                userDefaults.synchronize()
                
                // Verify storage (for debugging)
                print("Stored bank info:")
                print("Account Name: \(userDefaults.string(forKey: "acc_holder_name") ?? "nil")")
                print("Account Number: \(userDefaults.string(forKey: "acc_no") ?? "nil")")
                print("Bank Name: \(userDefaults.string(forKey: "bank_name") ?? "nil")")
                print("Branch: \(userDefaults.string(forKey: "branch") ?? "nil")")
                print("IFSC: \(userDefaults.string(forKey: "ifsc") ?? "nil")")
                
                // Simulate network delay
                Thread.sleep(forTimeInterval: 1.0)
                
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.navigateToBusinessID()
                }
                
            } catch {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.showAlert(title: "Error", message: "Error saving bank info: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func navigateToBusinessID() {
        // Navigate to Business ID page
        let businessIDVC = BusinessIDViewController()
        navigationController?.pushViewController(businessIDVC, animated: true)
    }
    
    // MARK: - Helper Methods
    private func updateLoadingState() {
        continueButton.isEnabled = !isLoading
        
        if isLoading {
            continueButton.setTitle("", for: .normal)
            activityIndicator.startAnimating()
        } else {
            continueButton.setTitle("Continue to Business ID", for: .normal)
            activityIndicator.stopAnimating()
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}


