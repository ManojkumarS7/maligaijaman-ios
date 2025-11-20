//
//  VendorStoreInfoPageViewController.swift
//  Maligaijamaan
//
//  Created by mano on 29/06/25.
//

import UIKit
import YPImagePicker

class VendorStoreInfoViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Your Store Profile"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        return label
    }()
    
    private let nameTextField = FormTextField(placeholder: "Owner Name", icon: UIImage(systemName: "person"))
    private let phoneTextField = FormTextField(placeholder: "Phone Number", icon: UIImage(systemName: "phone"), keyboardType: .phonePad)
    private let emailTextField = FormTextField(placeholder: "Email Address", icon: UIImage(systemName: "mail"), keyboardType: .emailAddress)
    private let storeNameTextField = FormTextField(placeholder: "Store Name", icon: UIImage(systemName: "store"))
    private let storeAddressTextField = FormTextField(placeholder: "Store Address", icon: UIImage(systemName: "location"))
    private let cityTextField = FormTextField(placeholder: "City")
    private let stateTextField = FormTextField(placeholder: "State")
    private let pincodeTextField = FormTextField(placeholder: "Pincode", icon: UIImage(systemName: "pin"), keyboardType: .numberPad)
    private let descriptionTextView: UITextView = {
        let tv = UITextView()
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.lightGray.cgColor
        tv.layer.cornerRadius = 12
        tv.font = UIFont.systemFont(ofSize: 16)
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        return tv
    }()
    
    private let openingTimeButton = TimeSelectionButton(title: "Opening Time")
    private let closingTimeButton = TimeSelectionButton(title: "Closing Time")
    
    private let categoriesLabel: UILabel = {
        let label = UILabel()
        label.text = "Product Categories"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        return label
    }()
    
    private let categoriesButton: UIButton = {
        let button = UIButton()
        button.setTitle("Select Categories", for: .normal)
        button.setTitleColor(.systemBlue, for: .normal)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.lightGray.cgColor
        button.layer.cornerRadius = 12
        return button
    }()
    
    private let selectedCategoriesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        return cv
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 50
        iv.clipsToBounds = true
        iv.backgroundColor = .lightGray
        iv.isUserInteractionEnabled = true
        return iv
    }()
    
    private let submitButton: UIButton = {
        let button = UIButton()
        button.setTitle("Submit", for: .normal)
        button.backgroundColor = .systemYellow
        button.setTitleColor(.black, for: .normal)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        return button
    }()
    
    // MARK: - Properties
    private var openingTime = Date().addingTimeInterval(9 * 3600) // Default 9 AM
    private var closingTime = Date().addingTimeInterval(21 * 3600) // Default 9 PM
    private var availableCategories: [StoreCategory] = []
    private var selectedCategories: [StoreCategory] = []
    private var logoImage: UIImage?
    private var existingLogoUrl: String?
    private var isLoading = false
    private var isLoadingCategories = true
    private var isLoadingStoreData = true
    private var hasExistingStore = false
    private var isStoreApproved = false
    private var approvalStatus = ""
    private var submissionDate = ""
    
    // MARK: - View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        fetchStoreData()
        fetchCategories()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // Navigation
        navigationItem.title = "Store Information"
        navigationController?.navigationBar.barTintColor = .systemYellow
        
        // Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Logo Image
        logoImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectLogo)))
        
        // Time Buttons
        openingTimeButton.addTarget(self, action: #selector(selectOpeningTime), for: .touchUpInside)
        closingTimeButton.addTarget(self, action: #selector(selectClosingTime), for: .touchUpInside)
        
        // Categories Button
        categoriesButton.addTarget(self, action: #selector(selectCategories), for: .touchUpInside)
        
        // Submit Button
        submitButton.addTarget(self, action: #selector(submitStoreInfo), for: .touchUpInside)
        
        // Stack View
        let stackView = UIStackView(arrangedSubviews: [
            titleLabel,
            logoImageView,
            nameTextField,
            phoneTextField,
            emailTextField,
            storeNameTextField,
            storeAddressTextField,
            createCityStateRow(),
            pincodeTextField,
            createTimingRow(),
            categoriesLabel,
            categoriesButton,
            selectedCategoriesCollectionView,
            createDescriptionSection(),
            submitButton
        ])
        
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.setCustomSpacing(24, after: titleLabel)
        stackView.setCustomSpacing(24, after: emailTextField)
        stackView.setCustomSpacing(24, after: pincodeTextField)
        stackView.setCustomSpacing(24, after: selectedCategoriesCollectionView)
        
        contentView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Constraints
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            logoImageView.heightAnchor.constraint(equalToConstant: 100),
            logoImageView.widthAnchor.constraint(equalToConstant: 100),
            
            nameTextField.heightAnchor.constraint(equalToConstant: 50),
            phoneTextField.heightAnchor.constraint(equalToConstant: 50),
            emailTextField.heightAnchor.constraint(equalToConstant: 50),
            storeNameTextField.heightAnchor.constraint(equalToConstant: 50),
            storeAddressTextField.heightAnchor.constraint(equalToConstant: 80),
            cityTextField.heightAnchor.constraint(equalToConstant: 50),
            stateTextField.heightAnchor.constraint(equalToConstant: 50),
            pincodeTextField.heightAnchor.constraint(equalToConstant: 50),
            openingTimeButton.heightAnchor.constraint(equalToConstant: 50),
            closingTimeButton.heightAnchor.constraint(equalToConstant: 50),
            categoriesButton.heightAnchor.constraint(equalToConstant: 50),
            selectedCategoriesCollectionView.heightAnchor.constraint(equalToConstant: 50),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 120),
            submitButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupCollectionView() {
        selectedCategoriesCollectionView.delegate = self
        selectedCategoriesCollectionView.dataSource = self
        selectedCategoriesCollectionView.register(CategoryChipCell.self, forCellWithReuseIdentifier: "CategoryChipCell")
    }
    
    private func createCityStateRow() -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [cityTextField, stateTextField])
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fillEqually
        return stackView
    }
    
    private func createTimingRow() -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: [openingTimeButton, closingTimeButton])
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fillEqually
        return stackView
    }
    
    private func createDescriptionSection() -> UIStackView {
        let label = UILabel()
        label.text = "Store Description"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        
        let stackView = UIStackView(arrangedSubviews: [label, descriptionTextView])
        stackView.axis = .vertical
        stackView.spacing = 8
        return stackView
    }
    
    // MARK: - Actions
    @objc private func selectLogo() {
        var config = YPImagePickerConfiguration()
        config.library.maxNumberOfItems = 1
        config.screens = [.library, .photo]
        config.showsCrop = .rectangle(ratio: 1)
        config.startOnScreen = .library
        
        let picker = YPImagePicker(configuration: config)
        picker.didFinishPicking { [unowned picker] items, _ in
            if let photo = items.singlePhoto {
                self.logoImage = photo.image
                self.logoImageView.image = photo.image
            }
            picker.dismiss(animated: true, completion: nil)
        }
        present(picker, animated: true, completion: nil)
    }
    
    @objc private func selectOpeningTime() {
        showTimePicker { [weak self] date in
            self?.openingTime = date
            self?.openingTimeButton.setTitle(self?.formatTime(date: date), for: .normal)
        }
    }
    
    @objc private func selectClosingTime() {
        showTimePicker { [weak self] date in
            self?.closingTime = date
            self?.closingTimeButton.setTitle(self?.formatTime(date: date), for: .normal)
        }
    }
    
    @objc private func selectCategories() {
        let vc = CategoriesSelectionViewController()
        vc.availableCategories = availableCategories
        vc.selectedCategories = selectedCategories
        vc.delegate = self
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc private func submitStoreInfo() {
        guard validateForm() else { return }
        
        isLoading = true
        submitButton.isEnabled = false
        submitButton.alpha = 0.7
        
        let parameters: [String: Any] = [
            "vendor_id": UserDefaults.standard.string(forKey: "vendor_id") ?? "",
            "store_name": storeNameTextField.text ?? "",
            "store_address": storeAddressTextField.text ?? "",
            "city": cityTextField.text ?? "",
            "state": stateTextField.text ?? "",
            "pincode": pincodeTextField.text ?? "",
            "description": descriptionTextView.text ?? "",
            "opening_time": formatTime(date: openingTime),
            "closing_time": formatTime(date: closingTime),
            "categories": selectedCategories.map { $0.id }.joined(separator: ","),
            "name1": nameTextField.text ?? "",
            "email1": emailTextField.text ?? "",
            "phone1": phoneTextField.text ?? ""
        ]
        
        uploadStoreInfo(parameters: parameters, image: logoImage)
    }
    
    // MARK: - Helper Methods
    private func validateForm() -> Bool {
        // Implement validation logic
        return true
    }
    
    private func showTimePicker(completion: @escaping (Date) -> Void) {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .time
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        }
        
        let alert = UIAlertController(title: "Select Time", message: nil, preferredStyle: .actionSheet)
        alert.view.addSubview(datePicker)
        
        let doneAction = UIAlertAction(title: "Done", style: .default) { _ in
            completion(datePicker.date)
        }
        
        alert.addAction(doneAction)
        
        let height: NSLayoutConstraint = NSLayoutConstraint(item: alert.view!, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: 350)
        alert.view.addConstraint(height)
        
        present(alert, animated: true, completion: nil)
    }
    
    private func formatTime(date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private func showAlert(title: String, message: String, isSuccess: Bool) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - API Calls
    private func fetchStoreData() {
        isLoadingStoreData = true
        
        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
              let secretKey = UserDefaults.standard.string(forKey: "key") else {
            showAlert(title: "Error", message: "Authentication error. Please login again", isSuccess: false)
            return
        }
        
        let urlString = "\(AppConfig.baseURL)api/store_list.php?jwt=\(jwt)&secretkey=\(secretKey)"
        
        guard let url = URL(string: urlString) else {
            showAlert(title: "Error", message: "Invalid URL", isSuccess: false)
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            self.isLoadingStoreData = false
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: error.localizedDescription, isSuccess: false)
                    self.hasExistingStore = false
                    self.isStoreApproved = false
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "No data received", isSuccess: false)
                    self.hasExistingStore = false
                    self.isStoreApproved = false
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]], !json.isEmpty {
                    let storeData = json[0]
                    DispatchQueue.main.async {
                        self.processStoreData(storeData)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.hasExistingStore = false
                        self.isStoreApproved = false
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse response", isSuccess: false)
                    self.hasExistingStore = false
                    self.isStoreApproved = false
                }
            }
        }
        
        task.resume()
    }
    
    private func processStoreData(_ storeData: [String: Any]) {
        approvalStatus = storeData["status"] as? String ?? "0"
        isStoreApproved = approvalStatus == "1"
        hasExistingStore = true
        submissionDate = storeData["created_at"] as? String ?? "Recently"
        
        nameTextField.text = storeData["name"] as? String
        phoneTextField.text = storeData["phone"] as? String
        emailTextField.text = storeData["email"] as? String
        storeNameTextField.text = storeData["store_name"] as? String
        storeAddressTextField.text = storeData["store_address"] as? String
        cityTextField.text = storeData["city"] as? String
        stateTextField.text = storeData["state"] as? String
        pincodeTextField.text = storeData["pincode"] as? String
        descriptionTextView.text = storeData["description"] as? String
        
        // Process times
        if let openingTimeStr = storeData["opening_time"] as? String {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            if let date = formatter.date(from: openingTimeStr) {
                openingTime = date
                openingTimeButton.setTitle(formatTime(date: date), for: .normal)
            }
        }
        
        if let closingTimeStr = storeData["closing_time"] as? String {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            if let date = formatter.date(from: closingTimeStr) {
                closingTime = date
                closingTimeButton.setTitle(formatTime(date: date), for: .normal)
            }
        }
        
        // Process logo
        if let logo = storeData["logo"] as? String, !logo.isEmpty {
            existingLogoUrl = "\(AppConfig.baseURL)uploads/store_logos/\(logo)"
            if let url = URL(string: existingLogoUrl!) {
                loadLogoImage(from: url)
            }
        }
        
        // Process categories
        if let categoryString = storeData["categories"] as? String, !categoryString.isEmpty {
            let categoryIds = categoryString.components(separatedBy: ",")
            selectedCategories = availableCategories.filter { categoryIds.contains($0.id) }
            selectedCategoriesCollectionView.reloadData()
        }
        
        if approvalStatus == "0" {
            showPendingApprovalUI()
        }
    }
    
    private func loadLogoImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error loading logo: \(error.localizedDescription)")
                return
            }
            
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.logoImageView.image = image
                }
            }
        }.resume()
    }
    
    private func fetchCategories() {
        isLoadingCategories = true
        
        let urlString = "\(AppConfig.baseURL)api/categorylist.php"
        
        guard let url = URL(string: urlString) else {
            showAlert(title: "Error", message: "Invalid URL", isSuccess: false)
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            self.isLoadingCategories = false
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: error.localizedDescription, isSuccess: false)
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "No data received", isSuccess: false)
                }
                return
            }
            
            do {
                let categories = try JSONDecoder().decode([StoreCategory].self, from: data)
                DispatchQueue.main.async {
                    self.availableCategories = categories
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse categories", isSuccess: false)
                }
            }
        }
        
        task.resume()
    }
    
    private func uploadStoreInfo(parameters: [String: Any], image: UIImage?) {
        let boundary = "Boundary-\(UUID().uuidString)"
        var body = Data()
        
        // Add parameters to the body
        for (key, value) in parameters {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        // Add image data if available
        if let image = image, let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"logo\"; filename=\"store_logo.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        let url = URL(string: "https://maligaijaman.rdegi.com/api/add_vendor.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.submitButton.isEnabled = true
                self.submitButton.alpha = 1.0
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: error.localizedDescription, isSuccess: false)
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "No data received", isSuccess: false)
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let message = json["message"] as? String,
                   message == "Store Added successfully" || message == "Store Updated successfully" {
                    
                    DispatchQueue.main.async {
                        self.showAlert(title: "Success", message: message, isSuccess: true)
                        self.fetchStoreData()
                    }
                } else {
                    DispatchQueue.main.async {
                        self.showAlert(title: "Error", message: "Failed to save store information", isSuccess: false)
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse response", isSuccess: false)
                }
            }
        }
        
        task.resume()
    }
    
    // MARK: - Pending Approval UI
    private func showPendingApprovalUI() {
        let pendingVC = PendingApprovalViewController()
        pendingVC.storeName = storeNameTextField.text
        pendingVC.storeAddress = storeAddressTextField.text
        pendingVC.city = cityTextField.text
        pendingVC.state = stateTextField.text
        pendingVC.pincode = pincodeTextField.text
        pendingVC.openingTime = formatTime(date: openingTime)
        pendingVC.closingTime = formatTime(date: closingTime)
        pendingVC.selectedCategories = selectedCategories
        pendingVC.logoUrl = existingLogoUrl
        pendingVC.submissionDate = submissionDate
        pendingVC.delegate = self
        
        DispatchQueue.main.async {
            self.navigationController?.pushViewController(pendingVC, animated: true)
        }
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension VendorStoreInfoViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return selectedCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryChipCell", for: indexPath) as! CategoryChipCell
        cell.configure(with: selectedCategories[indexPath.item].name)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let label = UILabel()
        label.text = selectedCategories[indexPath.item].name
        label.sizeToFit()
        return CGSize(width: label.frame.width + 32, height: 36)
    }
}

