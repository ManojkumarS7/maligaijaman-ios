//
//  AdminAddSubCategoryViewController.swift
//  Maligaijamaan
//
//  Created by mano on 16/06/25.
//

import UIKit
import Foundation

// MARK: - Category Model
//struct Category: Codable {
//    let id: String
//    let name: String
//    let deleteFlag: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case id, name
//        case deleteFlag = "delete_flag"
//    }
//    
//    init(from decoder: Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//        
//        // Handle id as either String or Int
//        if let idString = try? container.decode(String.self, forKey: .id) {
//            self.id = idString
//        } else if let idInt = try? container.decode(Int.self, forKey: .id) {
//            self.id = String(idInt)
//        } else {
//            self.id = ""
//        }
//        
//        // Handle name
//        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
//        self.deleteFlag = try container.decodeIfPresent(String.self, forKey: .deleteFlag)
//    }
//}

class AddSubCategoryViewController: UIViewController {
    
    // MARK: - Properties
    private var categories: [Category] = []
    private var selectedCategory: Category?
    private var selectedImage: UIImage?
    private var isLoading = false
    
    // MARK: - UI Components
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        return scrollView
    }()
    
    private lazy var contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var imageContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGreen
        imageView.layer.cornerRadius = 50
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add camera icon as default
        let cameraIcon = UIImageView(image: UIImage(systemName: "camera"))
        cameraIcon.tintColor = .white
        cameraIcon.contentMode = .scaleAspectFit
        cameraIcon.translatesAutoresizingMaskIntoConstraints = false
        imageView.addSubview(cameraIcon)
        
        NSLayoutConstraint.activate([
            cameraIcon.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            cameraIcon.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            cameraIcon.widthAnchor.constraint(equalToConstant: 30),
            cameraIcon.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        return imageView
    }()
    
    private lazy var cameraButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "camera.fill"), for: .normal)
        button.backgroundColor = .systemBlue
        button.tintColor = .white
        button.layer.cornerRadius = 15
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(cameraButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var categoryDropdown: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Select Category", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .systemBackground
        button.layer.borderColor = UIColor.systemGray3.cgColor
        button.layer.borderWidth = 1
        button.layer.cornerRadius = 8
        button.contentHorizontalAlignment = .left
        button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(categoryDropdownTapped), for: .touchUpInside)
        
        // Add dropdown arrow
        let arrowImageView = UIImageView(image: UIImage(systemName: "chevron.down"))
        arrowImageView.tintColor = .systemGray
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(arrowImageView)
        
        NSLayoutConstraint.activate([
            arrowImageView.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
            arrowImageView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 12),
            arrowImageView.heightAnchor.constraint(equalToConstant: 12)
        ])
        
        return button
    }()
    
    private lazy var categoryLabel: UILabel = {
        let label = UILabel()
        label.text = "Select Category"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var subcategoryNameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Subcategory Name"
        textField.borderStyle = .roundedRect
        textField.layer.borderColor = UIColor.systemGray3.cgColor
        textField.layer.borderWidth = 1
        textField.layer.cornerRadius = 8
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private lazy var subcategoryNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Subcategory Name"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var descriptionTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Description"
        textField.borderStyle = .roundedRect
        textField.layer.borderColor = UIColor.systemGray3.cgColor
        textField.layer.borderWidth = 1
        textField.layer.cornerRadius = 8
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private lazy var descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Description"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Save Subcategory", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        fetchCategories()
        setupKeyboardHandling()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Add all subviews to content view
        contentView.addSubview(imageContainerView)
        imageContainerView.addSubview(avatarImageView)
        imageContainerView.addSubview(cameraButton)
        
        contentView.addSubview(categoryLabel)
        contentView.addSubview(categoryDropdown)
        contentView.addSubview(subcategoryNameLabel)
        contentView.addSubview(subcategoryNameTextField)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(descriptionTextField)
        contentView.addSubview(saveButton)
        
        saveButton.addSubview(activityIndicator)
        
        setupConstraints()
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
            
            // Image Container
            imageContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            imageContainerView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageContainerView.widthAnchor.constraint(equalToConstant: 120),
            imageContainerView.heightAnchor.constraint(equalToConstant: 120),
            
            // Avatar Image View
            avatarImageView.centerXAnchor.constraint(equalTo: imageContainerView.centerXAnchor),
            avatarImageView.centerYAnchor.constraint(equalTo: imageContainerView.centerYAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 100),
            avatarImageView.heightAnchor.constraint(equalToConstant: 100),
            
            // Camera Button
            cameraButton.bottomAnchor.constraint(equalTo: avatarImageView.bottomAnchor),
            cameraButton.trailingAnchor.constraint(equalTo: avatarImageView.trailingAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 30),
            cameraButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Category Label
            categoryLabel.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: 20),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Category Dropdown
            categoryDropdown.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            categoryDropdown.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryDropdown.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryDropdown.heightAnchor.constraint(equalToConstant: 50),
            
            // Subcategory Name Label
            subcategoryNameLabel.topAnchor.constraint(equalTo: categoryDropdown.bottomAnchor, constant: 16),
            subcategoryNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subcategoryNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Subcategory Name TextField
            subcategoryNameTextField.topAnchor.constraint(equalTo: subcategoryNameLabel.bottomAnchor, constant: 8),
            subcategoryNameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subcategoryNameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subcategoryNameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Description Label
            descriptionLabel.topAnchor.constraint(equalTo: subcategoryNameTextField.bottomAnchor, constant: 16),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Description TextField
            descriptionTextField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            descriptionTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionTextField.heightAnchor.constraint(equalToConstant: 50),
            
            // Save Button
            saveButton.topAnchor.constraint(equalTo: descriptionTextField.bottomAnchor, constant: 20),
            saveButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            saveButton.widthAnchor.constraint(equalToConstant: 200),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: saveButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: saveButton.centerYAnchor)
        ])
    }
    
    private func setupNavigationBar() {
        title = "Add Subcategory"
        navigationController?.navigationBar.prefersLargeTitles = false
    }
    
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
        
        // Add tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    // MARK: - Actions
    @objc private func cameraButtonTapped() {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self
        imagePickerController.sourceType = .photoLibrary
        imagePickerController.allowsEditing = true
        present(imagePickerController, animated: true)
    }
    
    @objc private func categoryDropdownTapped() {
        let alertController = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        for category in categories {
            let action = UIAlertAction(title: category.name, style: .default) { [weak self] _ in
                self?.selectedCategory = category
                self?.categoryDropdown.setTitle(category.name, for: .normal)
            }
            alertController.addAction(action)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        alertController.addAction(cancelAction)
        
        // For iPad
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = categoryDropdown
            popover.sourceRect = categoryDropdown.bounds
        }
        
        present(alertController, animated: true)
    }
    
    @objc private func saveButtonTapped() {
        guard validateForm() else { return }
        addSubcategory()
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let keyboardHeight = keyboardFrame.cgRectValue.height
        scrollView.contentInset.bottom = keyboardHeight
        scrollView.scrollIndicatorInsets.bottom = keyboardHeight
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset.bottom = 0
        scrollView.scrollIndicatorInsets.bottom = 0
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        var isValid = true
        var errorMessage = ""
        
        if subcategoryNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage = "Please enter subcategory name"
            isValid = false
        } else if descriptionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            errorMessage = "Please enter description"
            isValid = false
        } else if selectedCategory == nil {
            errorMessage = "Please select a category"
            isValid = false
        } else if selectedImage == nil {
            errorMessage = "Please select a category image"
            isValid = false
        }
        
        if !isValid {
            showAlert(title: "Validation Error", message: errorMessage)
        }
        
        return isValid
    }
    
    // MARK: - Network Calls
    private func fetchCategories() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else {
            showAlert(title: "Error", message: "Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.showAlert(title: "Error", message: "Failed to load categories: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self?.showAlert(title: "Error", message: "No data received")
                    return
                }
                
                do {
                    let categoriesResponse = try JSONDecoder().decode([Category].self, from: data)
                    
                    // Filter out deleted categories
                    self?.categories = categoriesResponse.filter { $0.delete_flag == "0" }
                    
                    print("Categories loaded: \(self?.categories.count ?? 0)")
                } catch {
                    print("Decoding error: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to parse categories: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func addSubcategory() {
        guard let selectedCategory = selectedCategory,
              let selectedImage = selectedImage,
              let subcategoryName = subcategoryNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              let description = descriptionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            return
        }
        
        setLoading(true)
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/add_subcategory.php") else {
            setLoading(false)
            showAlert(title: "Error", message: "Invalid URL")
            return
        }
        
        // Create multipart form data
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        let httpBody = createMultipartFormData(
            boundary: boundary,
            name: subcategoryName,
            description: description,
            categoryId: selectedCategory.id,
            image: selectedImage
        )
        
        request.httpBody = httpBody
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showAlert(title: "Error", message: "Error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.showAlert(title: "Error", message: "Invalid response")
                    return
                }
                
                print("Response status: \(httpResponse.statusCode)")
                
                guard let data = data else {
                    self?.showAlert(title: "Error", message: "No data received")
                    return
                }
                
                let responseString = String(data: data, encoding: .utf8) ?? ""
                print("Raw Response body: \"\(responseString)\"")
                
                if httpResponse.statusCode == 200 {
                    self?.handleSuccessResponse(responseString)
                } else {
                    self?.showAlert(title: "Server Error", message: "Server error: \(httpResponse.statusCode)\nBody: \(responseString)")
                }
            }
        }.resume()
    }
    
    private func createMultipartFormData(boundary: String, name: String, description: String, categoryId: String, image: UIImage) -> Data {
        var data = Data()
        
        // Add text fields
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"name\"\r\n\r\n".data(using: .utf8)!)
        data.append("\(name)\r\n".data(using: .utf8)!)
        
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"description\"\r\n\r\n".data(using: .utf8)!)
        data.append("\(description)\r\n".data(using: .utf8)!)
        
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"category_id\"\r\n\r\n".data(using: .utf8)!)
        data.append("\(categoryId)\r\n".data(using: .utf8)!)
        
        // Add image
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            data.append(imageData)
            data.append("\r\n".data(using: .utf8)!)
        }
        
        data.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        return data
    }
    
    private func handleSuccessResponse(_ responseString: String) {
        // Extract the last JSON object from the response
        var cleanResponseString = responseString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let jsonStart = cleanResponseString.lastIndex(of: "{") {
            cleanResponseString = String(cleanResponseString[jsonStart...])
        }
        
        guard let data = cleanResponseString.data(using: .utf8) else {
            showAlert(title: "Error", message: "Invalid response format")
            return
        }
        
        do {
            if let responseData = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = responseData["message"] as? String {
                
                if message == "SubCategory Added successfully" {
                    showSuccessAlert()
                    clearForm()
                } else {
                    showAlert(title: "Error", message: message)
                }
            } else {
                showAlert(title: "Error", message: "Invalid response format")
            }
        } catch {
            showAlert(title: "Error", message: "Failed to parse response: \(error.localizedDescription)")
        }
    }
    
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        saveButton.isEnabled = !loading
        
        if loading {
            saveButton.setTitle("", for: .normal)
            activityIndicator.startAnimating()
        } else {
            saveButton.setTitle("Save Subcategory", for: .normal)
            activityIndicator.stopAnimating()
        }
    }
    
    private func clearForm() {
        subcategoryNameTextField.text = ""
        descriptionTextField.text = ""
        selectedCategory = nil
        selectedImage = nil
        categoryDropdown.setTitle("Select Category", for: .normal)
        
        // Reset avatar image view
        avatarImageView.image = nil
        avatarImageView.backgroundColor = .systemGreen
        
        // Re-add camera icon
        avatarImageView.subviews.forEach { $0.removeFromSuperview() }
        let cameraIcon = UIImageView(image: UIImage(systemName: "camera"))
        cameraIcon.tintColor = .white
        cameraIcon.contentMode = .scaleAspectFit
        cameraIcon.translatesAutoresizingMaskIntoConstraints = false
        avatarImageView.addSubview(cameraIcon)
        
        NSLayoutConstraint.activate([
            cameraIcon.centerXAnchor.constraint(equalTo: avatarImageView.centerXAnchor),
            cameraIcon.centerYAnchor.constraint(equalTo: avatarImageView.centerYAnchor),
            cameraIcon.widthAnchor.constraint(equalToConstant: 30),
            cameraIcon.heightAnchor.constraint(equalToConstant: 30)
        ])
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAlert() {
        let alert = UIAlertController(title: "Success", message: "Sub category added successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Deinit
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension AddSubCategoryViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
            avatarImageView.image = editedImage
            avatarImageView.backgroundColor = .clear
            
            // Remove camera icon when image is selected
            avatarImageView.subviews.forEach { $0.removeFromSuperview() }
            
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
            avatarImageView.image = originalImage
            avatarImageView.backgroundColor = .clear
            
            // Remove camera icon when image is selected
            avatarImageView.subviews.forEach { $0.removeFromSuperview() }
        }
        
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
