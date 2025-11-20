//
//  VendorAddProductViewController.swift
//  Maligaijamaan
//
//  Created by mano on 19/06/25.
//
import UIKit
import AVFoundation
import Photos

//// MARK: - Models
//struct Category: Codable {
//    let id: String
//    let name: String
//    let deleteFlag: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case id, name
//        case deleteFlag = "delete_flag"
//    }
//}
//
//struct SubCategory: Codable {
//    let id: String
//    let name: String
//    let deleteFlag: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case id, name
//        case deleteFlag = "delete_flag"
//    }
//}

// MARK: - Main View Controller
class VendorAddProductsViewController: UIViewController {
    
    // MARK: - Properties
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    private var stackView: UIStackView!
    
    private var productImageView: UIImageView!
    private var cameraButton: UIButton!
    private var defaultCameraIcon: UIImageView!
    
    private var categoryDropdown: UIButton!
    private var subcategoryDropdown: UIButton!
    private var unitDropdown: UIButton!
    
    private var productNameTextField: UITextField!
    private var productVariationTextField: UITextField!
    private var productPriceTextField: UITextField!
    private var productQuantityTextField: UITextField!
    private var productStockTextField: UITextField!
    private var productCodeTextField: UITextField!
    private var descriptionTextView: UITextView!
    private var descriptionPlaceholderLabel: UILabel!
    
    private var saveButton: UIButton!
    private var loadingIndicator: UIActivityIndicatorView!
    
    private var categories: [Category] = []
    private var subcategories: [SubCategory] = []
    private var selectedCategory: Category?
    private var selectedSubcategory: SubCategory?
    private var selectedImage: UIImage?
    private var selectedUnitType = "kg"
    
    private let units = ["mg", "kg", "g", "ml", "L", "pc", "pk", "btl", "can", "bx", "ctn", "cs"]
    private let storage = SecureStorage.shared
    
