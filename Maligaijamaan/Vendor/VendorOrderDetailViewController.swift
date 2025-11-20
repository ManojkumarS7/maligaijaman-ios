//
//  VendorOrderDetailViewController.swift
//  Maligaijamaan
//
//  Created by mano on 01/07/25.
//

import UIKit

// MARK: - Models

struct VendorOrderItem {
    let productName: String
    let price: Double
    let quantity: Int
    let imagePath: String
    let itemTotal: Double
    
    init?(data: [String: Any]) {
        guard let productName = data["Product_name"] as? String ?? data["product_name"] as? String else {
            return nil
        }
        
        self.productName = productName
        
        // Parse price
        let priceStr = data["price"] as? String ?? data["product_price"] as? String ?? "0"
        self.price = Double(priceStr) ?? 0.0
        
        // Parse quantity
        let qtyStr = data["Product_qty"] as? String ?? data["quantity"] as? String ?? "1"
        self.quantity = Int(qtyStr) ?? 1
        
        self.imagePath = data["img_path"] as? String ?? data["image_path"] as? String ?? data["image"] as? String ?? ""
        self.itemTotal = self.price * Double(self.quantity)
    }
}

// MARK: - View Controller
class VendorOrderDetailViewController: UIViewController {
    
    // MARK: - Properties
    private let orderId: String
    private let storage = SecureStorage.shared
    private var isLoading = true
    private var orderItems: [VendorOrderItem] = []
    private var subtotal: Double = 0.0
    private let deliveryCharge: Double = 40.0
    private var orderStatus = "Processing"
    private var orderDate = "Unknown date"
    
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
        iv.image = UIImage(systemName: "shippingbox")
        iv.tintColor = .gray
        iv.contentMode = .scaleAspectFit
        return iv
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
    
