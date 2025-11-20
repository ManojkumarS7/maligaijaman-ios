

import UIKit

//// MARK: - Models

struct AdminProductSubCategory: Codable {
    let id: String
    let categoryId: String
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case categoryId = "category_id"
        case name
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? ""
        categoryId = try container.decodeIfPresent(String.self, forKey: .categoryId) ?? ""
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
    }
}

// MARK: - Add Product View Controller
class AddProductViewController: UIViewController {
    
    // MARK: - Properties
    private var categories: [Category] = []
    private var subcategories: [AdminProductSubCategory] = []
    private var filteredSubcategories: [AdminProductSubCategory] = []
    
    private var selectedCategory: Category?
    private var selectedSubcategory: AdminProductSubCategory?
    private var selectedUnitType = "kg"
    private var productImage: UIImage?
    
    private let imagePicker = UIImagePickerController()
    private var isLoading = false
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let imageContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor.lightGray.withAlphaComponent(0.3)
        iv.layer.cornerRadius = 50
        iv.image = UIImage(systemName: "camera.fill")
        iv.tintColor = .gray
        return iv
    }()
    
    private let cameraButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.backgroundColor = .systemBlue
        btn.setImage(UIImage(systemName: "camera.fill"), for: .normal)
        btn.tintColor = .white
        btn.layer.cornerRadius = 20
        return btn
    }()
    
    private let categoryTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Select Category *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let subcategoryTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Select SubCategory *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let productNameTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Product Name *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let productVariationTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Product Variation *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let priceTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Price *"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .decimalPad
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let quantityTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Quantity *"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .numberPad
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let stockTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Stock *"
        tf.borderStyle = .roundedRect
        tf.keyboardType = .numberPad
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let unitTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Unit *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let productCodeTextField: UITextField = {
        let tf = UITextField()
        tf.translatesAutoresizingMaskIntoConstraints = false
        tf.placeholder = "Product Code *"
        tf.borderStyle = .roundedRect
        tf.layer.borderWidth = 1
        tf.layer.borderColor = UIColor.lightGray.cgColor
        tf.layer.cornerRadius = 5
        return tf
    }()
    
    private let descriptionTextView: UITextView = {
        let tv = UITextView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.font = UIFont.systemFont(ofSize: 16)
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.lightGray.cgColor
        tv.layer.cornerRadius = 5
        tv.textContainerInset = UIEdgeInsets(top: 8, left: 4, bottom: 8, right: 4)
        return tv
    }()
    
    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle("Save Product", for: .normal)
        btn.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        btn.layer.cornerRadius = 8
        return btn
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .large)
        ai.translatesAutoresizingMaskIntoConstraints = false
        ai.hidesWhenStopped = true
        return ai
    }()
    
    private var categoryPickerView = UIPickerView()
    private var subcategoryPickerView = UIPickerView()
    private var unitPickerView = UIPickerView()
    
    private let units = ["mg", "g", "kg", "ml", "L", "pc", "pk", "btl", "can", "bx", "ctn", "cs"]
    private let unitNames = ["Milligram (mg)", "Gram (g)", "Kilogram (kg)", "Milliliter (ml)",
                             "Liter (L)", "Piece (pc)", "Pack (pk)", "Bottle (btl)",
                             "Can (can)", "Box (bx)", "Carton (ctn)", "Case (cs)"]
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPickers()
        fetchCategories()
        fetchSubCategories()
    }
    
    // MARK: - Setup UI
    private func setupUI() {
        title = "Add Product"
        view.backgroundColor = .white
        navigationController?.navigationBar.barTintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController?.navigationBar.tintColor = .white
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        imagePicker.delegate = self
        imagePicker.allowsEditing = false
        
        cameraButton.addTarget(self, action: #selector(cameraButtonTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveProductTapped), for: .touchUpInside)
        
        // Add subviews
        contentView.addSubview(imageContainerView)
        imageContainerView.addSubview(productImageView)
        imageContainerView.addSubview(cameraButton)
        contentView.addSubview(categoryTextField)
        contentView.addSubview(subcategoryTextField)
        contentView.addSubview(productNameTextField)
        contentView.addSubview(productVariationTextField)
        contentView.addSubview(priceTextField)
        contentView.addSubview(quantityTextField)
        contentView.addSubview(stockTextField)
        contentView.addSubview(unitTextField)
        contentView.addSubview(productCodeTextField)
        contentView.addSubview(descriptionTextView)
        contentView.addSubview(saveButton)
        contentView.addSubview(activityIndicator)
        
        setupConstraints()
        
        // Tap gesture to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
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
            
            imageContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            imageContainerView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            imageContainerView.widthAnchor.constraint(equalToConstant: 100),
            imageContainerView.heightAnchor.constraint(equalToConstant: 100),
            
            productImageView.centerXAnchor.constraint(equalTo: imageContainerView.centerXAnchor),
            productImageView.centerYAnchor.constraint(equalTo: imageContainerView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 100),
            productImageView.heightAnchor.constraint(equalToConstant: 100),
            
            cameraButton.bottomAnchor.constraint(equalTo: productImageView.bottomAnchor),
            cameraButton.trailingAnchor.constraint(equalTo: productImageView.trailingAnchor),
            cameraButton.widthAnchor.constraint(equalToConstant: 40),
            cameraButton.heightAnchor.constraint(equalToConstant: 40),
            
            categoryTextField.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: 24),
            categoryTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            categoryTextField.heightAnchor.constraint(equalToConstant: 50),
            
            subcategoryTextField.topAnchor.constraint(equalTo: categoryTextField.bottomAnchor, constant: 16),
            subcategoryTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            subcategoryTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            subcategoryTextField.heightAnchor.constraint(equalToConstant: 50),
            
            productNameTextField.topAnchor.constraint(equalTo: subcategoryTextField.bottomAnchor, constant: 16),
            productNameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productNameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            productNameTextField.heightAnchor.constraint(equalToConstant: 50),
            
            productVariationTextField.topAnchor.constraint(equalTo: productNameTextField.bottomAnchor, constant: 16),
            productVariationTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productVariationTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            productVariationTextField.heightAnchor.constraint(equalToConstant: 50),
            
            priceTextField.topAnchor.constraint(equalTo: productVariationTextField.bottomAnchor, constant: 16),
            priceTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            priceTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            priceTextField.heightAnchor.constraint(equalToConstant: 50),
            
            quantityTextField.topAnchor.constraint(equalTo: priceTextField.bottomAnchor, constant: 16),
            quantityTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            quantityTextField.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.5, constant: -24),
            quantityTextField.heightAnchor.constraint(equalToConstant: 50),
            
            stockTextField.topAnchor.constraint(equalTo: priceTextField.bottomAnchor, constant: 16),
            stockTextField.leadingAnchor.constraint(equalTo: quantityTextField.trailingAnchor, constant: 16),
            stockTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stockTextField.heightAnchor.constraint(equalToConstant: 50),
            
            unitTextField.topAnchor.constraint(equalTo: quantityTextField.bottomAnchor, constant: 16),
            unitTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            unitTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            unitTextField.heightAnchor.constraint(equalToConstant: 50),
            
            productCodeTextField.topAnchor.constraint(equalTo: unitTextField.bottomAnchor, constant: 16),
            productCodeTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productCodeTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            productCodeTextField.heightAnchor.constraint(equalToConstant: 50),
            
            descriptionTextView.topAnchor.constraint(equalTo: productCodeTextField.bottomAnchor, constant: 16),
            descriptionTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 100),
            
            saveButton.topAnchor.constraint(equalTo: descriptionTextView.bottomAnchor, constant: 24),
            saveButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            saveButton.widthAnchor.constraint(equalToConstant: 200),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            
            activityIndicator.centerXAnchor.constraint(equalTo: saveButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: saveButton.centerYAnchor)
        ])
    }
    
    private func setupPickers() {
        categoryPickerView.delegate = self
        categoryPickerView.dataSource = self
        categoryTextField.inputView = categoryPickerView
        
        subcategoryPickerView.delegate = self
        subcategoryPickerView.dataSource = self
        subcategoryTextField.inputView = subcategoryPickerView
        
        unitPickerView.delegate = self
        unitPickerView.dataSource = self
        unitTextField.inputView = unitPickerView
        unitTextField.text = "Kilogram (kg)"
        
        // Add toolbar to pickers
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboard))
        toolbar.setItems([UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil), doneButton], animated: true)
        
        categoryTextField.inputAccessoryView = toolbar
        subcategoryTextField.inputAccessoryView = toolbar
        unitTextField.inputAccessoryView = toolbar
    }
    
    // MARK: - Actions
    @objc private func cameraButtonTapped() {
        let alert = UIAlertController(title: "Select Image", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Camera", style: .default) { [weak self] _ in
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                self?.imagePicker.sourceType = .camera
                self?.present(self!.imagePicker, animated: true)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Photo Library", style: .default) { [weak self] _ in
            self?.imagePicker.sourceType = .photoLibrary
            self?.present(self!.imagePicker, animated: true)
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func saveProductTapped() {
        guard validateForm() else { return }
        addProduct()
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        guard selectedCategory != nil else {
            showAlert(message: "Please select a category")
            return false
        }
        
        guard selectedSubcategory != nil else {
            showAlert(message: "Please select a subcategory")
            return false
        }
        
        guard productImage != nil else {
            showAlert(message: "Please select a product image")
            return false
        }
        
        guard let productName = productNameTextField.text, !productName.isEmpty else {
            showAlert(message: "Please enter product name")
            return false
        }
        
        guard let variation = productVariationTextField.text, !variation.isEmpty else {
            showAlert(message: "Please enter product variation")
            return false
        }
        
        guard let price = priceTextField.text, !price.isEmpty else {
            showAlert(message: "Please enter price")
            return false
        }
        
        guard let quantity = quantityTextField.text, !quantity.isEmpty else {
            showAlert(message: "Please enter quantity")
            return false
        }
        
        guard let stock = stockTextField.text, !stock.isEmpty else {
            showAlert(message: "Please enter stock")
            return false
        }
        
        guard let code = productCodeTextField.text, !code.isEmpty else {
            showAlert(message: "Please enter product code")
            return false
        }
        
        guard !descriptionTextView.text.isEmpty else {
            showAlert(message: "Please enter description")
            return false
        }
        
        return true
    }
    
    // MARK: - API Calls
    private func fetchCategories() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching categories: \(error?.localizedDescription ?? "Unknown")")
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                    let filtered = json.filter { ($0["delete_flag"] as? String) == "0" }
                    let jsonData = try JSONSerialization.data(withJSONObject: filtered)
                    let categories = try JSONDecoder().decode([Category].self, from: jsonData)
                    
                    DispatchQueue.main.async {
                        self?.categories = categories
                        self?.categoryPickerView.reloadAllComponents()
                    }
                }
            } catch {
                print("Error decoding categories: \(error)")
            }
        }.resume()
    }
    
    private func fetchSubCategories() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/subcategory_list.php") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                print("Error fetching subcategories: \(error?.localizedDescription ?? "Unknown")")
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                    let filtered = json.filter { ($0["delete_flag"] as? String) == "0" }
                    let jsonData = try JSONSerialization.data(withJSONObject: filtered)
                    let subcategories = try JSONDecoder().decode([AdminProductSubCategory].self, from: jsonData)
                    
                    DispatchQueue.main.async {
                        self?.subcategories = subcategories
                    }
                }
            } catch {
                print("Error decoding subcategories: \(error)")
            }
        }.resume()
    }
    
    private func addProduct() {
        guard let url = URL(string: "\(AppConfig.baseURL)api/add_product.php") else { return }

        setLoading(true)

        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        func appendField(name: String, value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        // Add form fields (match exactly with Flutter)
        appendField(name: "product_name", value: productNameTextField.text ?? "")
        appendField(name: "description", value: descriptionTextView.text ?? "")
        appendField(name: "price", value: priceTextField.text ?? "")
        appendField(name: "category_id", value: selectedCategory?.id ?? "")
        appendField(name: "subcategory_id", value: selectedSubcategory?.id ?? "")
        appendField(name: "product_code", value: productCodeTextField.text ?? "")
        appendField(name: "product_variation_name", value: productVariationTextField.text ?? "")
        appendField(name: "quantity", value: quantityTextField.text ?? "")
        appendField(name: "stock", value: stockTextField.text ?? "")
        appendField(name: "unit", value: selectedUnitType)

        // Add image
        if let image = productImage, let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }

        // Important: Add CRLF *before* and *after* closing boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)

                if let error = error {
                    self?.showAlert(message: "Error: \(error.localizedDescription)")
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.showAlert(message: "Invalid response")
                    return
                }

                if let data = data, let responseString = String(data: data, encoding: .utf8) {
                    print("✅ Raw response: \(responseString)")
                }

                if httpResponse.statusCode == 200 {
                    self?.showAlert(message: "Product added successfully", isSuccess: true)
                } else {
                    self?.showAlert(message: "Failed to add product (\(httpResponse.statusCode))")
                }
            }
        }.resume()
    }

    // MARK: - Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        saveButton.isEnabled = !loading
        
        if loading {
            activityIndicator.startAnimating()
            saveButton.setTitle("", for: .normal)
        } else {
            activityIndicator.stopAnimating()
            saveButton.setTitle("Save Product", for: .normal)
        }
    }
    
    private func showAlert(message: String, isSuccess: Bool = false) {
        let alert = UIAlertController(title: isSuccess ? "Success" : "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            if isSuccess {
                self?.navigationController?.popViewController(animated: true)
            }
        })
        present(alert, animated: true)
    }
    
    private func filterSubcategories(categoryId: String) {
        filteredSubcategories = subcategories.filter { $0.categoryId == categoryId }
        selectedSubcategory = nil
        subcategoryTextField.text = ""
        subcategoryPickerView.reloadAllComponents()
        
        if filteredSubcategories.isEmpty {
            subcategoryTextField.placeholder = "No subcategories available"
            subcategoryTextField.isEnabled = false
        } else {
            subcategoryTextField.placeholder = "Select SubCategory *"
            subcategoryTextField.isEnabled = true
        }
    }
}

// MARK: - UIPickerView Delegate & DataSource
extension AddProductViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == categoryPickerView {
            return categories.count
        } else if pickerView == subcategoryPickerView {
            return filteredSubcategories.count
        } else if pickerView == unitPickerView {
            return units.count
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == categoryPickerView {
            return categories[row].name
        } else if pickerView == subcategoryPickerView {
            return filteredSubcategories[row].name
        } else if pickerView == unitPickerView {
            return unitNames[row]
        }
        return nil
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == categoryPickerView {
            selectedCategory = categories[row]
            categoryTextField.text = categories[row].name
            filterSubcategories(categoryId: categories[row].id)
        } else if pickerView == subcategoryPickerView {
            selectedSubcategory = filteredSubcategories[row]
            subcategoryTextField.text = filteredSubcategories[row].name
        } else if pickerView == unitPickerView {
            selectedUnitType = units[row]
            unitTextField.text = unitNames[row]
        }
    }
}

// MARK: - UIImagePickerController Delegate
extension AddProductViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[.originalImage] as? UIImage {
            productImage = selectedImage
            productImageView.image = selectedImage
            productImageView.contentMode = .scaleAspectFill
        }
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
