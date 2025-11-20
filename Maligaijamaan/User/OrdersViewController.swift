//
//  ordersViewController.swift
//  Maligaijamaan
//
//  Created by mano on 20/09/24.
//

import UIKit
import Foundation

// MARK: - Data Models
struct Order {
    let orderId: String
    let items: Int
    let totalAmount: Double
    let date: String
    let status: String
    let originalOrders: [[String: Any]]
}

struct OrderItem {
    let orderId: String
    let productName: String
    let price: Double
    let quantity: Int
    let dateCreated: String
    let status: String
}

class MyOrdersViewController: UIViewController {
    
    // MARK: - Properties
    private var orders: [Order] = []
    private var isLoading = true
    
    // MARK: - UI Components
    private let refreshControl = UIRefreshControl()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor.white
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(OrderTableViewCell.self, forCellReuseIdentifier: "OrderCell")
        tableView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
        return tableView
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.color = UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0)
        return indicator
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let emptyStateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "basket")
        imageView.tintColor = .gray
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let emptyStateTitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "No orders found"
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        return label
    }()
    
    private let emptyStateSubtitleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "You haven't placed any orders yet"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    private let startShoppingButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Start Shopping", for: .normal)
        button.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0) 
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        button.layer.cornerRadius = 8
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Orders"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        setupUI()
//        setupNavigationBar()
        fetchOrders()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = UIColor.white
        
        // Add subviews
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyStateView)
        
        // Setup empty state view
        emptyStateView.addSubview(emptyStateImageView)
        emptyStateView.addSubview(emptyStateTitleLabel)
        emptyStateView.addSubview(emptyStateSubtitleLabel)
        emptyStateView.addSubview(startShoppingButton)
        
        // Setup refresh control
        refreshControl.addTarget(self, action: #selector(refreshOrders), for: .valueChanged)
        tableView.refreshControl = refreshControl
        
        // Setup button action
        startShoppingButton.addTarget(self, action: #selector(startShoppingTapped), for: .touchUpInside)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        title = "My Orders"
        
        // Custom title appearance
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 24)
        ]
        
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        navigationController?.navigationBar.barTintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        // Add refresh button
        let refreshButton = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshOrders)
        )
        refreshButton.tintColor = .white
        navigationItem.rightBarButtonItem = refreshButton
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // TableView constraints
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading indicator constraints
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Empty state constraints
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            
            // Empty state image
            emptyStateImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImageView.heightAnchor.constraint(equalToConstant: 80),
            
            // Empty state title
            emptyStateTitleLabel.topAnchor.constraint(equalTo: emptyStateImageView.bottomAnchor, constant: 16),
            emptyStateTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            // Empty state subtitle
            emptyStateSubtitleLabel.topAnchor.constraint(equalTo: emptyStateTitleLabel.bottomAnchor, constant: 8),
            emptyStateSubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateSubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            // Start shopping button
            startShoppingButton.topAnchor.constraint(equalTo: emptyStateSubtitleLabel.bottomAnchor, constant: 24),
            startShoppingButton.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            startShoppingButton.widthAnchor.constraint(equalToConstant: 150),
            startShoppingButton.heightAnchor.constraint(equalToConstant: 44),
            startShoppingButton.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    // MARK: - Data Fetching
    private func fetchOrders() {
        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
              let secretKey = UserDefaults.standard.string(forKey: "key") else {
            handleNoOrders()
            return
        }
        
        let urlString = "https://cabnew.staging-rdegi.com/api/conformorder.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else {
            handleNoOrders()
            return
        }
        
        // Create URLRequest with timeout
        var request = URLRequest(url: url)
        request.timeoutInterval = 15.0
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.handleOrdersResponse(data: data, response: response, error: error)
            }
        }.resume()
    }
    
    private func handleOrdersResponse(data: Data?, response: URLResponse?, error: Error?) {
        defer {
            isLoading = false
            refreshControl.endRefreshing()
            updateUI()
        }
        
        guard let data = data,
              let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            handleNoOrders()
            return
        }
        
        // Handle empty response
        guard !data.isEmpty else {
            handleNoOrders()
            return
        }
        
        do {
            let json = try JSONSerialization.jsonObject(with: data, options: [])
            print("Response: \(json)")
            
            var ordersList: [[String: Any]] = []
            
            if let jsonArray = json as? [[String: Any]] {
                ordersList = jsonArray
            } else if let jsonDict = json as? [String: Any] {
                // Handle case where response is a dictionary containing orders
                for value in jsonDict.values {
                    if let valueArray = value as? [[String: Any]] {
                        ordersList = valueArray
                        break
                    }
                }
            }
            
            self.orders = groupOrdersByOrderId(ordersList)
            
        } catch {
            print("JSON parsing error: \(error)")
            handleNoOrders()
        }
    }
    
    private func groupOrdersByOrderId(_ ordersList: [[String: Any]]) -> [Order] {
        var groupedDict: [String: Order] = [:]
        
        for orderData in ordersList {
            let orderId = orderData["order_id"] as? String ?? "NO ID"
            
            if var existingOrder = groupedDict[orderId] {
                // Update existing order
                var updatedOriginalOrders = existingOrder.originalOrders
                updatedOriginalOrders.append(orderData)
                
                let price = parseDouble(orderData["price"] ?? orderData["product_price"])
                let qty = parseInt(orderData["Product_qty"] ?? orderData["quantity"])
                let itemTotal = price * Double(qty)
                
                groupedDict[orderId] = Order(
                    orderId: existingOrder.orderId,
                    items: existingOrder.items + 1,
                    totalAmount: existingOrder.totalAmount + itemTotal,
                    date: existingOrder.date,
                    status: existingOrder.status,
                    originalOrders: updatedOriginalOrders
                )
            } else {
                // Create new order group
                let price = parseDouble(orderData["price"] ?? orderData["product_price"])
                let qty = parseInt(orderData["Product_qty"] ?? orderData["quantity"])
                let itemTotal = price * Double(qty)
                
                let date = orderData["date_created"] as? String ??
                          orderData["created_at"] as? String ??
                          "Unknown date"
                let status = orderData["status"] as? String ?? "1"
                
                groupedDict[orderId] = Order(
                    orderId: orderId,
                    items: 1,
                    totalAmount: itemTotal,
                    date: date,
                    status: status,
                    originalOrders: [orderData]
                )
            }
        }
        
        return Array(groupedDict.values).sorted { $0.orderId > $1.orderId }
    }
    
    private func parseDouble(_ value: Any?) -> Double {
        if let stringValue = value as? String, !stringValue.isEmpty {
            return Double(stringValue) ?? 0.0
        } else if let doubleValue = value as? Double {
            return doubleValue
        } else if let intValue = value as? Int {
            return Double(intValue)
        }
        return 0.0
    }
    
    private func parseInt(_ value: Any?) -> Int {
        if let stringValue = value as? String, !stringValue.isEmpty {
            return Int(stringValue) ?? 1
        } else if let intValue = value as? Int {
            return intValue
        }
        return 1
    }
    
    private func handleNoOrders() {
        self.orders = []
    }
    
    private func updateUI() {
        loadingIndicator.stopAnimating()
        
        if isLoading {
            loadingIndicator.startAnimating()
            tableView.isHidden = true
            emptyStateView.isHidden = true
        } else if orders.isEmpty {
            tableView.isHidden = true
            emptyStateView.isHidden = false
        } else {
            tableView.isHidden = false
            emptyStateView.isHidden = true
            tableView.reloadData()
        }
    }
    
    // MARK: - Actions
    @objc private func refreshOrders() {
        isLoading = true
        fetchOrders()
    }
    
    @objc private func startShoppingTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Helper Methods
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
    
    private func formatDate(_ dateString: String) -> String {
        if dateString.count >= 10 {
            return String(dateString.prefix(10))
        }
        return dateString
    }
}

