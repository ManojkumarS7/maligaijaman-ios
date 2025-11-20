//
//  AdminSubCategoryDetailViewController.swift
//  Maligaijamaan
//
//  Created by mano on 16/06/25.
//

import UIKit
import Photos
import PhotosUI

// MARK: - Category Model
struct AdminSubCategoryModel {
    let id: String
    let name: String
    
    init(from json: [String: Any]) {
        self.id = json["id"] as? String ?? ""
        self.name = json["name"] as? String ?? ""
    }
}

// MARK: - AdminSubCategoryDetailViewController
class AdminSubCategoryDetailViewController: UIViewController {
    
    // MARK: - Properties
    private let subCategoryId: String
    private let categoryId: String
    private var selectedCategoryId: String?
    private var categories: [AdminSubCategoryModel] = []
    private var selectedImage: UIImage?
    private var isLoading = false
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    private let imageContainerView = UIView()
    private let subcategoryImageView = UIImageView()
    private let cameraButton = UIButton(type: .system)
    
    private let nameTextField = UITextField()
    private let descriptionTextView = UITextView()
    private let categoryPickerView = UIPickerView()
    private let categoryTextField = UITextField()
    
    private let updateButton = UIButton(type: .system)
    
    // MARK: - Initialization
    init(subCategoryId: String, name: String, description: String, imageUrl: String, categoryId: String) {
        self.subCategoryId = subCategoryId
        self.categoryId = categoryId
        self.selectedCategoryId = categoryId
        super.init(nibName: nil, bundle: nil)
        
        // Set initial values
        nameTextField.text = name
        descriptionTextView.text = description
        
        // Load image if URL is provided
        if !imageUrl.isEmpty {
            loadImage(from: imageUrl)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        fetchCategories()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Navigation Bar
        setupNavigationBar()
        
        // Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Loading Indicator
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        
        // Image Container
        setupImageContainer()
        
        // Text Fields
        setupTextFields()
        
        // Category Picker
        setupCategoryPicker()
        
        // Update Button
        setupUpdateButton()
        
        // Add all components to content view
        [imageContainerView, nameTextField, descriptionTextView, categoryTextField, updateButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }
    
    private func setupNavigationBar() {
        title = "Edit Subcategory"
        navigationController?.navigationBar.backgroundColor = .systemBackground
        navigationController?.navigationBar.tintColor = .systemBlue
        
        // Back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        
        // Delete button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "trash"),
            style: .plain,
            target: self,
            action: #selector(deleteButtonTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = .systemRed
    }
    
    private func setupImageContainer() {
        imageContainerView.layer.cornerRadius = 12
        imageContainerView.backgroundColor = .systemGray5
        
        // Image View
        subcategoryImageView.translatesAutoresizingMaskIntoConstraints = false
        subcategoryImageView.contentMode = .scaleAspectFill
        subcategoryImageView.clipsToBounds = true
        subcategoryImageView.layer.cornerRadius = 12
        subcategoryImageView.backgroundColor = .systemGray5
        subcategoryImageView.image = UIImage(systemName: "photo")
        subcategoryImageView.tintColor = .systemGray3
        
        // Camera Button
        cameraButton.translatesAutoresizingMaskIntoConstraints = false
        cameraButton.backgroundColor = .systemGreen
        cameraButton.layer.cornerRadius = 20
        cameraButton.setImage(UIImage(systemName: "camera.fill"), for: .normal)
        cameraButton.tintColor = .white
        cameraButton.addTarget(self, action: #selector(cameraButtonTapped), for: .touchUpInside)
        
        imageContainerView.addSubview(subcategoryImageView)
        imageContainerView.addSubview(cameraButton)
        
        // Add tap gesture to image container
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageContainerTapped))
        imageContainerView.addGestureRecognizer(tapGesture)
        imageContainerView.isUserInteractionEnabled = true
    }
    
    private func setupTextFields() {
        // Name TextField
        nameTextField.borderStyle = .roundedRect
        nameTextField.placeholder = "Subcategory Name"
        nameTextField.font = UIFont.systemFont(ofSize: 16)
        
        // Description TextView
        descriptionTextView.layer.borderColor = UIColor.systemGray4.cgColor
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.cornerRadius = 8
        descriptionTextView.font = UIFont.systemFont(ofSize: 16)
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }
    
    private func setupCategoryPicker() {
        categoryTextField.borderStyle = .roundedRect
        categoryTextField.placeholder = "Select Category"
        categoryTextField.font = UIFont.systemFont(ofSize: 16)
        categoryTextField.isUserInteractionEnabled = true
        
        categoryPickerView.delegate = self
        categoryPickerView.dataSource = self
        
        categoryTextField.inputView = categoryPickerView
        
        // Add toolbar with Done button
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(categoryPickerDone))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.items = [flexSpace, doneButton]
        categoryTextField.inputAccessoryView = toolbar
    }
    
