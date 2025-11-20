//
//  AddAddressViewController.swift
//  Maligaijamaan
//
//  Created by mano on 10/06/25.
//

import UIKit
import Foundation

// MARK: - Delegate Protocol
protocol AddAddressViewControllerDelegate: AnyObject {
    func addAddressViewController(_ controller: AddAddressViewController, didSaveAddress address: [String: Any])
    func addAddressViewControllerDidCancel(_ controller: AddAddressViewController)
}

class AddAddressViewController: UIViewController {
    
    // MARK: - Properties
    weak var delegate: AddAddressViewControllerDelegate?
    var initialAddress: [String: Any]?
    var isEditingAddress: Bool = false
    var jwt: String?
    var secretKey: String?
    private let storage = UserDefaults.standard
    
    private var isLoading = false
    private var showSuccessNotification = false
    
    // Address data
    private var addressType = "Home"
    private let addressTypes = ["Home", "Work", "Other"]
    private var isDefault = false
    private var latitude: Double?
    private var longitude: Double?
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    private let errorMessageView = UIView()
    private let errorLabel = UILabel()
    
    // Address type selection
    private let addressTypeLabel = UILabel()
    private let addressTypeStackView = UIStackView()
    private var addressTypeButtons: [UIButton] = []
    
    // Form fields
    private let nameTextField = UITextField()
    private let phoneTextField = UITextField()
    private let addressLine1TextField = UITextField()
    private let addressLine2TextField = UITextField()
    private let cityTextField = UITextField()
    private let stateTextField = UITextField()
    private let pincodeTextField = UITextField()
    
    private let defaultAddressCheckbox = UIButton(type: .custom)
    private let defaultAddressLabel = UILabel()
    
    private let locationLabel = UILabel()
    private let saveButton = UIButton(type: .system)
    
    // Success notification
    private let successNotificationView = UIView()
    private let successMessageLabel = UILabel()
    private let continueShoppingButton = UIButton(type: .system)
    private let saveAndGoBackButton = UIButton(type: .system)
    
    // Debug
    private let debugLabel = UILabel()
    
    // MARK: - Initializers
    convenience init(initialAddress: [String: Any]? = nil,
                    isEditingAddress: Bool = false,
                    jwt: String? = nil,
                    secretKey: String? = nil) {
        self.init()
        self.initialAddress = initialAddress
        self.isEditingAddress = isEditingAddress
        self.jwt = jwt
        self.secretKey = secretKey
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // IMPORTANT: Check login status first before setting up UI
        checkLoginStatus()
        
        setupUI()
        setupConstraints()
        setupInitialData()
        setupActions()
        
        // Load saved name if available
        if let savedName = UserDefaults.standard.string(forKey: "name"), nameTextField.text?.isEmpty ?? true {
            nameTextField.text = savedName
        }
    }
    
    private func checkLoginStatus() {
        // If jwt and secretKey weren't passed via initializer, get them from UserDefaults
        if jwt == nil {
            jwt = storage.string(forKey: "jwt")
        }
        if secretKey == nil {
            secretKey = storage.string(forKey: "key")
        }
        
        // Debug print to verify credentials
        print("JWT: \(jwt ?? "nil")")
        print("Secret Key: \(secretKey ?? "nil")")
        
        // Check if user is logged in
        if jwt == nil || secretKey == nil {
            print("⚠️ Warning: Missing authentication credentials")
            // Optionally show an alert or prevent saving
        }
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Navigation
        title = isEditingAddress ? "Edit Address" : "Add New Address"
        navigationController?.navigationBar.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .black
        
        // Test notification button in navigation
        let testButton = UIBarButtonItem(
            image: UIImage(systemName: "bell"),
            style: .plain,
            target: self,
            action: #selector(toggleNotification)
        )
        navigationItem.rightBarButtonItem = testButton
        
        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Loading indicator
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        
        // Error message view
        setupErrorMessageView()
        
        // Address type section
        setupAddressTypeSection()
        
        // Form fields
        setupFormFields()
        
        // Default checkbox
        setupDefaultCheckbox()
        
        // Location label
        setupLocationLabel()
        
        // Save button
        setupSaveButton()
        
        // Success notification
        setupSuccessNotification()
        
        // Debug label
        setupDebugLabel()
    }
    