// MARK: - CategoriesSelectionDelegate
extension VendorStoreInfoViewController: CategoriesSelectionDelegate {
    func didSelectCategories(_ categories: [StoreCategory]) {
        selectedCategories = categories
        selectedCategoriesCollectionView.reloadData()
    }
}

// MARK: - PendingApprovalDelegate
extension VendorStoreInfoViewController: PendingApprovalDelegate {
    func didTapRefresh() {
        fetchStoreData()
    }
}

// MARK: - Custom UI Components
class FormTextField: UITextField {
    init(placeholder: String, icon: UIImage? = nil, keyboardType: UIKeyboardType = .default) {
        super.init(frame: .zero)
        
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.borderStyle = .roundedRect
        self.layer.cornerRadius = 12
        self.layer.borderWidth = 1
        self.layer.borderColor = UIColor.lightGray.cgColor
        
        if let icon = icon {
            let imageView = UIImageView(image: icon)
            imageView.tintColor = .gray
            leftView = imageView
            leftViewMode = .always
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        var rect = super.leftViewRect(forBounds: bounds)
        rect.origin.x += 12
        return rect
    }
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: 16, dy: 0)
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: 16, dy: 0)
    }
}

class TimeSelectionButton: UIButton {
    init(title: String) {
        super.init(frame: .zero)
        
        setTitle(title, for: .normal)
        setTitleColor(.black, for: .normal)
        contentHorizontalAlignment = .left
        titleEdgeInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
        layer.borderWidth = 1
        layer.borderColor = UIColor.lightGray.cgColor
        layer.cornerRadius = 12
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class CategoryChipCell: UICollectionViewCell {
    private let label = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(label)
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: contentView.topAnchor),
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        contentView.backgroundColor = UIColor(red: 0.88, green: 0.95, blue: 0.95, alpha: 1.0)
        contentView.layer.cornerRadius = 18
    }
    