    private var isLoading = false {
        didSet {
            DispatchQueue.main.async {
                if self.isLoading {
                    self.loadingIndicator.startAnimating()
                    self.saveButton.isHidden = true
                } else {
                    self.loadingIndicator.stopAnimating()
                    self.saveButton.isHidden = false
                }
            }
        }
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        fetchCategories()
        fetchSubCategories()
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // Navigation
        title = "Add Product"
        navigationController?.navigationBar.backgroundColor = .white
        
        // Scroll View
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Stack View
        stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        setupImageSection()
        setupFormFields()
        setupSaveButton()
        setupLoadingIndicator()
        
        // Keyboard observers
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    private func setupImageSection() {
        let imageContainer = UIView()
        imageContainer.translatesAutoresizingMaskIntoConstraints = false
        
        productImageView = UIImageView()
        productImageView.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        productImageView.layer.cornerRadius = 50
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Default camera icon - Fixed icon name
        defaultCameraIcon = UIImageView(image: UIImage(systemName: "camera"))
        defaultCameraIcon.tintColor = .white
        defaultCameraIcon.translatesAutoresizingMaskIntoConstraints = false
        productImageView.addSubview(defaultCameraIcon)
        
        cameraButton = UIButton(type: .system)
        cameraButton.setImage(UIImage(systemName: "camera.fill"), for: .normal)
        cameraButton.tintColor = .white
        cameraButton.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        cameraButton.layer.cornerRadius = 15
        cameraButton.addTarget(self, action: #selector(pickImage), for: .touchUpInside)
        cameraButton.translatesAutoresizingMaskIntoConstraints = false
        
        imageContainer.addSubview(productImageView)
        imageContainer.addSubview(cameraButton)
        
        NSLayoutConstraint.activate([
            productImageView.centerXAnchor.constraint(equalTo: imageContainer.centerXAnchor),
            productImageView.topAnchor.constraint(equalTo: imageContainer.topAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 100),
            productImageView.heightAnchor.constraint(equalToConstant: 100),
            
            defaultCameraIcon.centerXAnchor.constraint(equalTo: productImageView.centerXAnchor),
            defaultCameraIcon.centerYAnchor.constraint(equalTo: productImageView.centerYAnchor),
            defaultCameraIcon.widthAnchor.constraint(equalToConstant: 40),
            defaultCameraIcon.heightAnchor.constraint(equalToConstant: 40),
            
            cameraButton.bottomAnchor.constraint(equalTo: productImageView.bottomAnchor),
            cameraButton.trailingAnchor.constraint(equalTo: productImageView.trailingAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 30),
            cameraButton.heightAnchor.constraint(equalToConstant: 30),
            
            imageContainer.bottomAnchor.constraint(equalTo: productImageView.bottomAnchor)
        ])
        
        stackView.addArrangedSubview(imageContainer)
    }
    
    private func setupFormFields() {
        // Category Dropdown
        categoryDropdown = createDropdownButton(title: "Select Category")
        categoryDropdown.addTarget(self, action: #selector(showCategoryPicker), for: .touchUpInside)
        stackView.addArrangedSubview(categoryDropdown)
        
        // Subcategory Dropdown
        subcategoryDropdown = createDropdownButton(title: "Select SubCategory")
        subcategoryDropdown.addTarget(self, action: #selector(showSubcategoryPicker), for: .touchUpInside)
        stackView.addArrangedSubview(subcategoryDropdown)
        
        // Product Name
        productNameTextField = createTextField(placeholder: "Product Name")
        stackView.addArrangedSubview(productNameTextField)
        
        // Product Variation
        productVariationTextField = createTextField(placeholder: "Product Variation")
        stackView.addArrangedSubview(productVariationTextField)
        
        // Price
        productPriceTextField = createTextField(placeholder: "Price")
        productPriceTextField.keyboardType = .decimalPad
        stackView.addArrangedSubview(productPriceTextField)
        
        // Quantity
        productQuantityTextField = createTextField(placeholder: "Quantity")
        productQuantityTextField.keyboardType = .numberPad
        stackView.addArrangedSubview(productQuantityTextField)
        
        // Stock
        productStockTextField = createTextField(placeholder: "Stock")
        productStockTextField.keyboardType = .numberPad
        stackView.addArrangedSubview(productStockTextField)
        
        // Unit Dropdown
        unitDropdown = createDropdownButton(title: selectedUnitType)
        unitDropdown.addTarget(self, action: #selector(showUnitPicker), for: .touchUpInside)
        stackView.addArrangedSubview(unitDropdown)
        
        // Product Code
        productCodeTextField = createTextField(placeholder: "Product Code")
        stackView.addArrangedSubview(productCodeTextField)
        
        // Description TextView Container
        let descriptionContainer = UIView()
        descriptionContainer.translatesAutoresizingMaskIntoConstraints = false
        
        descriptionTextView = UITextView()
        descriptionTextView.font = UIFont.systemFont(ofSize: 16)
        descriptionTextView.backgroundColor = .white
        descriptionTextView.textColor = .darkText
        descriptionTextView.layer.borderColor = UIColor.lightGray.cgColor
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.cornerRadius = 8
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        descriptionTextView.delegate = self
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        
        descriptionPlaceholderLabel = UILabel()
        descriptionPlaceholderLabel.text = "Description"
        descriptionPlaceholderLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionPlaceholderLabel.textColor = .lightGray
        descriptionPlaceholderLabel.translatesAutoresizingMaskIntoConstraints = false
        
        descriptionContainer.addSubview(descriptionTextView)
        descriptionContainer.addSubview(descriptionPlaceholderLabel)
        
        NSLayoutConstraint.activate([
            descriptionTextView.topAnchor.constraint(equalTo: descriptionContainer.topAnchor),
            descriptionTextView.leadingAnchor.constraint(equalTo: descriptionContainer.leadingAnchor),
            descriptionTextView.trailingAnchor.constraint(equalTo: descriptionContainer.trailingAnchor),
            descriptionTextView.bottomAnchor.constraint(equalTo: descriptionContainer.bottomAnchor),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 100),
            
            descriptionPlaceholderLabel.topAnchor.constraint(equalTo: descriptionTextView.topAnchor, constant: 8),
            descriptionPlaceholderLabel.leadingAnchor.constraint(equalTo: descriptionTextView.leadingAnchor, constant: 12)
        ])
        
        stackView.addArrangedSubview(descriptionContainer)
    }
    
    private func createTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.heightAnchor.constraint(equalToConstant: 44).isActive = true
        return textField
    }
    
    private func createDropdownButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
        button.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.lightGray.cgColor
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        
        let chevron = UIImageView(image: UIImage(systemName: "chevron.down"))
        chevron.tintColor = .gray
        chevron.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(chevron)
        
        NSLayoutConstraint.activate([
            chevron.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            chevron.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -12)
        ])
        
        return button
    }
    
    private func setupSaveButton() {
        saveButton = UIButton(type: .system)
        saveButton.setTitle("Save Product", for: .normal)
        saveButton.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 8
        saveButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        saveButton.addTarget(self, action: #selector(saveProduct), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        stackView.addArrangedSubview(saveButton)
    }
    
    private func setupLoadingIndicator() {
        loadingIndicator = UIActivityIndicatorView(style: .large)
        loadingIndicator.color = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        stackView.addArrangedSubview(loadingIndicator)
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
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    // MARK: - Keyboard Handling
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardFrame.height, right: 0)
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
    }
    
    // MARK: - Actions
    @objc private func pickImage() {
        let alert = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Camera", style: .default) { _ in
            self.openCamera()
        })
        