    private func setupErrorMessageView() {
        errorMessageView.translatesAutoresizingMaskIntoConstraints = false
        errorMessageView.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        errorMessageView.layer.cornerRadius = 8
        errorMessageView.isHidden = true
        contentView.addSubview(errorMessageView)
        
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.textColor = .black
        errorLabel.numberOfLines = 0
        errorMessageView.addSubview(errorLabel)
    }
    
    private func setupAddressTypeSection() {
        addressTypeLabel.translatesAutoresizingMaskIntoConstraints = false
        addressTypeLabel.text = "Address Type"
        addressTypeLabel.font = UIFont.boldSystemFont(ofSize: 16)
        contentView.addSubview(addressTypeLabel)
        
        addressTypeStackView.translatesAutoresizingMaskIntoConstraints = false
        addressTypeStackView.axis = .horizontal
        addressTypeStackView.spacing = 8
        addressTypeStackView.distribution = .fillEqually
        contentView.addSubview(addressTypeStackView)
        
        // Create address type buttons
        for (index, type) in addressTypes.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(type, for: .normal)
            button.layer.cornerRadius = 16
            button.layer.borderWidth = 1
            button.tag = index
            button.addTarget(self, action: #selector(addressTypeButtonTapped(_:)), for: .touchUpInside)
            addressTypeButtons.append(button)
            addressTypeStackView.addArrangedSubview(button)
        }
        updateAddressTypeButtons()
    }
    
    private func setupFormFields() {
        let textFields = [
            (nameTextField, "Name", UIKeyboardType.default),
            (phoneTextField, "Phone Number", UIKeyboardType.phonePad),
            (addressLine1TextField, "Address line 1", UIKeyboardType.default),
            (addressLine2TextField, "Address line 2", UIKeyboardType.default),
            (cityTextField, "City", UIKeyboardType.default),
            (stateTextField, "State", UIKeyboardType.default),
            (pincodeTextField, "Pincode", UIKeyboardType.numberPad)
        ]
        
        for (textField, placeholder, keyboardType) in textFields {
            textField.translatesAutoresizingMaskIntoConstraints = false
            textField.placeholder = placeholder
            textField.borderStyle = .roundedRect
            textField.keyboardType = keyboardType
            textField.layer.borderColor = UIColor.systemGray4.cgColor
            textField.layer.borderWidth = 1
            textField.layer.cornerRadius = 8
            contentView.addSubview(textField)
        }
    }
    
