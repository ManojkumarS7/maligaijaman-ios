//
//  AdminVendorViewController.swift
//  Maligaijamaan
//
//  Created by mano on 17/06/25.
//

import UIKit

// MARK: - Data Models
struct StoreCategory: Codable {
    let id: String
    let name: String
    let deleteFlag: String
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case deleteFlag = "delete_flag"
    }
}

struct Vendor: Codable {
    let id: String
    let storeName: String
    let description: String
    let address: String
    let city: String
    let state: String
    let pincode: String
    let openingTime: String
    let closingTime: String
    let categoryIds: String
    var status: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case storeName = "store_name"
        case description
        case address = "store_address"
        case city, state, pincode
        case openingTime = "opening_time"
        case closingTime = "closing_time"
        case categoryIds = "categories"
        case status
    }
    
    func copyWith(newStatus: String) -> Vendor {
        return Vendor(
            id: id,
            storeName: storeName,
            description: description,
            address: address,
            city: city,
            state: state,
            pincode: pincode,
            openingTime: openingTime,
            closingTime: closingTime,
            categoryIds: categoryIds,
            status: newStatus
        )
    }
}

// MARK: - View Controller
class VendorApprovalViewController: UIViewController {
    
    // MARK: - Properties
    private var vendors: [Vendor] = []
    private var availableCategories: [StoreCategory] = []
    private var categoriesMap: [String: String] = [:]
    private var filteredVendors: [Vendor] = []
    private var filterStatus: String = "all"
    private var searchQuery: String = ""
    
    private let refreshControl = UIRefreshControl()
    private var isLoading = false
    
