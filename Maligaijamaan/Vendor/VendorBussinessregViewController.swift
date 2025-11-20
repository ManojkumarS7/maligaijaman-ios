//
//  VendorBussinessregViewController.swift
//  Maligaijamaan
//
//  Created by mano on 30/06/25.
//

import UIKit
import Photos

class BusinessIDViewController: UIViewController {
    
    // MARK: - UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    
    private let titleLabel = UILabel()
    private let businessIdTextField = UITextField()
    private let imageUploadLabel = UILabel()
    private let imageUploadContainer = UIView()
    private let imageView = UIImageView()
    private let uploadPlaceholderView = UIView()
    private let uploadIconImageView = UIImageView()
    private let uploadLabel = UILabel()
    private let changeImageButton = UIButton(type: .system)
    private let completeSignupButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    private var selectedImage: UIImage?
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
        
        // Configure title label
        titleLabel.text = "Please provide your business identification details"
        titleLabel.font = UIFont.systemFont(ofSize: 16)
        titleLabel.numberOfLines = 0
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure business ID text field
        setupTextField(businessIdTextField, placeholder: "Business ID/Registration Number")
        
        // Configure image upload label
        imageUploadLabel.text = "Upload Business Document/Image"
        imageUploadLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        imageUploadLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure image upload container
        imageUploadContainer.layer.borderWidth = 1
        imageUploadContainer.layer.borderColor = UIColor.systemGray4.cgColor
        imageUploadContainer.layer.cornerRadius = 8
        imageUploadContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageContainerTapped))
        imageUploadContainer.addGestureRecognizer(tapGesture)
        
        // Configure image view
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isHidden = true
        
        // Configure upload placeholder
        uploadPlaceholderView.translatesAutoresizingMaskIntoConstraints = false
        
        uploadIconImageView.image = UIImage(systemName: "icloud.and.arrow.up")
        uploadIconImageView.tintColor = .systemGray
        uploadIconImageView.contentMode = .scaleAspectFit
        uploadIconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        uploadLabel.text = "Tap to upload image"
        uploadLabel.textColor = .systemGray
        uploadLabel.textAlignment = .center
        uploadLabel.font = UIFont.systemFont(ofSize: 14)
        uploadLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Configure change image button
        changeImageButton.setTitle("Change Image", for: .normal)
        changeImageButton.addTarget(self, action: #selector(changeImageButtonTapped), for: .touchUpInside)
        changeImageButton.translatesAutoresizingMaskIntoConstraints = false
        changeImageButton.isHidden = true
        
        // Configure complete signup button
        completeSignupButton.setTitle("Complete Signup", for: .normal)
        completeSignupButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        completeSignupButton.setTitleColor(.white, for: .normal)
        completeSignupButton.layer.cornerRadius = 8
        completeSignupButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        completeSignupButton.translatesAutoresizingMaskIntoConstraints = false
        completeSignupButton.addTarget(self, action: #selector(completeSignupButtonTapped), for: .touchUpInside)
        
        // Configure activity indicator
        activityIndicator.color = .white
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        
        // Add views to hierarchy
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)
        
        imageUploadContainer.addSubview(imageView)
        imageUploadContainer.addSubview(uploadPlaceholderView)
        uploadPlaceholderView.addSubview(uploadIconImageView)
        uploadPlaceholderView.addSubview(uploadLabel)
        
        completeSignupButton.addSubview(activityIndicator)
        
        // Add views to stack view
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(UIView()) // Spacer
        stackView.addArrangedSubview(businessIdTextField)
        stackView.addArrangedSubview(imageUploadLabel)
        stackView.addArrangedSubview(imageUploadContainer)
        stackView.addArrangedSubview(changeImageButton)
        stackView.addArrangedSubview(UIView()) // Spacer
        stackView.addArrangedSubview(completeSignupButton)
    }
    
    private func setupTextField(_ textField: UITextField, placeholder: String) {
        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        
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
            
            // Image upload container constraints
            imageUploadContainer.heightAnchor.constraint(equalToConstant: 150),
            
            // Image view constraints
            imageView.topAnchor.constraint(equalTo: imageUploadContainer.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: imageUploadContainer.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: imageUploadContainer.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: imageUploadContainer.bottomAnchor),
            
            // Upload placeholder constraints
            uploadPlaceholderView.centerXAnchor.constraint(equalTo: imageUploadContainer.centerXAnchor),
            uploadPlaceholderView.centerYAnchor.constraint(equalTo: imageUploadContainer.centerYAnchor),
            
            // Upload icon constraints
            uploadIconImageView.topAnchor.constraint(equalTo: uploadPlaceholderView.topAnchor),
            uploadIconImageView.centerXAnchor.constraint(equalTo: uploadPlaceholderView.centerXAnchor),
            uploadIconImageView.widthAnchor.constraint(equalToConstant: 40),
            uploadIconImageView.heightAnchor.constraint(equalToConstant: 40),
            
            // Upload label constraints
            uploadLabel.topAnchor.constraint(equalTo: uploadIconImageView.bottomAnchor, constant: 8),
            uploadLabel.leadingAnchor.constraint(equalTo: uploadPlaceholderView.leadingAnchor),
            uploadLabel.trailingAnchor.constraint(equalTo: uploadPlaceholderView.trailingAnchor),
            uploadLabel.bottomAnchor.constraint(equalTo: uploadPlaceholderView.bottomAnchor),
            
            // Complete signup button constraints
            completeSignupButton.heightAnchor.constraint(equalToConstant: 50),
            
            // Activity indicator constraints
            activityIndicator.centerXAnchor.constraint(equalTo: completeSignupButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: completeSignupButton.centerYAnchor)
        ])
    }
    
    private func setupNavigationBar() {
        title = "Business Identification"
        navigationController?.navigationBar.backgroundColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .black
    }
    
    // MARK: - Actions
    @objc private func imageContainerTapped() {
        pickImage()
    }
    
    @objc private func changeImageButtonTapped() {
        pickImage()
    }
    
    @objc private func completeSignupButtonTapped() {
        if validateForm() {
            submitAllData()
        }
    }
    
    // MARK: - Image Picker
    private func pickImage() {
        let alertController = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
            self.presentImagePicker(sourceType: .camera)
        })
        
        alertController.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in
            self.presentImagePicker(sourceType: .photoLibrary)
        })
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // Handle iPad
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = imageUploadContainer
            popover.sourceRect = imageUploadContainer.bounds
        }
        
        present(alertController, animated: true)
    }
    
    private func presentImagePicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else {
            showAlert(title: "Error", message: "Source type not available")
            return
        }
        
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = sourceType
        imagePicker.delegate = self
        imagePicker.allowsEditing = true
        
        present(imagePicker, animated: true)
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        var isValid = true
        var errorMessage = ""
        
        if businessIdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage += "Business ID is required.\n"
            isValid = false
        }
        
        if selectedImage == nil {
            errorMessage += "Please upload an image.\n"
            isValid = false
        }
        
        if !isValid {
            showAlert(title: "Validation Error", message: errorMessage.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        
        return isValid
    }
    
    // MARK: - Data Submission
    private func submitAllData() {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            do {
                // Store business ID
                let userDefaults = UserDefaults.standard
                userDefaults.set(self.businessIdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), forKey: "business_id")
                userDefaults.synchronize()
                
                // Retrieve all stored values
                let allValues = self.getAllStoredValues()
                
                // Debug: Print all stored values
                print("Stored values: \(allValues)")
                
                // Prepare payload
                let payload = self.preparePayload(from: allValues)
                print("Final payload: \(payload)")
                
                // Submit to API
                self.submitToAPI(payload: payload) { [weak self] success, message in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        if success {
                            self?.handleSuccessfulSignup()
                        } else {
                            self?.showAlert(title: "Error", message: message ?? "Signup failed. Please try again.")
                        }
                    }
                }
                
            } catch {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.showAlert(title: "Error", message: "Error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func getAllStoredValues() -> [String: String] {
        let userDefaults = UserDefaults.standard
        let keys = [
            "vendor_name", "vendor_email", "vendor_password", "vendor_phone",
            "store_name", "store_address", "city", "state", "pincode", "description",
            "opening_time", "closing_time", "categories", "acc_holder_name", "acc_no",
            "bank_name", "branch", "ifsc", "business_id"
        ]
        
        var values: [String: String] = [:]
        for key in keys {
            values[key] = userDefaults.string(forKey: key) ?? ""
        }
        
        return values
    }
    
    private func preparePayload(from allValues: [String: String]) -> [String: String] {
        return [
            "name": allValues["vendor_name"] ?? "",
            "username": allValues["vendor_email"] ?? "",
            "password": allValues["vendor_password"] ?? "",
            "phone": allValues["vendor_phone"] ?? "",
            "store_name": allValues["store_name"] ?? "",
            "store_address": allValues["store_address"] ?? "",
            "city": allValues["city"] ?? "",
            "state": allValues["state"] ?? "",
            "categories": allValues["categories"] ?? "",
            "description": allValues["description"] ?? "",
            "pincode": allValues["pincode"] ?? "",
            "opening_time": allValues["opening_time"] ?? "",
            "closing_time": allValues["closing_time"] ?? "",
            "acc_holder_name": allValues["acc_holder_name"] ?? "",
            "acc_no": allValues["acc_no"] ?? "",
            "bank_name": allValues["bank_name"] ?? "",
            "branch": allValues["branch"] ?? "",
            "ifsc": allValues["ifsc"] ?? "",
            "business_id": allValues["business_id"] ?? ""
        ]
    }
    
    private func submitToAPI(payload: [String: String], completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/vendor_signup.php") else {
            completion(false, "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add form fields
        for (key, value) in payload {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        // Add image file
        if let image = selectedImage,
           let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"business_image.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let data = data else {
                completion(false, "No data received")
                return
            }
            
            let responseString = String(data: data, encoding: .utf8) ?? ""
            print("Raw response: \(responseString)")
            
            // Handle response
            if responseString.contains("User Name Already Exist") {
                completion(false, "User name already exists. Please use a different email address.")
                return
            }
            
            if responseString.contains("User registered successfully") {
                completion(true, "Registration successful")
            } else {
                // Try to parse JSON response
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        completion(false, message)
                    } else {
                        completion(false, "Registration failed. Please try again.")
                    }
                } catch {
                    completion(false, "Registration failed. Please try again.")
                }
            }
        }
        
        task.resume()
    }
    
    private func handleSuccessfulSignup() {
        cleanupSignupData()
        
        // Navigate to login screen
        let loginVC = VendorLoginViewController()
        navigationController?.setViewControllers([loginVC], animated: true)
    }
    
    private func cleanupSignupData() {
        let userDefaults = UserDefaults.standard
        let keysToRemove = [
            "vendor_name", "vendor_email", "vendor_password", "vendor_phone",
            "store_name", "store_address", "city", "state", "pincode", "description",
            "opening_time", "closing_time", "categories", "acc_holder_name", "acc_no",
            "bank_name", "branch", "ifsc", "business_id"
        ]
        
        for key in keysToRemove {
            userDefaults.removeObject(forKey: key)
        }
        
        userDefaults.synchronize()
    }
    
    // MARK: - Helper Methods
    private func updateLoadingState() {
        completeSignupButton.isEnabled = !isLoading
        
        if isLoading {
            completeSignupButton.setTitle("", for: .normal)
            activityIndicator.startAnimating()
        } else {
            completeSignupButton.setTitle("Complete Signup", for: .normal)
            activityIndicator.stopAnimating()
        }
    }
    
    private func updateImageUI() {
        if selectedImage != nil {
            imageView.image = selectedImage
            imageView.isHidden = false
            uploadPlaceholderView.isHidden = true
            changeImageButton.isHidden = false
        } else {
            imageView.isHidden = true
            uploadPlaceholderView.isHidden = false
            changeImageButton.isHidden = true
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension BusinessIDViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
        }
        
        updateImageUI()
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}