    func configure(with text: String) {
        label.text = text
    }
}

// MARK: - Categories Selection View Controller
protocol CategoriesSelectionDelegate: AnyObject {
    func didSelectCategories(_ categories: [StoreCategory])
}

class CategoriesSelectionViewController: UIViewController {
    var availableCategories: [StoreCategory] = []
    var selectedCategories: [StoreCategory] = []
    weak var delegate: CategoriesSelectionDelegate?
    
    private let tableView = UITableView()
    private let doneButton = UIButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "Select Categories"
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.allowsMultipleSelection = true
        
        doneButton.setTitle("Done", for: .normal)
        doneButton.backgroundColor = .systemYellow
        doneButton.setTitleColor(.black, for: .normal)
        doneButton.layer.cornerRadius = 8
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        
        view.addSubview(tableView)
        view.addSubview(doneButton)
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: doneButton.topAnchor, constant: -16),
            
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            doneButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        // Preselect already selected categories
        for (index, category) in availableCategories.enumerated() {
            if selectedCategories.contains(where: { $0.id == category.id }) {
                tableView.selectRow(at: IndexPath(row: index, section: 0), animated: false, scrollPosition: .none)
            }
        }
    }
    
    @objc private func doneTapped() {
        delegate?.didSelectCategories(selectedCategories)
        navigationController?.popViewController(animated: true)
    }
}