    // MARK: - UI Components
    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "Search vendors..."
        return controller
    }()
    
    private lazy var segmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["All", "Pending", "Approved", "Disapproved"])
        control.selectedSegmentIndex = 0
        control.addTarget(self, action: #selector(segmentChanged(_:)), for: .valueChanged)
        return control
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.register(VendorTableViewCell.self, forCellReuseIdentifier: VendorTableViewCell.identifier)
        table.delegate = self
        table.dataSource = self
        table.refreshControl = refreshControl
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 100
        table.tableFooterView = UIView()
        return table
    }()
    
    private lazy var emptyStateView: EmptyStateView = {
        let view = EmptyStateView()
        view.isHidden = true
        return view
    }()
    
    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupRefreshControl()
        fetchData()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Vendor Approval System"
        view.backgroundColor = .systemBackground
        
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshData)
        )

        // Add subviews separately
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        view.addSubview(emptyStateView)
        view.addSubview(loadingIndicator)

    }
    
    private func setupConstraints() {
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
    }
    
    // MARK: - Data Fetching
    private func fetchData() {
        isLoading = true
        loadingIndicator.startAnimating()
        
        fetchCategories { [weak self] success in
            guard let self = self else { return }
            
            if success {
                self.fetchVendors { success in
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.loadingIndicator.stopAnimating()
                        self.refreshControl.endRefreshing()
                        
                        if success {
                            self.updateFilteredVendors()
                            self.updateUI()
                        } else {
                            self.showError(message: "Failed to load vendors")
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.loadingIndicator.stopAnimating()
                    self.refreshControl.endRefreshing()
                    self.showError(message: "Failed to load categories")
                }
            }
        }
    }
    
    private func fetchCategories(completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else {
            completion(false)
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error fetching categories: \(error)")
                completion(false)
                return
            }
            
            guard let data = data else {
                completion(false)
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode([StoreCategory].self, from: data)
                self.availableCategories = decodedData.filter { $0.deleteFlag == "0" }
                
                // Create map for category lookup
                self.categoriesMap = [:]
                for category in self.availableCategories {
                    self.categoriesMap[category.id] = category.name
                }
                
                completion(true)
            } catch {
                print("Error decoding categories: \(error)")
                completion(false)
            }
        }.resume()
    }
    
    private func fetchVendors(completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/store_list_admin.php") else {
            completion(false)
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error fetching vendors: \(error)")
                completion(false)
                return
            }
            
            guard let data = data else {
                completion(false)
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode([Vendor].self, from: data)
                self.vendors = decodedData
                completion(true)
            } catch {
                print("Error decoding vendors: \(error)")
                completion(false)
            }
        }.resume()
    }
    
    // MARK: - Data Processing
    private func getCategoryNameById(_ categoryId: String) -> String {
        if categoryId.isEmpty { return "No category" }
        
        if categoryId.contains(",") {
            let ids = categoryId.components(separatedBy: ",")
            let names = ids.map { categoriesMap[$0.trimmingCharacters(in: .whitespaces)] ?? "Unknown" }
            return names.joined(separator: ", ")
        }
        
        return categoriesMap[categoryId] ?? "Unknown category"
    }
    
    private func getStatusText(_ status: String) -> String {
        switch status {
        case "0": return "Pending"
        case "1": return "Approved"
        case "2": return "Disapproved"
        default: return "Unknown"
        }
    }
    
    private func getStatusColor(_ status: String) -> UIColor {
        switch status {
        case "0": return .systemOrange
        case "1": return .systemGreen
        case "2": return .systemRed
        default: return .systemGray
        }
    }
    
    private func formatTime(_ time: String) -> String {
        if time.isEmpty { return "Not specified" }
        
        let timeComponents = time.components(separatedBy: ".")[0]
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        
        if let date = formatter.date(from: timeComponents) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        
        return timeComponents
    }
    
    private func updateFilteredVendors() {
        filteredVendors = vendors.filter { vendor in
            // Filter by status
            if filterStatus != "all" && vendor.status != filterStatus {
                return false
            }
            
            // Filter by search query
            if !searchQuery.isEmpty {
                let query = searchQuery.lowercased()
                return vendor.storeName.lowercased().contains(query) ||
                    vendor.description.lowercased().contains(query) ||
                    vendor.address.lowercased().contains(query) ||
                    vendor.city.lowercased().contains(query) ||
                    vendor.state.lowercased().contains(query) ||
                    getCategoryNameById(vendor.categoryIds).lowercased().contains(query)
            }
            
            return true
        }
    }
    
    // MARK: - UI Updates
    private func updateUI() {
        updateEmptyState()
        tableView.reloadData()
    }
    
    private func updateEmptyState() {
        if filteredVendors.isEmpty {
            emptyStateView.isHidden = false
            
            if !searchQuery.isEmpty {
                emptyStateView.configure(
                    icon: UIImage(systemName: "magnifyingglass"),
                    title: "No Results",
                    message: "No vendors found matching \"\(searchQuery)\""
                )
            } else if filterStatus == "all" {
                emptyStateView.configure(
                    icon: UIImage(systemName: "storefront"),
                    title: "No Vendors",
                    message: "There are no vendors to display"
                )
            } else {
                emptyStateView.configure(
                    icon: UIImage(systemName: "storefront"),
                    title: "No Vendors",
                    message: "No \(getStatusText(filterStatus).lowercased()) vendors found"
                )
            }
        } else {
            emptyStateView.isHidden = true
        }
    }
    
    // MARK: - Actions
    @objc private func refreshData() {
        fetchData()
    }
    
    @objc private func segmentChanged(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0: filterStatus = "all"
        case 1: filterStatus = "0"
        case 2: filterStatus = "1"
        case 3: filterStatus = "2"
        default: filterStatus = "all"
        }
        
        updateFilteredVendors()
        updateUI()
    }
    
    private func confirmStatusChange(for vendor: Vendor, newStatus: String) {
        let statusText = newStatus == "1" ? "approve" : "disapprove"
        let statusTextPast = newStatus == "1" ? "approved" : "disapproved"
        
        let alert = UIAlertController(
            title: "Confirm \(statusText.capitalized)",
            message: "Are you sure you want to \(statusText) \"\(vendor.storeName)\"?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(
            title: statusText.capitalized,
            style: newStatus == "1" ? .default : .destructive,
            handler: { [weak self] _ in
                self?.updateVendorStatus(vendor: vendor, newStatus: newStatus)
            }
        ))
        
        present(alert, animated: true)
    }
    
    private func updateVendorStatus(vendor: Vendor, newStatus: String) {
        guard let url = URL(string: "\(AppConfig.baseURL)api/shop_approve.php") else {
            showError(message: "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "vendor_id=\(vendor.id)&status=\(newStatus)"
        request.httpBody = body.data(using: .utf8)
        
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.startAnimating()
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: activityIndicator)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.navigationItem.rightBarButtonItem = UIBarButtonItem(
                    barButtonSystemItem: .refresh,
                    target: self,
                    action: #selector(self?.refreshData)
                )
                
                if let error = error {
                    self?.showError(message: "Failed to update status: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self?.showError(message: "No data received")
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let status = json["status"] as? String, status == "success" {
                        // Update local state
                        if let index = self?.vendors.firstIndex(where: { $0.id == vendor.id }) {
                            self?.vendors[index] = vendor.copyWith(newStatus: newStatus)
                            self?.updateFilteredVendors()
                            self?.updateUI()
                        }
                        
                        self?.showSuccess(message: "Vendor updated successfully")
                    } else {
                        self?.showError(message: "Failed to update status")
                    }
                } catch {
                    self?.showError(message: "Error parsing response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    // MARK: - Helpers
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccess(message: String) {
        let alert = UIAlertController(title: "Success", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - TableView DataSource & Delegate
extension VendorApprovalViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredVendors.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: VendorTableViewCell.identifier,
            for: indexPath
        ) as? VendorTableViewCell else {
            return UITableViewCell()
        }
        
        let vendor = filteredVendors[indexPath.row]
        cell.configure(with: vendor, categoryName: getCategoryNameById(vendor.categoryIds))
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let vendor = filteredVendors[indexPath.row]
        let detailVC = VendorDetailViewController(
            vendor: vendor,
            categoryName: getCategoryNameById(vendor.categoryIds),
            statusText: getStatusText(vendor.status),
            statusColor: getStatusColor(vendor.status),
            formattedOpeningTime: formatTime(vendor.openingTime),
            formattedClosingTime: formatTime(vendor.closingTime)
        )
        
        detailVC.onStatusChange = { [weak self] newStatus in
            self?.confirmStatusChange(for: vendor, newStatus: newStatus)
        }
        
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Search Results Updating
extension VendorApprovalViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        searchQuery = searchController.searchBar.text ?? ""
        updateFilteredVendors()
        updateUI()
    }
}

// MARK: - Custom Views
class VendorTableViewCell: UITableViewCell {
    static let identifier = "VendorTableViewCell"
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()
    
    private let statusIndicator: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.numberOfLines = 1
        return label
    }()
    
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .white
        return label
    }()
    
    private let idLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        selectionStyle = .none
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(statusIndicator)
        containerView.addSubview(nameLabel)
        containerView.addSubview(categoryLabel)
        containerView.addSubview(statusLabel)
        containerView.addSubview(idLabel)
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        statusIndicator.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        idLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            statusIndicator.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            statusIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            statusIndicator.widthAnchor.constraint(equalToConstant: 24),
            statusIndicator.heightAnchor.constraint(equalToConstant: 24),
            
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: statusIndicator.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            categoryLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            categoryLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            categoryLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            
            statusLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            statusLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
            
            idLabel.centerYAnchor.constraint(equalTo: statusLabel.centerYAnchor),
            idLabel.leadingAnchor.constraint(equalTo: statusLabel.trailingAnchor, constant: 8),
            idLabel.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -12)
        ])
    }
    
    func configure(with vendor: Vendor, categoryName: String) {
        nameLabel.text = vendor.storeName
        categoryLabel.text = categoryName
        statusLabel.text = vendor.status == "0" ? "Pending" : (vendor.status == "1" ? "Approved" : "Disapproved")
        idLabel.text = "ID: \(vendor.id)"
        
        let statusColor: UIColor
        switch vendor.status {
        case "0": statusColor = .systemOrange
        case "1": statusColor = .systemGreen
        case "2": statusColor = .systemRed
        default: statusColor = .systemGray
        }
        
        statusIndicator.backgroundColor = statusColor
    }
}

