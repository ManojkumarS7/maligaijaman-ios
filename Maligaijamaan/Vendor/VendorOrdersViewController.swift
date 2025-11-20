//
//  VendorOrdersViewController.swift
//  Maligaijamaan
//
//  Created by mano on 01/07/25.
//

import UIKit

// MARK: - Models
struct VendorOrder {
    let orderId: String
    let items: Int
    let totalAmount: Double
    let date: String
    let status: String
    let customerName: String
    let customerPhone: String
    let originalOrders: [[String: Any]]
    
    init?(orderId: String, data: [String: Any]) {
        guard let items = data["items"] as? Int,
              let totalAmount = data["total_amount"] as? Double,
              let date = data["date"] as? String,
              let status = data["status"] as? String,
              let originalOrders = data["original_orders"] as? [[String: Any]],
              !originalOrders.isEmpty else {
            return nil
        }
        
        self.orderId = orderId
        self.items = items
        self.totalAmount = totalAmount
        self.date = date
        self.status = status
        self.originalOrders = originalOrders
        
        // Get customer info from first order
        let firstOrder = originalOrders[0]
        self.customerName = firstOrder["name"] as? String ?? "Unknown"
        self.customerPhone = firstOrder["phone"] as? String ?? "N/A"
    }
}

// MARK: - View Controller
class VendorOrdersViewController: UIViewController {
    
    // MARK: - Properties
    private let storage = SecureStorage.shared
    private var isLoading = true
    private var orders: [VendorOrder] = []
    