extension CategoriesSelectionViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return availableCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = availableCategories[indexPath.row].name
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedCategories.append(availableCategories[indexPath.row])
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        selectedCategories.removeAll { $0.id == availableCategories[indexPath.row].id }
    }
}

// MARK: - Pending Approval View Controller
protocol PendingApprovalDelegate: AnyObject {
    func didTapRefresh()
}

class PendingApprovalViewController: UIViewController {
    var storeName: String?
    var storeAddress: String?
    var city: String?
    var state: String?
    var pincode: String?
    var openingTime: String?
    var closingTime: String?
    var selectedCategories: [StoreCategory] = []
    var logoUrl: String?
    var submissionDate: String?
    weak var delegate: PendingApprovalDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "Store Approval Pending"
        
        let scrollView = UIScrollView()
        let contentView = UIView()
        
        let waitingIcon = UIImageView(image: UIImage(systemName: "hourglass"))
        waitingIcon.tintColor = .systemYellow
        waitingIcon.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.text = "Store Approval Pending"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = UIColor(red: 0, green: 0.4, blue: 0.49, alpha: 1.0)
        
        let infoView = createInfoView()
        
        let refreshButton = UIButton()
        refreshButton.setTitle("Refresh Status", for: .normal)
        refreshButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        refreshButton.tintColor = .white
        refreshButton.backgroundColor = UIColor(red: 0, green: 0.4, blue: 0.49, alpha: 1.0)
        refreshButton.layer.cornerRadius = 12
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(waitingIcon)
        contentView.addSubview(titleLabel)
        contentView.addSubview(infoView)
        contentView.addSubview(refreshButton)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        waitingIcon.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        infoView.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            waitingIcon.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            waitingIcon.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            waitingIcon.widthAnchor.constraint(equalToConstant: 80),
            waitingIcon.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: waitingIcon.bottomAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            infoView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            infoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            infoView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            refreshButton.topAnchor.constraint(equalTo: infoView.bottomAnchor, constant: 32),
            refreshButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            refreshButton.widthAnchor.constraint(equalToConstant: 200),
            refreshButton.heightAnchor.constraint(equalToConstant: 50),
            refreshButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }
    
    private func createInfoView() -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(red: 1.0, green: 0.97, blue: 0.88, alpha: 1.0)
        container.layer.cornerRadius = 16
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor(red: 1.0, green: 0.88, blue: 0.51, alpha: 1.0).cgColor
        
        let infoIcon = UIImageView(image: UIImage(systemName: "info.circle"))
        infoIcon.tintColor = UIColor(red: 1.0, green: 0.63, blue: 0.0, alpha: 1.0)
        
        let messageLabel = UILabel()
        messageLabel.text = "Your store information has been submitted and is waiting for administrator approval. You will be notified once approved."
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        
        let dateLabel = UILabel()
        dateLabel.text = "Submitted on: \(submissionDate ?? "Recently")"
        dateLabel.font = UIFont.italicSystemFont(ofSize: 14)
        dateLabel.textAlignment = .center
        
        container.addSubview(infoIcon)
        container.addSubview(messageLabel)
        container.addSubview(dateLabel)
        
        infoIcon.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            infoIcon.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            infoIcon.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            infoIcon.widthAnchor.constraint(equalToConstant: 32),
            infoIcon.heightAnchor.constraint(equalToConstant: 32),
            
            messageLabel.topAnchor.constraint(equalTo: infoIcon.bottomAnchor, constant: 12),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            
            dateLabel.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 12),
            dateLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            dateLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            dateLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
        
        return container
    }
    
    @objc private func refreshTapped() {
        delegate?.didTapRefresh()
        navigationController?.popViewController(animated: true)
    }
}