class EmptyStateView: UIView {
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .systemGray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .headline)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.textColor = .tertiaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(iconImageView)
        addSubview(titleLabel)
        addSubview(messageLabel)
        
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 64),
            iconImageView.heightAnchor.constraint(equalToConstant: 64),
            iconImageView.bottomAnchor.constraint(equalTo: titleLabel.topAnchor, constant: -16),
            
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
    
    func configure(icon: UIImage?, title: String, message: String) {
        iconImageView.image = icon
        titleLabel.text = title
        messageLabel.text = message
    }
}

class VendorDetailViewController: UIViewController {
    private let vendor: Vendor
    private let categoryName: String
    private let statusText: String
    private let statusColor: UIColor
    private let formattedOpeningTime: String
    private let formattedClosingTime: String
    
    var onStatusChange: ((String) -> Void)?
    
    init(vendor: Vendor, categoryName: String, statusText: String, statusColor: UIColor, formattedOpeningTime: String, formattedClosingTime: String) {
        self.vendor = vendor
        self.categoryName = categoryName
        self.statusText = statusText
        self.statusColor = statusColor
        self.formattedOpeningTime = formattedOpeningTime
        self.formattedClosingTime = formattedClosingTime
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }
    
    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Header View
        let headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        
        let statusIndicator = UIView()
        statusIndicator.backgroundColor = statusColor
        statusIndicator.layer.cornerRadius = 20
        statusIndicator.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(statusIndicator)
        