        alert.addAction(UIAlertAction(title: "Gallery", style: .default) { _ in
            self.openGallery()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // iPad support
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = cameraButton
            popoverController.sourceRect = cameraButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
        
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = .camera
        imagePicker.delegate = self
        present(imagePicker, animated: true)
    }
    
    private func openGallery() {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = .photoLibrary
        imagePicker.delegate = self
        present(imagePicker, animated: true)
    }
    
    @objc private func showCategoryPicker() {
        let alert = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        for category in categories {
            alert.addAction(UIAlertAction(title: category.name, style: .default) { _ in
                self.selectedCategory = category
                self.categoryDropdown.setTitle(category.name, for: .normal)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // iPad support
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = categoryDropdown
            popoverController.sourceRect = categoryDropdown.bounds
        }
        
        present(alert, animated: true)
    }
    
    @objc private func showSubcategoryPicker() {
        let alert = UIAlertController(title: "Select SubCategory", message: nil, preferredStyle: .actionSheet)
        
        for subcategory in subcategories {
            alert.addAction(UIAlertAction(title: subcategory.name, style: .default) { _ in
                self.selectedSubcategory = subcategory
                self.subcategoryDropdown.setTitle(subcategory.name, for: .normal)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // iPad support
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = subcategoryDropdown
            popoverController.sourceRect = subcategoryDropdown.bounds
        }
        
        present(alert, animated: true)
    }
    
    @objc private func showUnitPicker() {
        let alert = UIAlertController(title: "Select Unit", message: nil, preferredStyle: .actionSheet)
        
        for unit in units {
            alert.addAction(UIAlertAction(title: unit, style: .default) { _ in
                self.selectedUnitType = unit
                self.unitDropdown.setTitle(unit, for: .normal)
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // iPad support
        if let popoverController = alert.popoverPresentationController {
            popoverController.sourceView = unitDropdown
            popoverController.sourceRect = unitDropdown.bounds
        }
        
        present(alert, animated: true)
    }
    
    @objc private func saveProduct() {
        guard validateForm() else { return }
        
        isLoading = true
        
        guard let vendorId = storage.read(key: "vendor_id") else {
            showAlert(message: "Vendor ID not found. Please login again.")
            isLoading = false
            return
        }
        
        uploadProduct(vendorId: vendorId)
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        guard let productName = productNameTextField.text, !productName.isEmpty else {
            showAlert(message: "Please enter product name")
            return false
        }
        
        guard let productVariation = productVariationTextField.text, !productVariation.isEmpty else {
            showAlert(message: "Please enter product variation")
            return false
        }
        
        guard let price = productPriceTextField.text, !price.isEmpty else {
            showAlert(message: "Please enter price")
            return false
        }
        
        guard let quantity = productQuantityTextField.text, !quantity.isEmpty else {
            showAlert(message: "Please enter quantity")
            return false
        }
        
        guard let stock = productStockTextField.text, !stock.isEmpty else {
            showAlert(message: "Please enter stock")
            return false
        }
        
        guard let productCode = productCodeTextField.text, !productCode.isEmpty else {
            showAlert(message: "Please enter product code")
            return false
        }
        
        guard !descriptionTextView.text.isEmpty else {
            showAlert(message: "Please enter description")
            return false
        }
        
        guard selectedCategory != nil else {
            showAlert(message: "Please select a category")
            return false
        }
        
        guard selectedSubcategory != nil else {
            showAlert(message: "Please select a subcategory")
            return false
        }
        
        guard selectedImage != nil else {
            showAlert(message: "Please select a product image")
            return false
        }
        
        return true
    }
    
    // MARK: - Network Calls
    private func fetchCategories() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self, let data = data, error == nil else {
                print("Error fetching categories: \(error?.localizedDescription ?? "unknown")")
                return
            }
            
            do {
                let allCategories = try JSONDecoder().decode([Category].self, from: data)
                self.categories = allCategories.filter { $0.delete_flag == "0" }
                print("Loaded \(self.categories.count) categories")
            } catch {
                print("Error parsing categories: \(error)")
            }
        }.resume()
    }
    
    private func fetchSubCategories() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/subcategory_list.php") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self, let data = data, error == nil else {
                print("Error fetching subcategories: \(error?.localizedDescription ?? "unknown")")
                return
            }
            
            do {
                let allSubcategories = try JSONDecoder().decode([SubCategory].self, from: data)
                self.subcategories = allSubcategories.filter { $0.deleteFlag == "0" }
                print("Loaded \(self.subcategories.count) subcategories")
            } catch {
                print("Error parsing subcategories: \(error)")
            }
        }.resume()
    }
    
    private func uploadProduct(vendorId: String) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/add_product.php") else {
            isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var data = Data()
        
        let formFields: [String: String] = [
            "vendor_id": vendorId,
            "product_name": productNameTextField.text ?? "",
            "description": descriptionTextView.text ?? "",
            "price": productPriceTextField.text ?? "",
            "category_id": selectedCategory?.id ?? "",
            "subcategory_id": selectedSubcategory?.id ?? "",
            "product_code": productCodeTextField.text ?? "",
            "product_variation_name": productVariationTextField.text ?? "",
            "quantity": productQuantityTextField.text ?? "",
            "stock": productStockTextField.text ?? "",
            "unit": selectedUnitType
        ]
        
        // Add form fields
        for (key, value) in formFields {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            data.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        // Add image
        if let image = selectedImage, let imageData = image.jpegData(compressionQuality: 0.8) {
            data.append("--\(boundary)\r\n".data(using: .utf8)!)
            data.append("Content-Disposition: form-data; name=\"image\"; filename=\"product.jpg\"\r\n".data(using: .utf8)!)
            data.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            data.append(imageData)
            data.append("\r\n".data(using: .utf8)!)
        }
        
        data.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = data
        
        print("Uploading product with vendor_id: \(vendorId)")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }
                
                if let data = data {
                    let responseString = String(data: data, encoding: .utf8) ?? ""
                    print("Response: \(responseString)")
                    
                    if let httpResponse = response as? HTTPURLResponse {
                        print("Status code: \(httpResponse.statusCode)")
                        
                        if httpResponse.statusCode == 200 {
                            self?.showAlert(message: "Product added successfully") {
                                self?.navigationController?.popViewController(animated: true)
                            }
                        } else {
                            self?.showAlert(message: "Failed to add product. Status: \(httpResponse.statusCode)")
                        }
                    }
                }
            }
        }.resume()
    }
    
    // MARK: - Helper Methods
    private func showAlert(message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension VendorAddProductsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.originalImage] as? UIImage {
            selectedImage = image
            productImageView.image = image
            defaultCameraIcon.isHidden = true
        }
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

// MARK: - UITextViewDelegate
extension VendorAddProductsViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        descriptionPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        descriptionPlaceholderLabel.isHidden = true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        descriptionPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}
