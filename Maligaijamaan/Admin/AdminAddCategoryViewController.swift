//
//  AdminAddCategoryViewController.swift
//  Maligaijamaan
//
//  Created by mano on 14/06/25.
//

import UIKit
import PhotosUI

class AddCategoryViewController: UIViewController {
    
    // MARK: - Properties
    private var isLoading = false {
        didSet {
            DispatchQueue.main.async {
                self.updateLoadingState()
            }
        }
    }
    
    private var avatarImage: UIImage?
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.backgroundColor = UIColor(red: 0/255, green: 103/255, blue: 126/255, alpha: 1.0)
        imageView.layer.cornerRadius = 50
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    private let cameraIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "camera.fill")
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let cameraButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: "camera.fill"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor(red: 0/255, green: 103/255, blue: 126/255, alpha: 0.8)
        button.layer.cornerRadius = 15
        return button
    }()
    
    private let categoryNameTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Category Name"
        textField.borderStyle = .roundedRect
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        textField.layer.cornerRadius = 8
        return textField
    }()
    
    private let categoryNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Category Name"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let descriptionTextField: UITextField = {
        let textField = UITextField()
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.placeholder = "Description"
        textField.borderStyle = .roundedRect
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.systemGray4.cgColor
        textField.layer.cornerRadius = 8
        return textField
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Description"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Save Category", for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 8
        return button
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        title = "Add Category"
        
        // Navigation bar setup
        navigationController?.navigationBar.backgroundColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        navigationController?.navigationBar.barTintColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        
        setupScrollView()
        setupImageSection()
        setupFormFields()
        setupSaveButton()
        setupConstraints()
        
        // Initially show camera icon
        updateImageDisplay()
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }
    
    private func setupImageSection() {
        contentView.addSubview(avatarImageView)
        contentView.addSubview(cameraIconImageView)
        contentView.addSubview(cameraButton)
    }
    
    private func setupFormFields() {
        contentView.addSubview(categoryNameLabel)
        contentView.addSubview(categoryNameTextField)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(descriptionTextField)
    }
    
    private func setupSaveButton() {
        contentView.addSubview(saveButton)
        contentView.addSubview(loadingIndicator)
    }
    
    private func setupActions() {
        cameraButton.addTarget(self, action: #selector(pickImageTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveCategoryTapped), for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(pickImageTapped))
        avatarImageView.addGestureRecognizer(tapGesture)
        avatarImageView.isUserInteractionEnabled = true
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Avatar ImageView
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            avatarImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 100),
            avatarImageView.heightAnchor.constraint(equalToConstant: 100),
            
            // Camera Icon
            cameraIconImageView.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            cameraIconImageView.centerYAnchor.constraint(equalTo: avatarImageView.centerYAnchor),
            cameraIconImageView.widthAnchor.constraint(equalToConstant: 50),
            cameraIconImageView.heightAnchor.constraint(equalToConstant: 50),
            
            // Camera Button
            cameraButton.trailingAnchor.constraint(equalTo: avatarImageView.trailingAnchor),
            cameraButton.bottomAnchor.constraint(equalTo: avatarImageView.bottomAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 30),
            cameraButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Category Name Label
            categoryNameLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 30),
            categoryNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Category Name TextField
            categoryNameTextField.topAnchor.constraint(equalTo: categoryNameLabel.bottomAnchor, constant: 8),
            categoryNameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryNameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryNameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Description Label
            descriptionLabel.topAnchor.constraint(equalTo: categoryNameTextField.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Description TextField
            descriptionTextField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            descriptionTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Save Button
            saveButton.topAnchor.constraint(equalTo: descriptionTextField.bottomAnchor, constant: 30),
            saveButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            saveButton.widthAnchor.constraint(equalToConstant: 200),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: saveButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: saveButton.centerYAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func pickImageTapped() {
        let alertController = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "Photo Library", style: .default) { _ in
            self.presentPhotoLibrary()
        })
        
        alertController.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
            self.presentCamera()
        })
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = cameraButton
            popover.sourceRect = cameraButton.bounds
        }
        
        present(alertController, animated: true)
    }
    
    @objc private func saveCategoryTapped() {
        guard validateForm() else { return }
        addCategory()
    }
    
    // MARK: - Image Picker
    private func presentPhotoLibrary() {
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            showAlert(message: "Photo library is not available")
            return
        }
        
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    private func presentCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(message: "Camera is not available")
            return
        }
        
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .camera
        picker.allowsEditing = true
        present(picker, animated: true)
    }
    
    // MARK: - Form Validation
    private func validateForm() -> Bool {
        guard let categoryName = categoryNameTextField.text, !categoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showAlert(message: "Please enter category name")
            return false
        }
        
        guard let description = descriptionTextField.text, !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showAlert(message: "Please enter description")
            return false
        }
        
        guard avatarImage != nil else {
            showAlert(message: "Please select a category image")
            return false
        }
        
        return true
    }
    
    // MARK: - API Call
    private func addCategory() {
        isLoading = true
        
        guard let categoryName = categoryNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let description = descriptionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let image = avatarImage else {
            isLoading = false
            return
        }
        
        let url = URL(string: "\(AppConfig.baseURL)api/insert_category.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        let httpBody = createMultipartBody(
            boundary: boundary,
            categoryName: categoryName,
            description: description,
            image: image
        )
        
        request.httpBody = httpBody
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.showAlert(message: "Invalid response")
                    return
                }
                
                if httpResponse.statusCode == 200 {
                    if let data = data {
                        self?.handleSuccessResponse(data: data)
                    } else {
                        self?.showSuccessAndDismiss()
                    }
                } else {
                    self?.showAlert(message: "Server error: \(httpResponse.statusCode)")
                }
            }
        }.resume()
    }
    
    private func createMultipartBody(boundary: String, categoryName: String, description: String, image: UIImage) -> Data {
        var body = Data()
        
        // Add category name
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"name\"\r\n\r\n")
        body.append("\(categoryName)\r\n")
        
        // Add description
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"description\"\r\n\r\n")
        body.append("\(description)\r\n")
        
        // Add image
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"category_image.jpg\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append(imageData)
        }
        
        body.append("\r\n--\(boundary)--\r\n")
        
        return body
    }
    
    private func handleSuccessResponse(data: Data) {
        do {
            if let jsonString = String(data: data, encoding: .utf8) {
                // Try to extract the last JSON object from the response
                let lastBraceIndex = jsonString.lastIndex(of: "{") ?? jsonString.startIndex
                let cleanedResponse = String(jsonString[lastBraceIndex...])
                
                if let cleanedData = cleanedResponse.data(using: .utf8),
                   let json = try JSONSerialization.jsonObject(with: cleanedData) as? [String: Any],
                   let message = json["message"] as? String {
                    
                    let lowercaseMessage = message.lowercased()
                    if lowercaseMessage.contains("success") || lowercaseMessage.contains("added") {
                        showSuccessAndDismiss()
                    } else {
                        showAlert(message: message)
                    }
                } else {
                    showSuccessAndDismiss()
                }
            } else {
                showSuccessAndDismiss()
            }
        } catch {
            print("JSON parsing error: \(error)")
            showSuccessAndDismiss()
        }
    }
    
    // MARK: - Helper Methods
    private func updateImageDisplay() {
        if let image = avatarImage {
            avatarImageView.image = image
            cameraIconImageView.isHidden = true
        } else {
            avatarImageView.image = nil
            cameraIconImageView.isHidden = false
        }
    }
    
    private func updateLoadingState() {
        if isLoading {
            loadingIndicator.startAnimating()
            saveButton.setTitle("", for: .normal)
            saveButton.isEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            saveButton.setTitle("Save Category", for: .normal)
            saveButton.isEnabled = true
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAndDismiss() {
        let alert = UIAlertController(title: "Success", message: "Category added successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension AddCategoryViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let editedImage = info[.editedImage] as? UIImage {
            avatarImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            avatarImage = originalImage
        }
        
        updateImageDisplay()
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

// MARK: - Data Extension
extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