    private let shoppingButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Start Shopping", for: .normal)
        button.backgroundColor = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0) // #FFC107
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.layer.cornerRadius = 8
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 32, bottom: 12, right: 32)
        return button
    }()
    
    // Order header components
    private let orderHeaderView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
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
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .gray
        return label
    }()
    
    // Order items table
    private let itemsTableView: UITableView = {
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.isScrollEnabled = false
        tv.register(OrderItemTableViewCell.self, forCellReuseIdentifier: "OrderItemCell")
        return tv
    }()
    
    // Bill summary
    private let billSummaryView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.05
        view.layer.shadowOffset = CGSize(width: 0, height: -5)
        view.layer.shadowRadius = 10
        return view
    }()
    
    private let subtotalLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Subtotal"
        return label
    }()
    
    private let subtotalValueLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.textAlignment = .right
        return label
    }()
    
    private let deliveryLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.text = "Delivery Charge"
        return label
    }()
    
    private let deliveryValueLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.textAlignment = .right
        return label
    }()
    
    private let totalLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.text = "Total Amount"
        return label
    }()
    
    private let totalValueLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textAlignment = .right
        label.textColor = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0) // #FFC107
        return label
    }()
    
    private let divider: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor.lightGray.withAlphaComponent(0.3)
        return view
    }()
    
    // MARK: - Initialization
    init(orderId: String) {
        self.orderId = orderId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        fetchOrderDetails()
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "Order Details"
        navigationController?.navigationBar.barTintColor = UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0) // #FFC107
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 20)
        ]
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 0.98, alpha: 1.0) // #F5F7FA
        
        // Add scroll view and content view
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Add loading indicator
        view.addSubview(loadingIndicator)
        
        // Add empty state view
        view.addSubview(emptyStateView)
        emptyStateView.addSubview(emptyStateIcon)
        emptyStateView.addSubview(emptyStateTitleLabel)
        emptyStateView.addSubview(emptyStateSubtitleLabel)
        emptyStateView.addSubview(shoppingButton)
        
        shoppingButton.addTarget(self, action: #selector(backToShopping), for: .touchUpInside)
        
        // Add order header
        contentView.addSubview(orderHeaderView)
        orderHeaderView.addSubview(orderIdLabel)
        orderHeaderView.addSubview(statusLabel)
        orderHeaderView.addSubview(dateLabel)
        
        // Add items table view
        contentView.addSubview(itemsTableView)
        itemsTableView.dataSource = self
        itemsTableView.delegate = self
        
        // Add bill summary
        contentView.addSubview(billSummaryView)
        billSummaryView.addSubview(subtotalLabel)
        billSummaryView.addSubview(subtotalValueLabel)
        billSummaryView.addSubview(deliveryLabel)
        billSummaryView.addSubview(deliveryValueLabel)
        billSummaryView.addSubview(divider)
        billSummaryView.addSubview(totalLabel)
        billSummaryView.addSubview(totalValueLabel)
        
        // Setup constraints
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
            
            shoppingButton.topAnchor.constraint(equalTo: emptyStateSubtitleLabel.bottomAnchor, constant: 24),
            shoppingButton.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            shoppingButton.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            
            orderHeaderView.topAnchor.constraint(equalTo: contentView.topAnchor),
            orderHeaderView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            orderHeaderView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            orderIdLabel.topAnchor.constraint(equalTo: orderHeaderView.topAnchor, constant: 16),
            orderIdLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            orderIdLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            
            statusLabel.topAnchor.constraint(equalTo: orderIdLabel.bottomAnchor, constant: 4),
            statusLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            
            dateLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            dateLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            dateLabel.bottomAnchor.constraint(equalTo: orderHeaderView.bottomAnchor, constant: -16),
            
            itemsTableView.topAnchor.constraint(equalTo: orderHeaderView.bottomAnchor, constant: 8),
            itemsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            itemsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            itemsTableView.heightAnchor.constraint(equalToConstant: 0), // Will be updated
            
            billSummaryView.topAnchor.constraint(equalTo: itemsTableView.bottomAnchor, constant: 8),
            billSummaryView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            billSummaryView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            billSummaryView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            subtotalLabel.topAnchor.constraint(equalTo: billSummaryView.topAnchor, constant: 16),
            subtotalLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            
            subtotalValueLabel.centerYAnchor.constraint(equalTo: subtotalLabel.centerYAnchor),
            subtotalValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            
            deliveryLabel.topAnchor.constraint(equalTo: subtotalLabel.bottomAnchor, constant: 8),
            deliveryLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            
            deliveryValueLabel.centerYAnchor.constraint(equalTo: deliveryLabel.centerYAnchor),
            deliveryValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            
            divider.topAnchor.constraint(equalTo: deliveryLabel.bottomAnchor, constant: 12),
            divider.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            divider.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            divider.heightAnchor.constraint(equalToConstant: 1),
            
            totalLabel.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 12),
            totalLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            totalLabel.bottomAnchor.constraint(equalTo: billSummaryView.bottomAnchor, constant: -16),
            
            totalValueLabel.centerYAnchor.constraint(equalTo: totalLabel.centerYAnchor),
            totalValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16)
        ])
    }
    
    // MARK: - Actions
    @objc private func backToShopping() {
        navigationController?.popViewController(animated: true)
    }
    
    // MARK: - Networking
    private func fetchOrderDetails() {
        loadingIndicator.startAnimating()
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
                if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                    let filtered = json.filter { ($0["order_id"] as? String) == self.orderId }
                    
                    // Calculate subtotal and get order items
                    var subtotal: Double = 0.0
                    var orderItems: [VendorOrderItem] = []
                    
                    for item in filtered {
                        if let orderItem = VendorOrderItem(data: item) {
                            orderItems.append(orderItem)
                            subtotal += orderItem.itemTotal
                        }
                    }
                    
                    // Determine order status and date
                    var status = "Processing"
                    var date = "Unknown date"
                    
                    if let firstItem = filtered.first {
                        if let statusCode = firstItem["status"] as? String {
                            switch statusCode {
                            case "2": status = "Shipped"
                            case "3": status = "Delivered"
                            case "4": status = "Cancelled"
                            default: break
                            }
                        }
                        
                        if let dateStr = firstItem["date_created"] as? String ?? firstItem["created_at"] as? String {
                            date = self.formatDate(dateStr)
                        }
                    }
                    
                    DispatchQueue.main.async {
                        self.orderItems = orderItems
                        self.subtotal = subtotal
                        self.orderStatus = status
                        self.orderDate = date
                        
                        self.updateUI()
                        
                        // Update table view height based on content
                        let itemHeight: CGFloat = 100 // Approximate height per item
                        let totalHeight = itemHeight * CGFloat(orderItems.count)
                        self.itemsTableView.heightAnchor.constraint(equalToConstant: totalHeight).isActive = true
                        
                        self.emptyStateView.isHidden = !orderItems.isEmpty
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
    
    // MARK: - Helper Methods
    private func updateUI() {
        orderIdLabel.text = "Order #\(orderId)"
        statusLabel.text = "Status: \(orderStatus)"
        statusLabel.textColor = getStatusColor(orderStatus)
        dateLabel.text = "Date: \(orderDate)"
        
        subtotalValueLabel.text = String(format: "₹%.2f", subtotal)
        deliveryValueLabel.text = String(format: "₹%.2f", deliveryCharge)
        totalValueLabel.text = String(format: "₹%.2f", subtotal + deliveryCharge)
        
        itemsTableView.reloadData()
    }
    
    private func showEmptyState() {
        DispatchQueue.main.async {
            self.loadingIndicator.stopAnimating()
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
    
    private func formatDate(_ dateStr: String) -> String {
        if dateStr.count >= 10 {
            return String(dateStr.prefix(10))
        }
        return dateStr
    }
    
    private func getStatusColor(_ status: String) -> UIColor {
        switch status.lowercased() {
        case "processing": return .systemBlue
        case "shipped": return .systemOrange
        case "delivered": return .systemGreen
        case "cancelled": return .systemRed
        default: return .gray
        }
    }
}

// MARK: - Table View Data Source & Delegate
extension VendorOrderDetailViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orderItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderItemCell", for: indexPath) as! VendorsOrderItemTableViewCell
        let item = orderItems[indexPath.row]
        cell.configure(with: item)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100 // Fixed height for each item
    }
}

// MARK: - Custom Table View Cell
class VendorsOrderItemTableViewCell: UITableViewCell {
    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 8
        iv.clipsToBounds = true
        return iv
    }()
    
    private let productNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 2
        return label
    }()
    
    private let priceQuantityLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .darkGray
        return label
    }()
    
    private let itemTotalLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.boldSystemFont(ofSize: 16)
        return label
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
        
        contentView.addSubview(containerView)
        containerView.addSubview(productImageView)
        containerView.addSubview(productNameLabel)
        containerView.addSubview(priceQuantityLabel)
        containerView.addSubview(itemTotalLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            productImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            productImageView.widthAnchor.constraint(equalToConstant: 60),
            productImageView.heightAnchor.constraint(equalToConstant: 60),
            productImageView.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -12),
            
            productNameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            productNameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            productNameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            priceQuantityLabel.topAnchor.constraint(equalTo: productNameLabel.bottomAnchor, constant: 4),
            priceQuantityLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            
            itemTotalLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            itemTotalLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])
    }
    
    func configure(with item: VendorOrderItem) {
        productNameLabel.text = item.productName
        priceQuantityLabel.text = String(format: "₹%.2f × %d", item.price, item.quantity)
        itemTotalLabel.text = String(format: "₹%.2f", item.itemTotal)
        
        // Load product image
        if let url = URL(string: item.imagePath) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.productImageView.image = image
                    }
                } else {
                    DispatchQueue.main.async {
                        self?.productImageView.image = UIImage(systemName: "photo")
                        self?.productImageView.tintColor = .lightGray
                        self?.productImageView.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
                    }
                }
            }.resume()
        } else {
            productImageView.image = UIImage(systemName: "photo")
            productImageView.tintColor = .lightGray
            productImageView.backgroundColor = UIColor(white: 0.95, alpha: 1.0)
        }
    }
}