    private func setupUpdateButton() {
        updateButton.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        updateButton.setTitle("Update Subcategory", for: .normal)
        updateButton.setTitleColor(.white, for: .normal)
        updateButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        updateButton.layer.cornerRadius = 8
        updateButton.addTarget(self, action: #selector(updateButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Constraints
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
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Image Container
            imageContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            imageContainerView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageContainerView.widthAnchor.constraint(equalToConstant: 200),
            imageContainerView.heightAnchor.constraint(equalToConstant: 200),
            
            // Subcategory Image
            subcategoryImageView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            subcategoryImageView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            subcategoryImageView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            subcategoryImageView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            // Camera Button
            cameraButton.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: -8),
            cameraButton.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor, constant: -8),
            cameraButton.widthAnchor.constraint(equalToConstant: 40),
            cameraButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Name TextField
            nameTextField.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: 32),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Description TextView
            descriptionTextView.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 16),
            descriptionTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 100),
            
            // Category TextField
            categoryTextField.topAnchor.constraint(equalTo: descriptionTextView.bottomAnchor, constant: 16),
            categoryTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // Update Button
            updateButton.topAnchor.constraint(equalTo: categoryTextField.bottomAnchor, constant: 32),
            updateButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            updateButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            updateButton.heightAnchor.constraint(equalToConstant: 50),
            updateButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func deleteButtonTapped() {
        showDeleteConfirmation()
    }
    
    @objc private func cameraButtonTapped() {
        showImagePickerOptions()
    }
    
    @objc private func imageContainerTapped() {
        showImagePickerOptions()
    }
    
    @objc private func categoryPickerDone() {
        view.endEditing(true)
    }
    
    @objc private func updateButtonTapped() {
        updateSubCategory()
    }
    
    // MARK: - Image Picker
    private func showImagePickerOptions() {
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "Choose from Gallery", style: .default) { _ in
            self.presentImagePicker(sourceType: .photoLibrary)
        })
        
        alertController.addAction(UIAlertAction(title: "Take a Picture", style: .default) { _ in
            self.presentImagePicker(sourceType: .camera)
        })
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad
        if let popover = alertController.popoverPresentationController {
            popover.sourceView = cameraButton
            popover.sourceRect = cameraButton.bounds
        }
        
        present(alertController, animated: true)
    }
    
    private func presentImagePicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else {
            showAlert(title: "Error", message: "Source type not available")
            return
        }
        
        let imagePickerController = UIImagePickerController()
        imagePickerController.sourceType = sourceType
        imagePickerController.delegate = self
        imagePickerController.allowsEditing = true
        
        present(imagePickerController, animated: true)
    }
    
    // MARK: - Network Calls
    private func fetchCategories() {
        setLoading(true)
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else {
            showError("Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showError("Failed to load categories: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self?.showError("No data received")
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                        self?.categories = json
                            .filter { ($0["delete_flag"] as? String) == "0" }
                            .map { AdminSubCategoryModel (from: $0) }
                        
                        self?.categoryPickerView.reloadAllComponents()
                        self?.updateCategoryTextField()
                    }
                } catch {
                    self?.showError("Failed to parse categories: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func updateSubCategory() {
        guard let selectedCategoryId = selectedCategoryId else {
            showAlert(title: "Error", message: "Please select a category")
            return
        }
        
        setLoading(true)
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/update_subcategory.php") else {
            showError("Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add text fields
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(subCategoryId)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"name\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(nameTextField.text ?? "")\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"description\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(descriptionTextView.text ?? "")\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"category_id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(selectedCategoryId)\r\n".data(using: .utf8)!)
        
        // Add image if selected
        if let selectedImage = selectedImage,
           let imageData = selectedImage.jpegData(compressionQuality: 0.85) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showError("Error updating subcategory: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        self?.showAlert(title: "Success", message: "Subcategory updated successfully") {
                            self?.navigationController?.popViewController(animated: true)
                        }
                    } else {
                        self?.showError("Failed to update subcategory: Status code \(httpResponse.statusCode)")
                    }
                }
            }
        }.resume()
    }
    
    private func deleteSubCategory() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/delete_subcategory.php") else {
            showError("Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let postData = "id=\(subCategoryId)".data(using: .utf8)
        request.httpBody = postData
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.showError("Failed to delete subcategory: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        self?.showAlert(title: "Success", message: "Subcategory deleted successfully") {
                            self?.navigationController?.popViewController(animated: true)
                        }
                    } else {
                        self?.showError("Failed to delete subcategory")
                    }
                }
            }
        }.resume()
    }
    
    // MARK: - Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading {
            loadingIndicator.startAnimating()
            updateButton.isEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            updateButton.isEnabled = true
        }
    }
    
    private func showError(_ message: String) {
        showAlert(title: "Error", message: message)
    }
    
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alertController, animated: true)
    }
    
    private func showDeleteConfirmation() {
        let alertController = UIAlertController(
            title: "Delete Subcategory",
            message: "Are you sure you want to delete this subcategory?",
            preferredStyle: .alert
        )
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alertController.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            self.deleteSubCategory()
        })
        
        present(alertController, animated: true)
    }
    
    private func updateCategoryTextField() {
        if let selectedCategoryId = selectedCategoryId,
           let category = categories.first(where: { $0.id == selectedCategoryId }) {
            categoryTextField.text = category.name
        } else if !categories.isEmpty {
            categoryTextField.text = "Select Category"
        } else {
            categoryTextField.text = "No categories found"
        }
    }
    
    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            
            DispatchQueue.main.async {
                self?.subcategoryImageView.image = image
            }
        }.resume()
    }
}

// MARK: - UIPickerViewDataSource & UIPickerViewDelegate
extension AdminSubCategoryDetailViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return categories.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return categories[row].name
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedCategoryId = categories[row].id
        categoryTextField.text = categories[row].name
    }
}

// MARK: - UIImagePickerControllerDelegate
extension AdminSubCategoryDetailViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        var selectedImage: UIImage?
        
        if let editedImage = info[.editedImage] as? UIImage {
            selectedImage = editedImage
        } else if let originalImage = info[.originalImage] as? UIImage {
            selectedImage = originalImage
        }
        
        if let image = selectedImage {
            self.selectedImage = image
            subcategoryImageView.image = image
        }
        
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