    // MARK: - UI Components
    private let tableView: UITableView = {
            let tv = UITableView()
            tv.translatesAutoresizingMaskIntoConstraints = false
            tv.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0) // #F5F7FA
            tv.separatorStyle = .none
            tv.register(VendorOrderTableViewCell.self, forCellReuseIdentifier: "VendorOrderCell")
            return tv
        }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0) // #FFC107
        return indicator
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let emptyStateIcon: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.image = UIImage(systemName: "store")
        iv.tintColor = .gray
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let emptyStateTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "No customer orders found"
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        return label
    }()
    
    private let emptyStateSubtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "You haven't received any orders yet"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    private let backToDashboardButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Back to Dashboard", for: .normal)
        button.backgroundColor = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0) // #FFC107
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 8
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 32, bottom: 12, right: 32)
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        fetchOrders()
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "Vendor Orders"
        navigationController?.navigationBar.barTintColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0) // #FFC107
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 24)
        ]
        
        // Add refresh button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshOrders)
        )
        navigationItem.rightBarButtonItem?.tintColor = .white
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0) // #F5F7FA
        
        // Add table view
        view.addSubview(tableView)
        tableView.dataSource = self
        tableView.delegate = self
        
        // Add loading indicator
        view.addSubview(loadingIndicator)
        
        // Add empty state view
        view.addSubview(emptyStateView)
        emptyStateView.addSubview(emptyStateIcon)
        emptyStateView.addSubview(emptyStateTitleLabel)
        emptyStateView.addSubview(emptyStateSubtitleLabel)
        emptyStateView.addSubview(backToDashboardButton)
        
        backToDashboardButton.addTarget(self, action: #selector(backToDashboard), for: .touchUpInside)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8),
            
            emptyStateIcon.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateIcon.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateIcon.widthAnchor.constraint(equalToConstant: 80),
            emptyStateIcon.heightAnchor.constraint(equalToConstant: 80),
            
            emptyStateTitleLabel.topAnchor.constraint(equalTo: emptyStateIcon.bottomAnchor, constant: 16),
            emptyStateTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptyStateSubtitleLabel.topAnchor.constraint(equalTo: emptyStateTitleLabel.bottomAnchor, constant: 8),
            emptyStateSubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateSubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            backToDashboardButton.topAnchor.constraint(equalTo: emptyStateSubtitleLabel.bottomAnchor, constant: 24),
            backToDashboardButton.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            backToDashboardButton.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func refreshOrders() {
        fetchOrders()
    }
    
    @objc private func backToDashboard() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Networking
    private func fetchOrders() {
        loadingIndicator.startAnimating()
        tableView.isHidden = true
        emptyStateView.isHidden = true
        
        guard let vendorId = storage.read(key: "vendor_id") else {
            showEmptyState()
            return
        }
        
        let urlString = "\(AppConfig.baseURL)api/vendor_order_list.php?vendor_id=\(vendorId)"
        guard let url = URL(string: urlString) else {
            showError(message: "Invalid URL")
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.loadingIndicator.stopAnimating()
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showError(message: error.localizedDescription)
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showError(message: "No data received")
                }
                return
            }
            
            do {
                var responseString = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                
                // Handle special case where response starts with "JSON"
                if responseString.hasPrefix("JSON") {
                    responseString = String(responseString.dropFirst(4)).trimmingCharacters(in: .whitespacesAndNewlines)
                }
                
                if responseString.isEmpty {
                    DispatchQueue.main.async {
                        self.showEmptyState()
                    }
                    return
                }
                
                guard let jsonData = responseString.data(using: .utf8) else {
                    DispatchQueue.main.async {
                        self.showError(message: "Invalid response data")
                    }
                    return
                }
                
                if let ordersList = try JSONSerialization.jsonObject(with: jsonData) as? [[String: Any]] {
                    let groupedOrders = self.groupOrdersByOrderId(ordersList)
                    let vendorOrders = groupedOrders.compactMap { VendorOrder(orderId: $0.key, data: $0.value) }
                    
                    DispatchQueue.main.async {
                        self.orders = vendorOrders.sorted { $0.orderId > $1.orderId } // Sort by order ID (newest first)
                        self.tableView.reloadData()
                        self.tableView.isHidden = false
                        self.emptyStateView.isHidden = !self.orders.isEmpty
                    }
                } else {
                    DispatchQueue.main.async {
                        self.showError(message: "Failed to parse orders")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showError(message: "Error parsing response: \(error.localizedDescription)")
                }
            }
        }
        
        task.resume()
    }
    
    private func groupOrdersByOrderId(_ ordersList: [[String: Any]]) -> [String: [String: Any]] {
        var grouped = [String: [String: Any]]()
        
        for order in ordersList {
            guard let orderID = order["order_id"] as? String else { continue }
            
            if grouped[orderID] == nil {
                grouped[orderID] = [
                    "order_id": orderID,
                    "items": 1,
                    "total_amount": 0.0,
                    "date": order["date_created"] as? String ?? "Unknown date",
                    "status": order["status"] as? String ?? "1",
                    "original_orders": [order]
                ]
            } else {
                // Copy the existing order data to avoid overlapping access
                var existingOrder = grouped[orderID]!
                
                // Update items count
                existingOrder["items"] = (existingOrder["items"] as? Int ?? 0) + 1
                
                // Append to original_orders array
                if var originalOrders = existingOrder["original_orders"] as? [[String: Any]] {
                    originalOrders.append(order)
                    existingOrder["original_orders"] = originalOrders
                }
                
                // Update total amount (moved here to work with local copy)
                let productPrice: Double
                if let priceStr = order["product_price"] as? String, let price = Double(priceStr) {
                    productPrice = price
                } else if let price = order["product_price"] as? Double {
                    productPrice = price
                } else {
                    productPrice = 0.0
                }
                
                let quantity: Int
                if let qtyStr = order["qty"] as? String, let qty = Int(qtyStr) {
                    quantity = qty
                } else if let qty = order["qty"] as? Int {
                    quantity = qty
                } else {
                    quantity = 1
                }
                
                let itemTotal = productPrice * Double(quantity)
                existingOrder["total_amount"] = (existingOrder["total_amount"] as? Double ?? 0.0) + itemTotal
                
                // Assign the updated order back to the dictionary
                grouped[orderID] = existingOrder
            }
            
            // Calculate price for new orders only
            if grouped[orderID]?["items"] as? Int == 1 {
                let productPrice: Double
                if let priceStr = order["product_price"] as? String, let price = Double(priceStr) {
                    productPrice = price
                } else if let price = order["product_price"] as? Double {
                    productPrice = price
                } else {
                    productPrice = 0.0
                }
                
                let quantity: Int
                if let qtyStr = order["qty"] as? String, let qty = Int(qtyStr) {
                    quantity = qty
                } else if let qty = order["qty"] as? Int {
                    quantity = qty
                } else {
                    quantity = 1
                }
                
                let itemTotal = productPrice * Double(quantity)
                grouped[orderID]?["total_amount"] = itemTotal
            }
        }
        
        return grouped
    }
    
    // MARK: - Helper Methods
    private func showEmptyState() {
        DispatchQueue.main.async {
            self.loadingIndicator.stopAnimating()
            self.tableView.isHidden = true
            self.emptyStateView.isHidden = false
        }
    }
    
    private func showError(message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
            
            self.showEmptyState()
        }
    }
    
    private func getStatusText(_ status: String) -> String {
        switch status {
        case "1": return "Order placed"
        case "2": return "Processing"
        case "3": return "Shipped"
        case "4": return "Delivered"
        case "5": return "Cancelled"
        default: return "Order placed"
        }
    }
    
    private func getStatusColor(_ status: String) -> UIColor {
        switch status {
        case "1": return .systemBlue
        case "2": return .systemOrange
        case "3": return .systemPurple
        case "4": return .systemGreen
        case "5": return .systemRed
        default: return .systemBlue
        }
    }
    
    // MARK: - Order Status Update
    private func showUpdateStatusDialog(for orderId: String, currentStatus: String) {
        let alert = UIAlertController(title: "Update Order Status", message: "Order #\(orderId)", preferredStyle: .actionSheet)
        
        let statuses = [
            ("1", "Order placed"),
            ("2", "Processing"),
            ("3", "Shipped"),
            ("4", "Delivered"),
            ("5", "Cancelled")
        ]
        
        for (statusValue, statusTitle) in statuses {
            let action = UIAlertAction(title: statusTitle, style: .default) { [weak self] _ in
                self?.updateOrderStatus(orderId: orderId, newStatus: statusValue)
            }
            
            if statusValue == currentStatus {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func updateOrderStatus(orderId: String, newStatus: String) {
        guard let vendorId = storage.read(key: "vendor_id") else {
            showError(message: "Vendor ID not found")
            return
        }
        
        loadingIndicator.startAnimating()
        
        let urlString = "https://maligaijaman.rdegi.com/api/update_order_status.php"
        guard let url = URL(string: urlString) else {
            showError(message: "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "vendor_id=\(vendorId)&order_id=\(orderId)&status=\(newStatus)"
        request.httpBody = body.data(using: .utf8)
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.loadingIndicator.stopAnimating()
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showError(message: error.localizedDescription)
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showError(message: "No data received")
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    DispatchQueue.main.async {
                        if json["status"] as? String == "success" {
                            // Show success message
                            let alert = UIAlertController(title: "Success", message: "Order status updated successfully", preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                                self.fetchOrders() // Refresh orders
                            }))
                            self.present(alert, animated: true)
                        } else {
                            self.showError(message: json["message"] as? String ?? "Failed to update status")
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showError(message: "Error parsing response")
                }
            }
        }
        
        task.resume()
    }
}

// MARK: - Table View Data Source & Delegate
extension VendorOrdersViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orders.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "VendorOrderCell", for: indexPath) as! VendorOrderTableViewCell
        let order = orders[indexPath.row]
        cell.configure(with: order)
        
        // Only show update button if not delivered or cancelled
        if order.status != "4" && order.status != "5" {
            cell.updateStatusAction = { [weak self] in
                self?.showUpdateStatusDialog(for: order.orderId, currentStatus: order.status)
            }
        } else {
            cell.updateStatusAction = nil
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let order = orders[indexPath.row]
        let detailVC = VendorOrderDetailViewController(orderId: order.orderId)
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 280 // Adjust based on your content
    }
}