        let initialLabel = UILabel()
        initialLabel.text = vendor.storeName.prefix(1).uppercased()
        initialLabel.textColor = .white
        initialLabel.font = .boldSystemFont(ofSize: 20)
        initialLabel.textAlignment = .center
        initialLabel.translatesAutoresizingMaskIntoConstraints = false
        statusIndicator.addSubview(initialLabel)
        
        let nameLabel = UILabel()
        nameLabel.text = vendor.storeName
        nameLabel.font = .boldSystemFont(ofSize: 22)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(nameLabel)
        
        let categoryLabel = UILabel()
        categoryLabel.text = categoryName
        categoryLabel.font = .italicSystemFont(ofSize: 16)
        categoryLabel.textColor = .secondaryLabel
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(categoryLabel)
        
        let statusLabel = UILabel()
        statusLabel.text = statusText
        statusLabel.font = .systemFont(ofSize: 14)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.backgroundColor = statusColor
        statusLabel.layer.cornerRadius = 10
        statusLabel.layer.masksToBounds = true
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(statusLabel)
        
        let idLabel = UILabel()
        idLabel.text = "ID: \(vendor.id)"
        idLabel.font = .systemFont(ofSize: 14)
        idLabel.textColor = .secondaryLabel
        idLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(idLabel)
        
        // Info Rows
        func createInfoRow(label: String, value: String) -> UIView {
            let row = UIView()
            
            let labelLabel = UILabel()
            labelLabel.text = "\(label):"
            labelLabel.font = .systemFont(ofSize: 16, weight: .semibold)
            labelLabel.textColor = .secondaryLabel
            labelLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
            labelLabel.translatesAutoresizingMaskIntoConstraints = false
            
            let valueLabel = UILabel()
            valueLabel.text = value.isEmpty ? "Not specified" : value
            valueLabel.font = .systemFont(ofSize: 16)
            valueLabel.numberOfLines = 0
            valueLabel.translatesAutoresizingMaskIntoConstraints = false
            
            row.addSubview(labelLabel)
            row.addSubview(valueLabel)
            
            NSLayoutConstraint.activate([
                labelLabel.topAnchor.constraint(equalTo: row.topAnchor),
                labelLabel.leadingAnchor.constraint(equalTo: row.leadingAnchor),
                labelLabel.widthAnchor.constraint(equalToConstant: 120),
                
                valueLabel.topAnchor.constraint(equalTo: row.topAnchor),
                valueLabel.leadingAnchor.constraint(equalTo: labelLabel.trailingAnchor, constant: 8),
                valueLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor),
                valueLabel.bottomAnchor.constraint(equalTo: row.bottomAnchor)
            ])
            
