
import UIKit
import PhotosUI

class AdminProductDetailViewController: UIViewController {
    
    // MARK: - Colors
    private let primaryColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0) // Green
    private let secondaryColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0) // Orange
    
    // MARK: - Properties
    private let productId: String
    private var isLoading = true
    private var productDetail: [String: Any] = [:]
    private var imageFile: UIImage?
    private let quantityTypes = ["kg", "g", "mg", "ml", "L", "pc", "pk", "btl", "can", "bx", "ctn", "cs"]
    
    // Form Fields
    private let nameTextField = UITextField()
    private let variationNameTextField = UITextField()
    private let productPriceTextField = UITextField()
    private let quantityTextField = UITextField()
    private let stockTextField = UITextField()
    private let barcodeTextField = UITextField()
    private let descriptionTextView = UITextView()
    
    // Dropdowns
    private var selectedSubcategoryId: String?
    private var selectedQuantityType: String?
    private var selectedCategoryId: String?
    private var categories: [AdminCategory] = []
    private var subcategories: [AdminSubCategory] = []
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let imageView = UIImageView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    // MARK: - Initialization
    init(productId: String) {
        self.productId = productId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchData()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = .white
        
        // Navigation Bar
        navigationItem.title = "Edit Product"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.barTintColor = primaryColor
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(backButtonTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "trash"), style: .plain, target: self, action: #selector(deleteButtonTapped))
        navigationItem.rightBarButtonItem?.tintColor = .white
        
        // Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Image View
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .systemGray6
        imageView.layer.borderWidth = 2
        imageView.layer.borderColor = secondaryColor.cgColor
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = true
        imageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(showImagePickerOptions)))
        contentView.addSubview(imageView)
        
        // Camera Icon Overlay
        let cameraIcon = UIImageView(image: UIImage(systemName: "camera.fill"))
        cameraIcon.translatesAutoresizingMaskIntoConstraints = false
        cameraIcon.tintColor = secondaryColor
        cameraIcon.contentMode = .scaleAspectFit
        imageView.addSubview(cameraIcon)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalToConstant: 200),
            
            cameraIcon.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -8),
            cameraIcon.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -8),
            cameraIcon.widthAnchor.constraint(equalToConstant: 30),
            cameraIcon.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        // Form Fields
        let fields = [
            (label: "Product Name", field: nameTextField),
            (label: "Product Variation Name", field: variationNameTextField),
            (label: "Product Price", field: productPriceTextField),
            (label: "Quantity", field: quantityTextField),
            (label: "Stock", field: stockTextField),
            (label: "Barcode", field: barcodeTextField)
        ]
        
        var previousView: UIView = imageView
        
        for (index, field) in fields.enumerated() {
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = field.label
            label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
            label.textColor = primaryColor
            
            field.field.translatesAutoresizingMaskIntoConstraints = false
            field.field.borderStyle = .roundedRect
            field.field.font = UIFont.systemFont(ofSize: 16)
            field.field.layer.borderWidth = 1
            field.field.layer.borderColor = secondaryColor.cgColor
            field.field.layer.cornerRadius = 8
            field.field.textColor = primaryColor
            
            if field.label == "Product Price" || field.label == "Quantity" || field.label == "Stock" {
                field.field.keyboardType = .decimalPad
            }
            
            contentView.addSubview(label)
            contentView.addSubview(field.field)
            
            NSLayoutConstraint.activate([
                label.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: index == 0 ? 16 : 8),
                label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                
                field.field.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
                field.field.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                field.field.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                field.field.heightAnchor.constraint(equalToConstant: 44)
            ])
            
            previousView = field.field
        }
        
        // Category Dropdown
        let categoryLabel = UILabel()
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.text = "Select Category"
        categoryLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        categoryLabel.textColor = primaryColor
        
        let categoryDropdown = UIButton(type: .system)
        categoryDropdown.translatesAutoresizingMaskIntoConstraints = false
        categoryDropdown.setTitle("Select Category", for: .normal)
        categoryDropdown.setTitleColor(primaryColor, for: .normal)
        categoryDropdown.contentHorizontalAlignment = .left
        categoryDropdown.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
        categoryDropdown.backgroundColor = .systemBackground
        categoryDropdown.layer.cornerRadius = 8
        categoryDropdown.layer.borderWidth = 1
        categoryDropdown.layer.borderColor = secondaryColor.cgColor
        categoryDropdown.addTarget(self, action: #selector(showCategoryPicker), for: .touchUpInside)
        
        contentView.addSubview(categoryLabel)
        contentView.addSubview(categoryDropdown)
        
        NSLayoutConstraint.activate([
            categoryLabel.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 8),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            categoryDropdown.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 4),
            categoryDropdown.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryDropdown.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryDropdown.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        previousView = categoryDropdown
        
        // Subcategory Dropdown
        let subcategoryLabel = UILabel()
        subcategoryLabel.translatesAutoresizingMaskIntoConstraints = false
        subcategoryLabel.text = "Select Subcategory"
        subcategoryLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        subcategoryLabel.textColor = primaryColor
        
        let subcategoryDropdown = UIButton(type: .system)
        subcategoryDropdown.translatesAutoresizingMaskIntoConstraints = false
        subcategoryDropdown.setTitle("Select Subcategory", for: .normal)
        subcategoryDropdown.setTitleColor(primaryColor, for: .normal)
        subcategoryDropdown.contentHorizontalAlignment = .left
        subcategoryDropdown.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
        subcategoryDropdown.backgroundColor = .systemBackground
        subcategoryDropdown.layer.cornerRadius = 8
        subcategoryDropdown.layer.borderWidth = 1
        subcategoryDropdown.layer.borderColor = secondaryColor.cgColor
        subcategoryDropdown.addTarget(self, action: #selector(showSubcategoryPicker), for: .touchUpInside)
        
        contentView.addSubview(subcategoryLabel)
        contentView.addSubview(subcategoryDropdown)
        
        NSLayoutConstraint.activate([
            subcategoryLabel.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 8),
            subcategoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subcategoryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            subcategoryDropdown.topAnchor.constraint(equalTo: subcategoryLabel.bottomAnchor, constant: 4),
            subcategoryDropdown.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subcategoryDropdown.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subcategoryDropdown.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        previousView = subcategoryDropdown
        
        // Quantity Type Dropdown
        let quantityTypeLabel = UILabel()
        quantityTypeLabel.translatesAutoresizingMaskIntoConstraints = false
        quantityTypeLabel.text = "Quantity Type"
        quantityTypeLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        quantityTypeLabel.textColor = primaryColor
        
        let quantityTypeDropdown = UIButton(type: .system)
        quantityTypeDropdown.translatesAutoresizingMaskIntoConstraints = false
        quantityTypeDropdown.setTitle("Select Quantity Type", for: .normal)
        quantityTypeDropdown.setTitleColor(primaryColor, for: .normal)
        quantityTypeDropdown.contentHorizontalAlignment = .left
        quantityTypeDropdown.titleEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 0)
        quantityTypeDropdown.backgroundColor = .systemBackground
        quantityTypeDropdown.layer.cornerRadius = 8
        quantityTypeDropdown.layer.borderWidth = 1
        quantityTypeDropdown.layer.borderColor = secondaryColor.cgColor
        quantityTypeDropdown.addTarget(self, action: #selector(showQuantityTypePicker), for: .touchUpInside)
        
        contentView.addSubview(quantityTypeLabel)
        contentView.addSubview(quantityTypeDropdown)
        
        NSLayoutConstraint.activate([
            quantityTypeLabel.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 8),
            quantityTypeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            quantityTypeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            quantityTypeDropdown.topAnchor.constraint(equalTo: quantityTypeLabel.bottomAnchor, constant: 4),
            quantityTypeDropdown.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            quantityTypeDropdown.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            quantityTypeDropdown.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        previousView = quantityTypeDropdown
        
        // Description
        let descriptionLabel = UILabel()
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = "Description"
        descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        descriptionLabel.textColor = primaryColor
        
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        descriptionTextView.font = UIFont.systemFont(ofSize: 16)
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.borderColor = secondaryColor.cgColor
        descriptionTextView.layer.cornerRadius = 8
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        descriptionTextView.textColor = primaryColor
        
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(descriptionTextView)
        
        NSLayoutConstraint.activate([
            descriptionLabel.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 8),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            descriptionTextView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 4),
            descriptionTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 120)
        ])
        
        previousView = descriptionTextView
        
        // Update Button
        let updateButton = UIButton(type: .system)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setTitle("Update Product", for: .normal)
        updateButton.setTitleColor(.white, for: .normal)
        updateButton.backgroundColor = primaryColor
        updateButton.layer.cornerRadius = 8
        updateButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        updateButton.addTarget(self, action: #selector(updateProduct), for: .touchUpInside)
        
        contentView.addSubview(updateButton)
        
        NSLayoutConstraint.activate([
            updateButton.topAnchor.constraint(equalTo: previousView.bottomAnchor, constant: 32),
            updateButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            updateButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            updateButton.heightAnchor.constraint(equalToConstant: 50),
            updateButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
        
        // Activity Indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.color = primaryColor
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Data Fetching
    private func fetchData() {
        isLoading = true
        activityIndicator.startAnimating()
        
        let group = DispatchGroup()
        
        group.enter()
        fetchProductDetail {
            group.leave()
        }
        
        group.enter()
        fetchCategories {
            group.leave()
        }
        
        group.enter()
        fetchSubCategories {
            group.leave()
        }
        
        group.notify(queue: .main) {
            self.isLoading = false
            self.activityIndicator.stopAnimating()
            self.populateFormFields()
        }
    }
    
    private func fetchProductDetail(completion: @escaping () -> Void) {
        let urlString = "\(AppConfig.baseURL)api/edit_product.php?id=\(productId)"
        guard let url = URL(string: urlString) else {
            completion()
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            defer { completion() }

            if let error = error {
                print("Error fetching product detail: \(error)")
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to load product details")
                }
                return
            }

            guard let data = data else { return }

            do {
                if let responseData = try JSONSerialization.jsonObject(with: data) as? [[String: Any]], !responseData.isEmpty {
                    self.productDetail = responseData[0]
                }
            } catch {
                print("Error decoding product detail: \(error)")
            }
        }.resume()
    }

    
    private func fetchCategories(completion: @escaping () -> Void) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else {
            completion()
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            defer { completion() }

            if let error = error {
                print("Error fetching categories: \(error)")
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to load categories")
                }
                return
            }

            guard let data = data else { return }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                    self.categories = json
                        .filter { ($0["delete_flag"] as? String) == "0" }
                        .compactMap { AdminCategory.fromJson($0) }
                }
            } catch {
                print("Error decoding categories: \(error)")
            }
        }.resume()
    }

    
    private func fetchSubCategories(completion: @escaping () -> Void) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/subcategory_list.php") else {
            completion()
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            defer { completion() }

            if let error = error {
                print("Error fetching subcategories: \(error)")
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to load subcategories")
                }
                return
            }

            guard let data = data else { return }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                    self.subcategories = json
                        .filter { ($0["delete_flag"] as? String) == "0" }
                        .compactMap { AdminSubCategory.fromJson($0) }
                }
            } catch {
                print("Error decoding subcategories: \(error)")
            }
        }.resume()
    }

    // MARK: - Form Population
    private func populateFormFields() {
        nameTextField.text = productDetail["name"] as? String
        variationNameTextField.text = productDetail["product_variation_name"] as? String
        productPriceTextField.text = productDetail["price"] as? String
        quantityTextField.text = productDetail["quantity"] as? String
        stockTextField.text = productDetail["stock"] as? String
        barcodeTextField.text = productDetail["barcode"] as? String
        
        if let description = productDetail["description"] as? String {
            descriptionTextView.text = description.replacingOccurrences(of: "&lt;p&gt;", with: "").replacingOccurrences(of: "&lt;/p&gt;", with: "")
        }
        
        selectedQuantityType = productDetail["quantity_type"] as? String ?? quantityTypes.first
        selectedCategoryId = productDetail["category_id"] as? String ?? productDetail["category_id "] as? String
        selectedSubcategoryId = productDetail["subcategory_id"] as? String
        
        // Load image if available
        if let imagePath = productDetail["image_path"] as? String, !imagePath.isEmpty {
            if let url = URL(string: imagePath) {
                imageView.load(url: url)
            }
        }
    }
    
    // MARK: - Image Picker
    @objc private func showImagePickerOptions() {
        let alert = UIAlertController(title: "Choose Image", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Choose from Gallery", style: .default, handler: { _ in
            self.pickImage(source: .photoLibrary)
        }))
        
        alert.addAction(UIAlertAction(title: "Take a Picture", style: .default, handler: { _ in
            self.pickImage(source: .camera)
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    private func pickImage(source: UIImagePickerController.SourceType) {
        var picker: UIViewController
        
        if source == .camera {
            let cameraPicker = UIImagePickerController()
            cameraPicker.sourceType = .camera
            cameraPicker.delegate = self
            picker = cameraPicker
        } else {
            if #available(iOS 14.0, *) {
                var config = PHPickerConfiguration()
                config.selectionLimit = 1
                config.filter = .images
                
                let phPicker = PHPickerViewController(configuration: config)
                phPicker.delegate = self
                picker = phPicker
            } else {
                let imagePicker = UIImagePickerController()
                imagePicker.sourceType = .photoLibrary
                imagePicker.delegate = self
                picker = imagePicker
            }
        }
        
        present(picker, animated: true, completion: nil)
    }
    
    // MARK: - Dropdown Pickers
    @objc private func showCategoryPicker() {
        let alert = UIAlertController(title: "Select Category", message: nil, preferredStyle: .actionSheet)
        
        for category in categories {
            alert.addAction(UIAlertAction(title: category.name, style: .default, handler: { _ in
                self.selectedCategoryId = category.id
                self.selectedSubcategoryId = nil // Reset subcategory when category changes
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    @objc private func showSubcategoryPicker() {
        guard let categoryId = selectedCategoryId else {
            showAlert(title: "Error", message: "Please select a category first")
            return
        }
        
        let filteredSubcategories = subcategories.filter { $0.categoryId == categoryId }
        
        let alert = UIAlertController(title: "Select Subcategory", message: nil, preferredStyle: .actionSheet)
        
        for subcategory in filteredSubcategories {
            alert.addAction(UIAlertAction(title: subcategory.name, style: .default, handler: { _ in
                self.selectedSubcategoryId = subcategory.sid
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    @objc private func showQuantityTypePicker() {
        let alert = UIAlertController(title: "Select Quantity Type", message: nil, preferredStyle: .actionSheet)
        
        for type in quantityTypes {
            alert.addAction(UIAlertAction(title: type, style: .default, handler: { _ in
                self.selectedQuantityType = type
            }))
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func deleteButtonTapped() {
        showDeleteConfirmation()
    }
    
    @objc private func updateProduct() {
        guard let categoryId = selectedCategoryId, !categoryId.isEmpty else {
            showAlert(title: "Error", message: "Please select a category")
            return
        }

        isLoading = true
        activityIndicator.startAnimating()

        let url = URL(string: "\(AppConfig.baseURL)api/update_product.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        func appendField(name: String, value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        // Fields
        appendField(name: "id", value: productId)
        appendField(name: "product_name", value: nameTextField.text ?? "")
        appendField(name: "category_id", value: categoryId)
        appendField(name: "subcategory_id", value: selectedSubcategoryId ?? "")
        appendField(name: "price", value: productPriceTextField.text ?? "")
        appendField(name: "product_variation_name", value: variationNameTextField.text ?? "")
        appendField(name: "quantity", value: quantityTextField.text ?? "")
        appendField(name: "stock", value: stockTextField.text ?? "")
        appendField(name: "unit", value: selectedQuantityType ?? "")
        appendField(name: "product_code", value: barcodeTextField.text ?? "")
        appendField(name: "description", value: descriptionTextView.text ?? "")
        appendField(name: "keep_existing_image", value: imageFile == nil ? "true" : "false")

        // Image
        if let image = imageFile, let imageData = image.jpegData(compressionQuality: 0.85) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"product.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                self.activityIndicator.stopAnimating()
            }

            if let error = error {
                print("❌ Network error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to update product (network issue)")
                }
                return
            }

            guard let data = data else {
                print("❌ No data in response")
                return
            }

            if let raw = String(data: data, encoding: .utf8) {
                print("🧾 Raw response: \(raw)")
            }

//            do {
//                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//                   let success = json["success"] as? Bool, success {
//                    DispatchQueue.main.async {
//                        self.showAlert(title: "Success", message: "Product updated successfully") {
//                            self.navigationController?.popViewController(animated: true)
//                        }
//                    }
//                } else {
//                    DispatchQueue.main.async {
//                        self.showAlert(title: "Error", message: "Failed to update product")
//                    }
//                }
//            } catch {
//                print("❌ JSON decode error: \(error)")
//            }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    let message = json["message"] as? String ?? "Unknown response"

                    DispatchQueue.main.async {
                        if message.lowercased().contains("success") {
                            self.showAlert(title: "Success", message: message) {
                                self.navigationController?.popViewController(animated: true)
                            }
                        } else {
                            self.showAlert(title: "Message", message: message)
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.showAlert(title: "Error", message: "Invalid response format")
                    }
                }
            } catch {
                print("❌ JSON decoding error: \(error)")
            }

            
        }.resume()
    }

    
    private func showDeleteConfirmation() {
        let alert = UIAlertController(title: "Delete Product", message: "Are you sure you want to delete this product?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: { _ in
            self.deleteProduct()
        }))
        
        present(alert, animated: true, completion: nil)
    }
    
    private func deleteProduct() {
        isLoading = true
        activityIndicator.startAnimating()

        let url = URL(string: "\(AppConfig.baseURL)api/delete_product.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let bodyString = "id=\(productId)"
        request.httpBody = bodyString.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                self.activityIndicator.stopAnimating()
            }

            if let error = error {
                print("❌ Error deleting product: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to delete product (network issue)")
                }
                return
            }

            guard let data = data else {
                print("❌ No data returned")
                return
            }

            if let raw = String(data: data, encoding: .utf8) {
                print("🧾 Raw response: \(raw)")
            }


            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    let message = json["message"] as? String ?? "Unknown response"

                    DispatchQueue.main.async {
                        if message.lowercased().contains("success") {
                            self.showAlert(title: "Success", message: message) {
                                self.navigationController?.popViewController(animated: true)
                            }
                        } else {
                            self.showAlert(title: "Message", message: message)
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.showAlert(title: "Error", message: "Invalid response format")
                    }
                }
            } catch {
                print("❌ JSON decoding error: \(error)")
            }

        }.resume()
    }

    
    // MARK: - Helper Methods
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
            completion?()
        }))
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - ImagePicker Delegate
extension AdminProductDetailViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)
        
        if let image = info[.originalImage] as? UIImage {
            imageFile = image
            imageView.image = image
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

@available(iOS 14.0, *)
extension AdminProductDetailViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true, completion: nil)
        
        guard let result = results.first else { return }
        
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] (object, error) in
            if let image = object as? UIImage {
                DispatchQueue.main.async {
                    self?.imageFile = image
                    self?.imageView.image = image
                }
            }
        }
    }
}

// MARK: - Data Models
struct AdminCategory {
    let id: String
    let name: String
    
    static func fromJson(_ json: [String: Any]) -> AdminCategory? {
        guard let id = json["id"] as? String,
              let name = json["name"] as? String else {
            return nil
        }
        return AdminCategory(id: id, name: name)
    }
}

struct AdminSubCategory {
    let sid: String
    let name: String
    let categoryId: String
    
    static func fromJson(_ json: [String: Any]) -> AdminSubCategory? {
        guard let id = json["id"] as? String,
              let name = json["name"] as? String,
              let categoryId = json["category_id"] as? String else {
            return nil
        }
        return AdminSubCategory(sid: id, name: name, categoryId: categoryId)
    }
}

// MARK: - UIImageView Extension for Loading Images
extension UIImageView {
    func load(url: URL) {
        DispatchQueue.global().async { [weak self] in
            if let data = try? Data(contentsOf: url) {
                if let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.image = image
                    }
                }
            }
        }
    }
}