    private func setupDefaultCheckbox() {
        defaultAddressCheckbox.translatesAutoresizingMaskIntoConstraints = false
        defaultAddressCheckbox.setImage(UIImage(systemName: "square"), for: .normal)
        defaultAddressCheckbox.setImage(UIImage(systemName: "checkmark.square.fill"), for: .selected)
        defaultAddressCheckbox.tintColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        defaultAddressCheckbox.addTarget(self, action: #selector(defaultCheckboxTapped), for: .touchUpInside)
        contentView.addSubview(defaultAddressCheckbox)
        
        defaultAddressLabel.translatesAutoresizingMaskIntoConstraints = false
        defaultAddressLabel.text = "Set as default address"
        contentView.addSubview(defaultAddressLabel)
    }
    
    private func setupLocationLabel() {
        locationLabel.translatesAutoresizingMaskIntoConstraints = false
        locationLabel.font = UIFont.systemFont(ofSize: 12)
        locationLabel.textColor = .systemGray
        locationLabel.isHidden = true
        contentView.addSubview(locationLabel)
    }
    
    private func setupSaveButton() {
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.setTitle(isEditingAddress ? "Update Address" : "Save Address", for: .normal)
        saveButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        saveButton.layer.cornerRadius = 8
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        contentView.addSubview(saveButton)
    }
    
    private func setupSuccessNotification() {
        successNotificationView.translatesAutoresizingMaskIntoConstraints = false
        successNotificationView.backgroundColor = .systemBackground
        successNotificationView.isHidden = true
        view.addSubview(successNotificationView)
        
        let successContainer = UIView()
        successContainer.translatesAutoresizingMaskIntoConstraints = false
        successContainer.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
        successContainer.layer.cornerRadius = 8
        successNotificationView.addSubview(successContainer)
        
        successMessageLabel.translatesAutoresizingMaskIntoConstraints = false
        successMessageLabel.textColor = .systemGreen
        successMessageLabel.font = UIFont.boldSystemFont(ofSize: 16)
        successMessageLabel.textAlignment = .center
        successContainer.addSubview(successMessageLabel)
        
        let buttonStackView = UIStackView()
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        buttonStackView.axis = .horizontal
        buttonStackView.spacing = 12
        buttonStackView.distribution = .fillEqually
        successNotificationView.addSubview(buttonStackView)
        
        continueShoppingButton.setTitle("Continue Shopping", for: .normal)
        continueShoppingButton.backgroundColor = .systemBackground
        continueShoppingButton.setTitleColor(UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0), for: .normal)
        continueShoppingButton.layer.borderColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0).cgColor
        continueShoppingButton.layer.borderWidth = 1
        continueShoppingButton.layer.cornerRadius = 8
        continueShoppingButton.addTarget(self, action: #selector(continueShoppingTapped), for: .touchUpInside)
        
        saveAndGoBackButton.setTitle("Save & Go Back", for: .normal)
        saveAndGoBackButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        saveAndGoBackButton.setTitleColor(.white, for: .normal)
        saveAndGoBackButton.layer.cornerRadius = 8
        saveAndGoBackButton.addTarget(self, action: #selector(saveAndGoBackTapped), for: .touchUpInside)
        
        buttonStackView.addArrangedSubview(continueShoppingButton)
        buttonStackView.addArrangedSubview(saveAndGoBackButton)
        
        // Constraints for success notification
        NSLayoutConstraint.activate([
            successContainer.topAnchor.constraint(equalTo: successNotificationView.topAnchor, constant: 16),
            successContainer.leadingAnchor.constraint(equalTo: successNotificationView.leadingAnchor, constant: 16),
            successContainer.trailingAnchor.constraint(equalTo: successNotificationView.trailingAnchor, constant: -16),
            
            successMessageLabel.topAnchor.constraint(equalTo: successContainer.topAnchor, constant: 12),
            successMessageLabel.leadingAnchor.constraint(equalTo: successContainer.leadingAnchor, constant: 12),
            successMessageLabel.trailingAnchor.constraint(equalTo: successContainer.trailingAnchor, constant: -12),
            successMessageLabel.bottomAnchor.constraint(equalTo: successContainer.bottomAnchor, constant: -12),
            
            buttonStackView.topAnchor.constraint(equalTo: successContainer.bottomAnchor, constant: 12),
            buttonStackView.leadingAnchor.constraint(equalTo: successNotificationView.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: successNotificationView.trailingAnchor, constant: -16),
            buttonStackView.bottomAnchor.constraint(equalTo: successNotificationView.bottomAnchor, constant: -16),
            buttonStackView.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func setupDebugLabel() {
        debugLabel.translatesAutoresizingMaskIntoConstraints = false
        debugLabel.text = "JWT: \(jwt != nil ? "✓" : "✗") | Key: \(secretKey != nil ? "✓" : "✗")"
        debugLabel.textColor = .systemGray
        debugLabel.font = UIFont.systemFont(ofSize: 12)
        debugLabel.numberOfLines = 0
        contentView.addSubview(debugLabel)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Error message
            errorMessageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            errorMessageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            errorMessageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            errorLabel.topAnchor.constraint(equalTo: errorMessageView.topAnchor, constant: 12),
            errorLabel.leadingAnchor.constraint(equalTo: errorMessageView.leadingAnchor, constant: 12),
            errorLabel.trailingAnchor.constraint(equalTo: errorMessageView.trailingAnchor, constant: -12),
            errorLabel.bottomAnchor.constraint(equalTo: errorMessageView.bottomAnchor, constant: -12),
            
            // Address type
            addressTypeLabel.topAnchor.constraint(equalTo: errorMessageView.bottomAnchor, constant: 16),
            addressTypeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            addressTypeStackView.topAnchor.constraint(equalTo: addressTypeLabel.bottomAnchor, constant: 8),
            addressTypeStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            addressTypeStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            addressTypeStackView.heightAnchor.constraint(equalToConstant: 32),
            
            nameTextField.topAnchor.constraint(equalTo: addressTypeStackView.bottomAnchor, constant: 16),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Phone field
            phoneTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 16),
            phoneTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            phoneTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            phoneTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Address line 1
            addressLine1TextField.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 16),
            addressLine1TextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            addressLine1TextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            addressLine1TextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Address line 2
            addressLine2TextField.topAnchor.constraint(equalTo: addressLine1TextField.bottomAnchor, constant: 16),
            addressLine2TextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            addressLine2TextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            addressLine2TextField.heightAnchor.constraint(equalToConstant: 44),
            
            // City
            cityTextField.topAnchor.constraint(equalTo: addressLine2TextField.bottomAnchor, constant: 16),
            cityTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cityTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cityTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // State
            stateTextField.topAnchor.constraint(equalTo: cityTextField.bottomAnchor, constant: 16),
            stateTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stateTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stateTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Pincode
            pincodeTextField.topAnchor.constraint(equalTo: stateTextField.bottomAnchor, constant: 16),
            pincodeTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            pincodeTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            pincodeTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Default checkbox
            defaultAddressCheckbox.topAnchor.constraint(equalTo: pincodeTextField.bottomAnchor, constant: 16),
            defaultAddressCheckbox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            defaultAddressCheckbox.widthAnchor.constraint(equalToConstant: 24),
            defaultAddressCheckbox.heightAnchor.constraint(equalToConstant: 24),
            
            defaultAddressLabel.centerYAnchor.constraint(equalTo: defaultAddressCheckbox.centerYAnchor),
            defaultAddressLabel.leadingAnchor.constraint(equalTo: defaultAddressCheckbox.trailingAnchor, constant: 8),
            
            // Location label
            locationLabel.topAnchor.constraint(equalTo: defaultAddressCheckbox.bottomAnchor, constant: 8),
            locationLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            locationLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Save button
            saveButton.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Debug label
            debugLabel.topAnchor.constraint(equalTo: saveButton.bottomAnchor, constant: 16),
            debugLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            debugLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            debugLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -100),
            
            // Success notification
            successNotificationView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            successNotificationView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            successNotificationView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func setupInitialData() {
        guard let address = initialAddress else { return }
        
        nameTextField.text = address["name"] as? String ?? ""
        phoneTextField.text = address["phonenumber"] as? String ?? ""
        addressLine1TextField.text = address["address_line1"] as? String ?? ""
        addressLine2TextField.text = address["address_line2"] as? String ?? ""
        cityTextField.text = address["city"] as? String ?? ""
        stateTextField.text = address["state"] as? String ?? ""
        pincodeTextField.text = address["pincode"] as? String ?? ""
        
        if let type = address["address_type"] as? String {
            addressType = type
            updateAddressTypeButtons()
        }
        
        isDefault = (address["is_default"] as? String) == "1"
        defaultAddressCheckbox.isSelected = isDefault
        
        latitude = address["latitude"] as? Double
        longitude = address["longitude"] as? Double
        updateLocationLabel()
    }
    
    private func setupActions() {
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func addressTypeButtonTapped(_ sender: UIButton) {
        addressType = addressTypes[sender.tag]
        updateAddressTypeButtons()
    }
    
    @objc private func defaultCheckboxTapped() {
        isDefault.toggle()
        defaultAddressCheckbox.isSelected = isDefault
    }
    
    @objc private func saveButtonTapped() {
        guard validateForm() else { return }
        saveAddress()
    }
    
    @objc private func toggleNotification() {
        showSuccessNotification.toggle()
        updateSuccessNotification()
        updateDebugLabel()
    }
    
    @objc private func continueShoppingTapped() {
        let savedAddress = createAddressDict()
        print("Navigate to PaymentPage with address: \(savedAddress)")
        dismiss(animated: true)
    }
    
    @objc private func saveAndGoBackTapped() {
        dismiss(animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Helper Methods
    private func updateAddressTypeButtons() {
        for (index, button) in addressTypeButtons.enumerated() {
            let isSelected = addressTypes[index] == addressType
            button.backgroundColor = isSelected ? UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0) : UIColor.systemGray5
            button.setTitleColor(isSelected ? .white : .black, for: .normal)
            button.layer.borderColor = isSelected ? UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor : UIColor.systemGray4.cgColor
        }
    }
    
    private func updateLocationLabel() {
        guard let lat = latitude, let lon = longitude else {
            locationLabel.isHidden = true
            return
        }
        
        locationLabel.isHidden = false
        locationLabel.text = "📍 GPS Location: \(String(format: "%.6f", lat)), \(String(format: "%.6f", lon))"
    }
    
    private func updateSuccessNotification() {
        successNotificationView.isHidden = !showSuccessNotification
        if showSuccessNotification {
            successMessageLabel.text = isEditingAddress ? "Address updated successfully!" : "Address added successfully!"
        }
    }
    
    private func updateDebugLabel() {
        let jwtStatus = jwt != nil ? "✓" : "✗"
        let keyStatus = secretKey != nil ? "✓" : "✗"
        debugLabel.text = "JWT: \(jwtStatus) | Key: \(keyStatus) | Notification: \(showSuccessNotification)"
    }
    
    private func validateForm() -> Bool {
        var isValid = true
        
        // Validate required fields
        if nameTextField.text?.isEmpty ?? true {
            showError("Please enter name")
            return false
        }
        
        if phoneTextField.text?.isEmpty ?? true {
            showError("Please enter phone number")
            return false
        }
        
        if addressLine1TextField.text?.isEmpty ?? true {
            showError("Please enter address line 1")
            return false
        }
        
        if cityTextField.text?.isEmpty ?? true {
            showError("Please enter city")
            return false
        }
        
        if stateTextField.text?.isEmpty ?? true {
            showError("Please enter state")
            return false
        }
        
        if let pincode = pincodeTextField.text, (pincode.isEmpty || pincode.count != 6 || Int(pincode) == nil) {
            showError("Please enter a valid 6-digit pincode")
            return false
        }
        
        hideError()
        return true
    }
    
    private func showError(_ message: String) {
        errorLabel.text = message
        errorMessageView.isHidden = false
        
        // Scroll to top to show error
        scrollView.setContentOffset(.zero, animated: true)
    }
    
    private func hideError() {
        errorMessageView.isHidden = true
    }
    
    private func createAddressDict() -> [String: Any] {
        var address: [String: Any] = [
            "name": nameTextField.text ?? "",
            "phonenumber": phoneTextField.text ?? "",
            "address_line1": addressLine1TextField.text ?? "",
            "address_line2": addressLine2TextField.text ?? "",
            "city": cityTextField.text ?? "",
            "state": stateTextField.text ?? "",
            "pincode": pincodeTextField.text ?? "",
            "address_type": addressType,
            "is_default": isDefault ? "1" : "0"
        ]
        
        if isEditingAddress, let initialAddress = initialAddress, let id = initialAddress["id"] {
            address["id"] = id
        }
        
        if let lat = latitude { address["latitude"] = lat }
        if let lon = longitude { address["longitude"] = lon }
        
        return address
    }
    
    private func saveAddress() {
        // Check authentication credentials
        guard let jwt = jwt, let secretKey = secretKey else {
            showError("Missing authentication credentials. Please login again.")
            return
        }
        
        // Save name to UserDefaults for future use
        if let name = nameTextField.text, !name.isEmpty {
            UserDefaults.standard.set(name, forKey: "name")
        }
        
        isLoading = true
        updateLoadingState()
        
        let urlString = isEditingAddress ?
            "https://cabnew.staging-rdegi.com/api/update_address.php" :
            "https://cabnew.staging-rdegi.com/api/addressinsert.php"
        
        guard let url = URL(string: urlString) else {
            showError("Invalid URL")
            isLoading = false
            updateLoadingState()
            return
        }
        
        var bodyData: [String: String] = [
            "jwt": jwt,
            "secretkey": secretKey,
//            "name": nameTextField.text ?? "",
            "phonenumber": phoneTextField.text ?? "",
            "address_line1": addressLine1TextField.text ?? "",
            "address_line2": addressLine2TextField.text ?? "",
            "city": cityTextField.text ?? "",
            "state": stateTextField.text ?? "",
            "pincode": pincodeTextField.text ?? "",
            "address_type": addressType,
            "is_default": isDefault ? "1" : "0"
        ]
        
        if isEditingAddress, let initialAddress = initialAddress, let id = initialAddress["id"] {
            bodyData["id"] = "\(id)"
        }
        
        if let lat = latitude, let lon = longitude {
            bodyData["latitude"] = "\(lat)"
            bodyData["longitude"] = "\(lon)"
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = bodyData.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")" }
            .joined(separator: "&")
        request.httpBody = bodyString.data(using: .utf8)
        
        // Debug: Print request details
        print("🔵 API Request:")
        print("URL: \(urlString)")
        print("Body: \(bodyString)")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                self?.updateLoadingState()
                
                if let error = error {
                    self?.showError("Failed to save address: \(error.localizedDescription)")
                    print("❌ Error: \(error)")
                    return
                }
                
                guard let data = data else {
                    self?.showError("No data received")
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📥 API Response: \(responseString)")
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("✅ Parsed JSON: \(json)")
                        
                        if let status = json["status"] as? String {
                            if status == "success" {
                                self?.hideError()
                                
                                // Show success notification
                                self?.showSuccessNotification = true
                                self?.updateSuccessNotification()
                                self?.updateDebugLabel()
                                
                                // Optionally show an alert
                                let alertTitle = self?.isEditingAddress == true ? "Success" : "Address Added"
                                let alertMessage = self?.isEditingAddress == true ? "Address updated successfully!" : "Address added successfully!"
                                
                                let alert = UIAlertController(title: alertTitle, message: alertMessage, preferredStyle: .alert)
                                alert.addAction(UIAlertAction(title: "OK", style: .default))
                                self?.present(alert, animated: true)
                                
                            } else {
                                let message = json["message"] as? String ?? "Failed to save address"
                                self?.showError(message)
                            }
                        } else {
                            self?.showError("Invalid response format")
                        }
                    }
                } catch {
                    self?.showError("Failed to parse response")
                    print("❌ JSON Error: \(error)")
                }
            }
        }.resume()
    }
    
    private func updateLoadingState() {
        if isLoading {
            loadingIndicator.startAnimating()
            saveButton.isEnabled = false
            saveButton.alpha = 0.5
        } else {
            loadingIndicator.stopAnimating()
            saveButton.isEnabled = true
            saveButton.alpha = 1.0
        }
    }
}
