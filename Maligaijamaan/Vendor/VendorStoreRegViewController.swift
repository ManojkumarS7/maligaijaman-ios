//
//  VendorStoreRegViewController.swift
//  Maligaijamaan
//
//  Created by mano on 30/06/25.
//

import UIKit
import Foundation

// MARK: - Models
//struct StoreCategory {
//    let id: String
//    let name: String
//    
//    init(from json: [String: Any]) {
//        self.id = json["id"] as? String ?? ""
//        self.name = json["name"] as? String ?? ""
//    }
//}

// MARK: - Multi-Select View Controller
class MultiSelectViewController: UIViewController {
    private let tableView = UITableView()
    private var categories: [StoreCategory] = []
    private var selectedCategories: Set<String> = []
    var onSelectionComplete: (([StoreCategory]) -> Void)?
    
    init(categories: [StoreCategory], selectedCategories: [StoreCategory]) {
        self.categories = categories
        self.selectedCategories = Set(selectedCategories.map { $0.id })
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        title = "Select Categories"
        view.backgroundColor = .systemBackground
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .done,
            target: self,
            action: #selector(doneTapped)
        )
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.allowsMultipleSelection = true
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")
        
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc private func doneTapped() {
        let selected = categories.filter { selectedCategories.contains($0.id) }
        onSelectionComplete?(selected)
        dismiss(animated: true)
    }
}

extension MultiSelectViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        let category = categories[indexPath.row]
        cell.textLabel?.text = category.name
        cell.accessoryType = selectedCategories.contains(category.id) ? .checkmark : .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let category = categories[indexPath.row]
        if selectedCategories.contains(category.id) {
            selectedCategories.remove(category.id)
        } else {
            selectedCategories.insert(category.id)
        }
        tableView.reloadRows(at: [indexPath], with: .none)
    }
}