            return row
        }
        
        let descriptionRow = createInfoRow(label: "Description", value: vendor.description)
        let addressRow = createInfoRow(label: "Address", value: vendor.address)
        let cityRow = createInfoRow(label: "City", value: vendor.city)
        let stateRow = createInfoRow(label: "State", value: vendor.state)
        let pincodeRow = createInfoRow(label: "Pincode", value: vendor.pincode)
        let openingTimeRow = createInfoRow(label: "Opening Time", value: formattedOpeningTime)
        let closingTimeRow = createInfoRow(label: "Closing Time", value: formattedClosingTime)
        let categoriesRow = createInfoRow(label: "Categories", value: categoryName)
        
        // Action Button
        let actionButton = UIButton()
        actionButton.layer.cornerRadius = 8
        actionButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        actionButton.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        
        if vendor.status == "1" {
            actionButton.setTitle("Disapprove", for: .normal)
            actionButton.setImage(UIImage(systemName: "xmark"), for: .normal)
            actionButton.backgroundColor = .systemRed
        } else {
            actionButton.setTitle("Approve", for: .normal)
            actionButton.setImage(UIImage(systemName: "checkmark"), for: .normal)
            actionButton.backgroundColor = .systemGreen
        }
        
        // Constraints for header view
        NSLayoutConstraint.activate([
            statusIndicator.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            statusIndicator.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            statusIndicator.widthAnchor.constraint(equalToConstant: 40),
            statusIndicator.heightAnchor.constraint(equalToConstant: 40),
            
            initialLabel.centerXAnchor.constraint(equalTo: statusIndicator.centerXAnchor),
            initialLabel.centerYAnchor.constraint(equalTo: statusIndicator.centerYAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: statusIndicator.topAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: statusIndicator.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            
            categoryLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            categoryLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            categoryLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            
            statusLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            statusLabel.heightAnchor.constraint(equalToConstant: 24),
            statusLabel.widthAnchor.constraint(equalToConstant: 100),
            
            idLabel.centerYAnchor.constraint(equalTo: statusLabel.centerYAnchor),
            idLabel.leadingAnchor.constraint(equalTo: statusLabel.trailingAnchor, constant: 8),
            idLabel.trailingAnchor.constraint(lessThanOrEqualTo: headerView.trailingAnchor, constant: -16),
            
            headerView.bottomAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 16)
        ])
        
        // Add all views to stack
        stackView.addArrangedSubview(headerView)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(descriptionRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(addressRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(cityRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(stateRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(pincodeRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(openingTimeRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(closingTimeRow)
        stackView.addArrangedSubview(UIView.separator())
        stackView.addArrangedSubview(categoriesRow)
        stackView.addArrangedSubview(UIView.separator())
        
        // Add action button
        let buttonContainer = UIView()
        buttonContainer.translatesAutoresizingMaskIntoConstraints = false
        buttonContainer.addSubview(actionButton)
        
        NSLayoutConstraint.activate([
            actionButton.topAnchor.constraint(equalTo: buttonContainer.topAnchor, constant: 24),
            actionButton.leadingAnchor.constraint(equalTo: buttonContainer.leadingAnchor, constant: 16),
            actionButton.trailingAnchor.constraint(equalTo: buttonContainer.trailingAnchor, constant: -16),
            actionButton.bottomAnchor.constraint(equalTo: buttonContainer.bottomAnchor),
            actionButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        stackView.addArrangedSubview(buttonContainer)
        
        // Main constraints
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
    
    @objc private func actionButtonTapped() {
        let newStatus = vendor.status == "1" ? "2" : "1"
        onStatusChange?(newStatus)
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - Extensions
extension UIView {
    static func separator() -> UIView {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale).isActive = true
        return view
    }
}

extension String {
    func capitalizingFirstLetter() -> String {
        return prefix(1).capitalized + dropFirst()
    }
    
    mutating func capitalizeFirstLetter() {
        self = self.capitalizingFirstLetter()
    }
    
    var capitalized: String {
        return capitalizingFirstLetter()
    }
}