// MARK: - Custom Table View Cell
class VendorOrderTableViewCell: UITableViewCell {
    var updateStatusAction: (() -> Void)?
    
    private let cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.gray.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 1)
        view.layer.shadowRadius = 5
        return view
    }()
    
    private let orderIdLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 18)
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textColor = .white
        label.textAlignment = .center
        label.layer.cornerRadius = 10
        label.clipsToBounds = true
        return label
    }()
    
    private let customerInfoView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        view.layer.cornerRadius = 8
        return view
    }()
    
    private let customerNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let customerPhoneLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private let itemsLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private let totalAmountLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textColor = UIColor(red: 0.949, green: 0.745, blue: 0.298, alpha: 1.0) // #F2BE4C
        return label
    }()
    
    private let totalTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .gray
        label.text = "Total Amount"
        return label
    }()
    
    private let updateStatusButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Update Status", for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0) // #FFC107
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 8
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        return button
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        
        contentView.addSubview(cardView)
        cardView.addSubview(orderIdLabel)
        cardView.addSubview(statusLabel)
        cardView.addSubview(customerInfoView)
        customerInfoView.addSubview(customerNameLabel)
        customerInfoView.addSubview(customerPhoneLabel)
        cardView.addSubview(itemsLabel)
        cardView.addSubview(dateLabel)
        cardView.addSubview(totalAmountLabel)
        cardView.addSubview(totalTitleLabel)
        cardView.addSubview(updateStatusButton)
        
        updateStatusButton.addTarget(self, action: #selector(updateStatusTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            orderIdLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            orderIdLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            statusLabel.centerYAnchor.constraint(equalTo: orderIdLabel.centerYAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            statusLabel.widthAnchor.constraint(equalToConstant: 120),
            statusLabel.heightAnchor.constraint(equalToConstant: 30),
            
            customerInfoView.topAnchor.constraint(equalTo: orderIdLabel.bottomAnchor, constant: 12),
            customerInfoView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            customerInfoView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            customerInfoView.heightAnchor.constraint(equalToConstant: 80),
            
            customerNameLabel.topAnchor.constraint(equalTo: customerInfoView.topAnchor, constant: 12),
            customerNameLabel.leadingAnchor.constraint(equalTo: customerInfoView.leadingAnchor, constant: 12),
            customerNameLabel.trailingAnchor.constraint(equalTo: customerInfoView.trailingAnchor, constant: -12),
            
            customerPhoneLabel.topAnchor.constraint(equalTo: customerNameLabel.bottomAnchor, constant: 8),
            customerPhoneLabel.leadingAnchor.constraint(equalTo: customerInfoView.leadingAnchor, constant: 12),
            customerPhoneLabel.trailingAnchor.constraint(equalTo: customerInfoView.trailingAnchor, constant: -12),
            
            itemsLabel.topAnchor.constraint(equalTo: customerInfoView.bottomAnchor, constant: 12),
            itemsLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            dateLabel.topAnchor.constraint(equalTo: itemsLabel.bottomAnchor, constant: 6),
            dateLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            totalAmountLabel.topAnchor.constraint(equalTo: customerInfoView.bottomAnchor, constant: 12),
            totalAmountLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            totalTitleLabel.topAnchor.constraint(equalTo: totalAmountLabel.bottomAnchor, constant: 4),
            totalTitleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            updateStatusButton.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 16),
            updateStatusButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            updateStatusButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with order: VendorOrder) {
        orderIdLabel.text = "Order #\(order.orderId)"
        statusLabel.text = getStatusText(order.status)
        statusLabel.backgroundColor = getStatusColor(order.status)
        
        customerNameLabel.text = "Customer: \(order.customerName)"
        customerPhoneLabel.text = "Phone: \(order.customerPhone)"
        
        itemsLabel.text = "\(order.items) item\(order.items == 1 ? "" : "s")"
        
        let dateString = order.date.count >= 10 ? String(order.date.prefix(10)) : order.date
        dateLabel.text = "Date: \(dateString)"
        
        totalAmountLabel.text = String(format: "₹%.2f", order.totalAmount)
        
        // Hide update button if order is delivered or cancelled
        updateStatusButton.isHidden = (order.status == "4" || order.status == "5")
    }
    
    private func getStatusText(_ status: String) -> String {
        switch status {
        case "1": return "Order placed"
        case "2": return "Processing"
        case "3": return "Shipped"
        case "4": return "Delivered"
        case "5": return "Cancelled"
        default: return "Order placed"
        }
    }
    
    private func getStatusColor(_ status: String) -> UIColor {
        switch status {
        case "1": return .systemBlue
        case "2": return .systemOrange
        case "3": return .systemPurple
        case "4": return .systemGreen
        case "5": return .systemRed
        default: return .systemBlue
        }
    }
    
    @objc private func updateStatusTapped() {
        updateStatusAction?()
    }
}