// MARK: - Main View Controller
class VendorStoreRegViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    
    // Header
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    // Logo
    private let logoContainer = UIView()
    private let logoImageView = UIImageView()
    private let logoButton = UIButton(type: .system)
    
    // Form fields
    private let storeNameField = UITextField()
    private let storeAddressTextView = UITextView()
    private let cityField = UITextField()
    private let stateField = UITextField()
    private let pincodeField = UITextField()
    private let descriptionTextView = UITextView()
    
    // Time selectors
    private let openingTimeButton = UIButton(type: .system)
    private let closingTimeButton = UIButton(type: .system)
    
    // Categories
    private let categoriesButton = UIButton(type: .system)
    private let selectedCategoriesLabel = UILabel()
    private let categoriesStackView = UIStackView()
    
    // Submit button
    private let submitButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    
    // MARK: - Data
    private var openingTime = DateComponents(hour: 9, minute: 0)
    private var closingTime = DateComponents(hour: 21, minute: 0)
    private var availableCategories: [StoreCategory] = []
    private var selectedCategories: [StoreCategory] = []
    private var logoImage: UIImage?
    private var isLoading = false {
        didSet {
            updateLoadingState()
        }
    }
    private var isLoadingCategories = true {
        didSet {
            updateCategoriesLoadingState()
        }
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchCategories()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Store Information"
        
        // Configure navigation bar
        navigationController?.navigationBar.backgroundColor = UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .black
        
        setupScrollView()
        setupHeader()
        setupLogo()
        setupFormFields()
        setupTimeSelectors()
        setupCategories()
        setupSubmitButton()
        setupConstraints()
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .fill
    }
    
    private func setupHeader() {
        titleLabel.text = "Complete Your Store Profile"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textAlignment = .left
        
        subtitleLabel.text = "Fill in the details below to set up your store"
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)
        subtitleLabel.textColor = .systemGray
        subtitleLabel.textAlignment = .left
        
        let headerStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        headerStack.axis = .vertical
        headerStack.spacing = 8
        stackView.addArrangedSubview(headerStack)
    }
    
    private func setupLogo() {
        logoContainer.backgroundColor = UIColor.systemGray6
        logoContainer.layer.cornerRadius = 60
        logoContainer.layer.shadowColor = UIColor.black.cgColor
        logoContainer.layer.shadowOffset = CGSize(width: 0, height: 2)
        logoContainer.layer.shadowOpacity = 0.2
        logoContainer.layer.shadowRadius = 5
        
        logoImageView.contentMode = .scaleAspectFill
        logoImageView.clipsToBounds = true
        logoImageView.layer.cornerRadius = 60
        logoImageView.image = UIImage(systemName: "camera.fill")
        logoImageView.tintColor = UIColor(red: 0, green: 0.404, blue: 0.494, alpha: 1.0)
        
        logoButton.setTitle("Select Store Logo", for: .normal)
        logoButton.setImage(UIImage(systemName: "photo.camera"), for: .normal)
        logoButton.addTarget(self, action: #selector(selectLogo), for: .touchUpInside)
        
        logoContainer.addSubview(logoImageView)
        
        let logoStack = UIStackView(arrangedSubviews: [logoContainer, logoButton])
        logoStack.axis = .vertical
        logoStack.spacing = 8
        logoStack.alignment = .center
        
        stackView.addArrangedSubview(logoStack)
        
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            logoContainer.widthAnchor.constraint(equalToConstant: 120),
            logoContainer.heightAnchor.constraint(equalToConstant: 120),
            logoImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: logoContainer.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 40),
            logoImageView.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupFormFields() {
        // Store name
        let storeNameContainer = createTextFieldContainer(
            textField: storeNameField,
            placeholder: "Store Name",
            icon: "storefront"
        )
        stackView.addArrangedSubview(storeNameContainer)
        
        // Store address (using text view for multiline)
        let addressContainer = createTextViewContainer(
            textView: storeAddressTextView,
            placeholder: "Store Address",
            icon: "location"
        )
        stackView.addArrangedSubview(addressContainer)
        
        // City and State row
        let cityStateStack = UIStackView()
        cityStateStack.axis = .horizontal
        cityStateStack.spacing = 16
        cityStateStack.distribution = .fillEqually
        
        let cityContainer = createTextFieldContainer(
            textField: cityField,
            placeholder: "City",
            icon: nil
        )
        let stateContainer = createTextFieldContainer(
            textField: stateField,
            placeholder: "State",
            icon: nil
        )
        
        cityStateStack.addArrangedSubview(cityContainer)
        cityStateStack.addArrangedSubview(stateContainer)
        stackView.addArrangedSubview(cityStateStack)
        
        // Pincode
        let pincodeContainer = createTextFieldContainer(
            textField: pincodeField,
            placeholder: "Pincode",
            icon: "pin"
        )
        pincodeField.keyboardType = .numberPad
        stackView.addArrangedSubview(pincodeContainer)
        
        // Description
        let descriptionContainer = createTextViewContainer(
            textView: descriptionTextView,
            placeholder: "Store Description\nTell customers about your store...",
            icon: nil
        )
        stackView.addArrangedSubview(descriptionContainer)
    }
    
    private func setupTimeSelectors() {
        let timingLabel = UILabel()
        timingLabel.text = "Store Timings"
        timingLabel.font = UIFont.boldSystemFont(ofSize: 16)
        stackView.addArrangedSubview(timingLabel)
        
        let timeStack = UIStackView()
        timeStack.axis = .horizontal
        timeStack.spacing = 16
        timeStack.distribution = .fillEqually
        
        let openingContainer = createButtonContainer(
            button: openingTimeButton,
            title: "Opening Time",
            icon: "clock"
        )
        openingTimeButton.setTitle(formatTime(openingTime), for: .normal)
        openingTimeButton.addTarget(self, action: #selector(selectOpeningTime), for: .touchUpInside)
        
        let closingContainer = createButtonContainer(
            button: closingTimeButton,
            title: "Closing Time",
            icon: "clock"
        )
        closingTimeButton.setTitle(formatTime(closingTime), for: .normal)
        closingTimeButton.addTarget(self, action: #selector(selectClosingTime), for: .touchUpInside)
        
        timeStack.addArrangedSubview(openingContainer)
        timeStack.addArrangedSubview(closingContainer)
        stackView.addArrangedSubview(timeStack)
    }
    
    private func setupCategories() {
        let categoriesLabel = UILabel()
        categoriesLabel.text = "Product Categories"
        categoriesLabel.font = UIFont.boldSystemFont(ofSize: 16)
        stackView.addArrangedSubview(categoriesLabel)
        
        let categoriesContainer = createButtonContainer(
            button: categoriesButton,
            title: "Select Categories",
            icon: nil
        )
        categoriesButton.setTitle("Select Categories", for: .normal)
        categoriesButton.addTarget(self, action: #selector(selectCategories), for: .touchUpInside)
        
        categoriesStackView.axis = .vertical
        categoriesStackView.spacing = 8
        
        let mainCategoriesStack = UIStackView(arrangedSubviews: [categoriesContainer, categoriesStackView])
        mainCategoriesStack.axis = .vertical
        mainCategoriesStack.spacing = 8
        
        stackView.addArrangedSubview(mainCategoriesStack)
    }
    
    private func setupSubmitButton() {
        submitButton.setTitle("Continue to Bank Information", for: .normal)
        submitButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.layer.cornerRadius = 12
        submitButton.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        submitButton.addTarget(self, action: #selector(submitStoreInformation), for: .touchUpInside)
        
        loadingIndicator.color = .white
        loadingIndicator.hidesWhenStopped = true
        
        submitButton.addSubview(loadingIndicator)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: submitButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: submitButton.centerYAnchor)
        ])
        
        stackView.addArrangedSubview(submitButton)
        
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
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
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }
    
    // MARK: - Helper Methods
    private func createTextFieldContainer(textField: UITextField, placeholder: String, icon: String?) -> UIView {
        let container = UIView()
        container.layer.borderColor = UIColor.systemGray4.cgColor
        container.layer.borderWidth = 1
        container.layer.cornerRadius = 12
        container.backgroundColor = .systemBackground
        
        textField.placeholder = placeholder
        textField.borderStyle = .none
        textField.font = UIFont.systemFont(ofSize: 16)
        
        container.addSubview(textField)
        textField.translatesAutoresizingMaskIntoConstraints = false
        
        if let iconName = icon {
            let iconView = UIImageView(image: UIImage(systemName: iconName))
            iconView.tintColor = .systemGray
            iconView.contentMode = .scaleAspectFit
            
            container.addSubview(iconView)
            iconView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
                iconView.centerYAnchor.constraint(equalTo: container.centerYAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 20),
                iconView.heightAnchor.constraint(equalToConstant: 20),
                
                textField.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
                textField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
                textField.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
                textField.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
            ])
        } else {
            NSLayoutConstraint.activate([
                textField.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
                textField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
                textField.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
                textField.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
            ])
        }
        
        return container
    }
    
    private func createTextViewContainer(textView: UITextView, placeholder: String, icon: String?) -> UIView {
        let container = UIView()
        container.layer.borderColor = UIColor.systemGray4.cgColor
        container.layer.borderWidth = 1
        container.layer.cornerRadius = 12
        container.backgroundColor = .systemBackground
        
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.backgroundColor = .clear
        textView.text = placeholder
        textView.textColor = .placeholderText
        textView.delegate = self
        
        container.addSubview(textView)
        textView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            textView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            textView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
            textView.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            textView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
            textView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80)
        ])
        
        return container
    }
    
    private func createButtonContainer(button: UIButton, title: String, icon: String?) -> UIView {
        let container = UIView()
        container.layer.borderColor = UIColor.systemGray4.cgColor
        container.layer.borderWidth = 1
        container.layer.cornerRadius = 12
        container.backgroundColor = .systemBackground
        
        let label = UILabel()
        label.text = title
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray
        
        button.contentHorizontalAlignment = .left
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.setTitleColor(.label, for: .normal)
        
        let stack = UIStackView(arrangedSubviews: [label, button])
        stack.axis = .vertical
        stack.spacing = 4
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8)
        ])
        
        return container
    }
    
    private func formatTime(_ components: DateComponents) -> String {
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        return String(format: "%02d:%02d", hour, minute)
    }
    
    private func updateLoadingState() {
        if isLoading {
            loadingIndicator.startAnimating()
            submitButton.setTitle("", for: .normal)
            submitButton.isEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            submitButton.setTitle("Continue to Bank Information", for: .normal)
            submitButton.isEnabled = true
        }
    }
    
    private func updateCategoriesLoadingState() {
        if isLoadingCategories {
            categoriesButton.setTitle("Loading categories...", for: .normal)
            categoriesButton.isEnabled = false
        } else {
            categoriesButton.setTitle("Select Categories", for: .normal)
            categoriesButton.isEnabled = true
        }
    }
    
    private func updateSelectedCategoriesDisplay() {
        // Clear existing chips
        categoriesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        if selectedCategories.isEmpty {
            return
        }
        
        let chipContainer = UIView()
        let flowLayout = UICollectionViewFlowLayout()
        flowLayout.scrollDirection = .vertical
        flowLayout.minimumInteritemSpacing = 8
        flowLayout.minimumLineSpacing = 8
        flowLayout.estimatedItemSize = UICollectionViewFlowLayout.automaticSize
        
        // Create chips for selected categories
        let chipsStack = UIStackView()
        chipsStack.axis = .horizontal
        chipsStack.spacing = 8
        chipsStack.distribution = .fillProportionally
        
        for category in selectedCategories.prefix(3) { // Show max 3 chips
            let chip = createCategoryChip(category: category)
            chipsStack.addArrangedSubview(chip)
        }
        
        if selectedCategories.count > 3 {
            let moreLabel = UILabel()
            moreLabel.text = "+\(selectedCategories.count - 3) more"
            moreLabel.font = UIFont.systemFont(ofSize: 12)
            moreLabel.textColor = .systemGray
            chipsStack.addArrangedSubview(moreLabel)
        }
        
        categoriesStackView.addArrangedSubview(chipsStack)
    }
    
    private func createCategoryChip(category: StoreCategory) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(red: 0, green: 0.404, blue: 0.494, alpha: 0.1)
        container.layer.cornerRadius = 12
        
        let label = UILabel()
        label.text = category.name
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(red: 0, green: 0.404, blue: 0.494, alpha: 1.0)
        
        let removeButton = UIButton(type: .system)
        removeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        removeButton.tintColor = .systemGray
        removeButton.addTarget(self, action: #selector(removeCategoryChip(_:)), for: .touchUpInside)
        removeButton.tag = selectedCategories.firstIndex(where: { $0.id == category.id }) ?? 0
        
        let stack = UIStackView(arrangedSubviews: [label, removeButton])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -4),
            removeButton.widthAnchor.constraint(equalToConstant: 16),
            removeButton.heightAnchor.constraint(equalToConstant: 16)
        ])
        
        return container
    }
    
    // MARK: - Actions
    @objc private func selectLogo() {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self
        imagePickerController.sourceType = .photoLibrary
        imagePickerController.allowsEditing = true
        present(imagePickerController, animated: true)
    }
    
    @objc private func selectOpeningTime() {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .time
        datePicker.preferredDatePickerStyle = .wheels
        
        let calendar = Calendar.current
        let date = calendar.date(from: openingTime) ?? Date()
        datePicker.date = date
        
        let alert = UIAlertController(title: "Select Opening Time", message: "\n\n\n\n\n\n", preferredStyle: .alert)
        alert.setValue(datePicker, forKey: "contentViewController")
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Select", style: .default) { _ in
            let components = Calendar.current.dateComponents([.hour, .minute], from: datePicker.date)
            self.openingTime = components
            self.openingTimeButton.setTitle(self.formatTime(components), for: .normal)
        })
        
        present(alert, animated: true)
    }
    
    @objc private func selectClosingTime() {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .time
        datePicker.preferredDatePickerStyle = .wheels
        
        let calendar = Calendar.current
        let date = calendar.date(from: closingTime) ?? Date()
        datePicker.date = date
        
        let alert = UIAlertController(title: "Select Closing Time", message: "\n\n\n\n\n\n", preferredStyle: .alert)
        alert.setValue(datePicker, forKey: "contentViewController")
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Select", style: .default) { _ in
            let components = Calendar.current.dateComponents([.hour, .minute], from: datePicker.date)
            self.closingTime = components
            self.closingTimeButton.setTitle(self.formatTime(components), for: .normal)
        })
        
        present(alert, animated: true)
    }
    
    @objc private func selectCategories() {
        let multiSelectVC = MultiSelectViewController(
            categories: availableCategories,
            selectedCategories: selectedCategories
        )
        
        multiSelectVC.onSelectionComplete = { [weak self] selected in
            self?.selectedCategories = selected
            self?.updateSelectedCategoriesDisplay()
        }
        
        let navController = UINavigationController(rootViewController: multiSelectVC)
        present(navController, animated: true)
    }
    
    @objc private func removeCategoryChip(_ sender: UIButton) {
        if sender.tag < selectedCategories.count {
            selectedCategories.remove(at: sender.tag)
            updateSelectedCategoriesDisplay()
        }
    }
    
    @objc private func submitStoreInformation() {
        guard validateForm() else { return }
        
        isLoading = true
        
        // Store data in UserDefaults (equivalent to FlutterSecureStorage)
        let userDefaults = UserDefaults.standard
        userDefaults.set(storeNameField.text, forKey: "store_name")
        userDefaults.set(getTextViewText(storeAddressTextView), forKey: "store_address")
        userDefaults.set(cityField.text, forKey: "city")
        userDefaults.set(stateField.text, forKey: "state")
        userDefaults.set(pincodeField.text, forKey: "pincode")
        userDefaults.set(getTextViewText(descriptionTextView), forKey: "description")
        userDefaults.set(formatTime(openingTime), forKey: "opening_time")
        userDefaults.set(formatTime(closingTime), forKey: "closing_time")
        userDefaults.set(selectedCategories.map { $0.id }.joined(separator: ","), forKey: "categories")
        
        // Save logo image if available
        if let logoImage = logoImage,
           let imageData = logoImage.jpegData(compressionQuality: 0.8) {
            userDefaults.set(imageData, forKey: "store_logo")
        }
        
        print("Stored shop info successfully")
        
        // Simulate API call delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLoading = false
            
            // Navigate to Bank Information Page
            let bankInfoVC = BankInformationViewController()
            self.navigationController?.pushViewController(bankInfoVC, animated: true)
        }
    }
    
    // MARK: - Validation
    private func validateForm() -> Bool {
        var isValid = true
        var errorMessage = ""
        
        if storeNameField.text?.isEmpty ?? true {
            errorMessage = "Please enter your store name"
            isValid = false
        } else if getTextViewText(storeAddressTextView).isEmpty {
            errorMessage = "Please enter your store address"
            isValid = false
        } else if cityField.text?.isEmpty ?? true {
            errorMessage = "Please enter city"
            isValid = false
        } else if stateField.text?.isEmpty ?? true {
            errorMessage = "Please enter state"
            isValid = false
        } else if pincodeField.text?.isEmpty ?? true {
            errorMessage = "Please enter pincode"
            isValid = false
        }
        
        if !isValid {
            let alert = UIAlertController(title: "Validation Error", message: errorMessage, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
        
        return isValid
    }
    
    private func getTextViewText(_ textView: UITextView) -> String {
        if textView.textColor == .placeholderText {
            return ""
        }
        return textView.text ?? ""
    }
    
    // MARK: - API Methods
    private func fetchCategories() {
        isLoadingCategories = true
        
        guard let url = URL(string: "https://maligaijaman.rdegi.com/api/categorylist.php") else {
            print("Invalid URL")
            isLoadingCategories = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if let error = error {
                    print("Error: \(error)")
                    self.showError("Failed to load categories: \(error.localizedDescription)")
                    self.isLoadingCategories = false
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    self.showError("Failed to load categories with status code: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
                    self.isLoadingCategories = false
                    return
                }
                
                guard let data = data else {
                    self.showError("No data received")
                    self.isLoadingCategories = false
                    return
                }
                
                do {
                    // Decode entire array
                    let allCategories = try JSONDecoder().decode([StoreCategory].self, from: data)
                    
                    // Filter out deleted ones
                    self.availableCategories = allCategories.filter { $0.deleteFlag == "0" }
                    
                    self.isLoadingCategories = false
                } catch {
                    print("JSON Error: \(error)")
                    self.showError("Failed to parse categories data")
                    self.isLoadingCategories = false
                }
            }
        }.resume()
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate
extension VendorStoreRegViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let editedImage = info[.editedImage] as? UIImage {
            logoImage = editedImage
            logoImageView.image = editedImage
            logoImageView.contentMode = .scaleAspectFill
        } else if let originalImage = info[.originalImage] as? UIImage {
            logoImage = originalImage
            logoImageView.image = originalImage
            logoImageView.contentMode = .scaleAspectFill
        }
        
        picker.dismiss(animated: true)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}


extension VendorStoreRegViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .placeholderText {
            textView.text = ""
            textView.textColor = .label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            if textView == storeAddressTextView {
                textView.text = "Store Address"
            } else if textView == descriptionTextView {
                textView.text = "Store Description\nTell customers about your store..."
            }
            textView.textColor = .placeholderText
        }
    }
}