// MARK: - UITableViewDataSource
extension MyOrdersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orders.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderCell", for: indexPath) as! OrderTableViewCell
        let order = orders[indexPath.row]
        cell.configure(with: order, statusText: getStatusText(order.status), formattedDate: formatDate(order.date))
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MyOrdersViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let order = orders[indexPath.row]
        
        // Navigate to order detail screen
        let orderDetailVC = OrderDetailViewController(orderId: order.orderId) // This is the correct initialization
        navigationController?.pushViewController(orderDetailVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 140
    }
}

// MARK: - Custom Table View Cell
class OrderTableViewCell: UITableViewCell {
    
    private let cardView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.1
        view.layer.shadowRadius = 4
        return view
    }()
    
    private let orderIdLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 18)
        return label
    }()
    
    private let itemsLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = UIColor.black.withAlphaComponent(0.54)
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textColor = UIColor(red: 0.95, green: 0.75, blue: 0.3, alpha: 1.0)
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textAlignment = .center
        label.layer.borderColor = UIColor.black.cgColor
        label.layer.borderWidth = 1
        label.layer.cornerRadius = 10
        return label
    }()
    
    private let viewDetailsLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "View Details"
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .gray
        return label
    }()
    
    private let viewIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "eye")
        imageView.tintColor = .gray
        return imageView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(cardView)
        cardView.addSubview(orderIdLabel)
        cardView.addSubview(itemsLabel)
        cardView.addSubview(dateLabel)
        cardView.addSubview(priceLabel)
        cardView.addSubview(statusLabel)
        cardView.addSubview(viewDetailsLabel)
        cardView.addSubview(viewIcon)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            orderIdLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            orderIdLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            orderIdLabel.trailingAnchor.constraint(lessThanOrEqualTo: statusLabel.leadingAnchor, constant: -16),
            
            itemsLabel.topAnchor.constraint(equalTo: orderIdLabel.bottomAnchor, constant: 4),
            itemsLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            dateLabel.topAnchor.constraint(equalTo: itemsLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            priceLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 8),
            priceLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: cardView.bottomAnchor, constant: -16),
            
            statusLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            statusLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 100),
            statusLabel.heightAnchor.constraint(equalToConstant: 32),
            
            viewIcon.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),
            viewIcon.trailingAnchor.constraint(equalTo: viewDetailsLabel.leadingAnchor, constant: -4),
            viewIcon.widthAnchor.constraint(equalToConstant: 14),
            viewIcon.heightAnchor.constraint(equalToConstant: 14),
            
            viewDetailsLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),
            viewDetailsLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16)
        ])
    }
    
    func configure(with order: Order, statusText: String, formattedDate: String) {
        orderIdLabel.text = "Order ID: \(order.orderId)"
        itemsLabel.text = "Items: \(order.items)"
        dateLabel.text = "Ordered on: \(formattedDate)"
        priceLabel.text = order.totalAmount > 0 ? "₹\(String(format: "%.2f", order.totalAmount))" : "₹N/A"
        statusLabel.text = statusText
    }
}

