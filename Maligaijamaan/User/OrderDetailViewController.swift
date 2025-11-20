//
//  OrderDetailViewController.swift
//  Maligaijamaan
//
//  Created by mano on 12/06/25.
//

import UIKit
import Foundation

struct MyOrderItem {
    let productName: String
    let price: Double
    let quantity: Int
    let imagePath: String
    let orderId: String
    let status: String
    let dateCreated: String
    let paymentMethod: String
    
    var itemTotal: Double {
        return price * Double(quantity)
    }
}

class OrderDetailViewController: UIViewController {
    
    // MARK: - Properties
    private let orderId: String
    private var orderItems: [MyOrderItem] = []
    private var subtotal: Double = 0.0
    private let deliveryCharge: Double = 40.0
    private var orderStatus: String = "Processing"
    
    // Brand Colors
    private let primaryColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let secondaryColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    
    // MARK: - UI Elements
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let tableView = UITableView()
    private let billSummaryView = UIView()
    private let emptyView = UIView()
    
    // Bill Summary Labels
    private let subtotalLabel = UILabel()
    private let subtotalValueLabel = UILabel()
    private let deliveryLabel = UILabel()
    private let deliveryValueLabel = UILabel()
    private let totalLabel = UILabel()
    private let totalValueLabel = UILabel()
    private let reorderButton = UIButton(type: .system)
    
    // Header Labels
    private let orderHeaderView = UIView()
    private let orderIdLabel = UILabel()
    private let orderStatusLabel = UILabel()
    private let orderDateLabel = UILabel()
    
    // MARK: - Initializer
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
        setupConstraints()
        fetchOrderDetails()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = primaryColor
        
//        setupNavigationBar()
        
        title = "Orders"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        // Loading Indicator
        loadingIndicator.color = secondaryColor
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        // Table View
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(OrderItemTableViewCell.self, forCellReuseIdentifier: "OrderItemCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        // Order Header
        setupOrderHeader()
        
        // Bill Summary
        setupBillSummary()
        
        // Empty View
        setupEmptyView()
        
        view.addSubview(loadingIndicator)
        view.addSubview(orderHeaderView)
        view.addSubview(tableView)
        view.addSubview(billSummaryView)
        view.addSubview(emptyView)
        
        orderHeaderView.isHidden = true
        tableView.isHidden = true
        billSummaryView.isHidden = true
        emptyView.isHidden = true
        loadingIndicator.startAnimating()
    }
    
    private func setupNavigationBar() {
        title = "Order Details"
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 20)
        ]
        navigationController?.navigationBar.barTintColor = primaryColor
        navigationController?.navigationBar.isTranslucent = false
        
        let statusButton = UIBarButtonItem(
            title: "Show Status",
            style: .plain,
            target: self,
            action: #selector(showStatusTapped)
        )
        statusButton.tintColor = secondaryColor
        navigationItem.rightBarButtonItem = statusButton
    }
    
    private func setupOrderHeader() {
        orderHeaderView.backgroundColor = .white
        orderHeaderView.translatesAutoresizingMaskIntoConstraints = false
        
        orderIdLabel.font = UIFont.boldSystemFont(ofSize: 18)
        orderIdLabel.textColor = .black
        orderIdLabel.translatesAutoresizingMaskIntoConstraints = false
        
        orderStatusLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        orderStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        orderDateLabel.font = UIFont.systemFont(ofSize: 14)
        orderDateLabel.textColor = .gray
        orderDateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        orderHeaderView.addSubview(orderIdLabel)
        orderHeaderView.addSubview(orderStatusLabel)
        orderHeaderView.addSubview(orderDateLabel)
    }
    
    private func setupBillSummary() {
        billSummaryView.backgroundColor = .white
        billSummaryView.layer.shadowColor = UIColor.black.cgColor
        billSummaryView.layer.shadowOpacity = 0.05
        billSummaryView.layer.shadowOffset = CGSize(width: 0, height: -5)
        billSummaryView.layer.shadowRadius = 10
        billSummaryView.translatesAutoresizingMaskIntoConstraints = false
        
        subtotalLabel.text = "Subtotal"
        subtotalLabel.font = UIFont.systemFont(ofSize: 16)
        subtotalLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtotalValueLabel.font = UIFont.systemFont(ofSize: 16)
        subtotalValueLabel.textAlignment = .right
        subtotalValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        deliveryLabel.text = "Delivery Charge"
        deliveryLabel.font = UIFont.systemFont(ofSize: 16)
        deliveryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        deliveryValueLabel.text = "₹\(String(format: "%.2f", deliveryCharge))"
        deliveryValueLabel.font = UIFont.systemFont(ofSize: 16)
        deliveryValueLabel.textAlignment = .right
        deliveryValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        totalLabel.text = "Total Amount"
        totalLabel.font = UIFont.boldSystemFont(ofSize: 18)
        totalLabel.translatesAutoresizingMaskIntoConstraints = false
        
        totalValueLabel.font = UIFont.boldSystemFont(ofSize: 18)
        totalValueLabel.textColor = primaryColor
        totalValueLabel.textAlignment = .right
        totalValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Reorder Button
        reorderButton.setTitle("Reorder", for: .normal)
        reorderButton.backgroundColor = secondaryColor
        reorderButton.setTitleColor(.white, for: .normal)
        reorderButton.layer.cornerRadius = 8
        reorderButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        reorderButton.addTarget(self, action: #selector(reorderTapped), for: .touchUpInside)
        reorderButton.translatesAutoresizingMaskIntoConstraints = false
        
        let separatorLine = UIView()
        separatorLine.backgroundColor = UIColor.lightGray
        separatorLine.translatesAutoresizingMaskIntoConstraints = false
        
        billSummaryView.addSubview(subtotalLabel)
        billSummaryView.addSubview(subtotalValueLabel)
        billSummaryView.addSubview(deliveryLabel)
        billSummaryView.addSubview(deliveryValueLabel)
        billSummaryView.addSubview(separatorLine)
        billSummaryView.addSubview(totalLabel)
        billSummaryView.addSubview(totalValueLabel)
        billSummaryView.addSubview(reorderButton)
    }
    
    private func setupEmptyView() {
        emptyView.backgroundColor = .clear
        emptyView.translatesAutoresizingMaskIntoConstraints = false
        
        let imageView = UIImageView(image: UIImage(systemName: "basket"))
        imageView.tintColor = secondaryColor
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "No orders found"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textAlignment = .center
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "You haven't placed any orders yet"
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = .white
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let startShoppingButton = UIButton(type: .system)
        startShoppingButton.setTitle("Start Shopping", for: .normal)
        startShoppingButton.backgroundColor = secondaryColor
        startShoppingButton.setTitleColor(.white, for: .normal)
        startShoppingButton.layer.cornerRadius = 8
        startShoppingButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        startShoppingButton.addTarget(self, action: #selector(startShoppingTapped), for: .touchUpInside)
        startShoppingButton.translatesAutoresizingMaskIntoConstraints = false
        
        emptyView.addSubview(imageView)
        emptyView.addSubview(titleLabel)
        emptyView.addSubview(subtitleLabel)
        emptyView.addSubview(startShoppingButton)
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: emptyView.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: emptyView.centerYAnchor, constant: -100),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor, constant: -16),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor, constant: 16),
            subtitleLabel.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor, constant: -16),
            
            startShoppingButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 24),
            startShoppingButton.centerXAnchor.constraint(equalTo: emptyView.centerXAnchor),
            startShoppingButton.widthAnchor.constraint(equalToConstant: 150),
            startShoppingButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    // MARK: - Constraints
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Order Header
            orderHeaderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            orderHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            orderHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            orderHeaderView.heightAnchor.constraint(equalToConstant: 100),
            
            orderIdLabel.topAnchor.constraint(equalTo: orderHeaderView.topAnchor, constant: 16),
            orderIdLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            orderIdLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            
            orderStatusLabel.topAnchor.constraint(equalTo: orderIdLabel.bottomAnchor, constant: 4),
            orderStatusLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            orderStatusLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            
            orderDateLabel.topAnchor.constraint(equalTo: orderStatusLabel.bottomAnchor, constant: 4),
            orderDateLabel.leadingAnchor.constraint(equalTo: orderHeaderView.leadingAnchor, constant: 16),
            orderDateLabel.trailingAnchor.constraint(equalTo: orderHeaderView.trailingAnchor, constant: -16),
            
            // Table View
            tableView.topAnchor.constraint(equalTo: orderHeaderView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: billSummaryView.topAnchor),
            
            // Bill Summary
            billSummaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            billSummaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            billSummaryView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            billSummaryView.heightAnchor.constraint(equalToConstant: 180),
            
            // Bill Summary Content
            subtotalLabel.topAnchor.constraint(equalTo: billSummaryView.topAnchor, constant: 16),
            subtotalLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            
            subtotalValueLabel.topAnchor.constraint(equalTo: billSummaryView.topAnchor, constant: 16),
            subtotalValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            subtotalValueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: subtotalLabel.trailingAnchor, constant: 16),
            
            deliveryLabel.topAnchor.constraint(equalTo: subtotalLabel.bottomAnchor, constant: 8),
            deliveryLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            
            deliveryValueLabel.topAnchor.constraint(equalTo: subtotalValueLabel.bottomAnchor, constant: 8),
            deliveryValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            deliveryValueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: deliveryLabel.trailingAnchor, constant: 16),
            
            totalLabel.topAnchor.constraint(equalTo: deliveryLabel.bottomAnchor, constant: 24),
            totalLabel.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            
            totalValueLabel.topAnchor.constraint(equalTo: deliveryValueLabel.bottomAnchor, constant: 24),
            totalValueLabel.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            totalValueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: totalLabel.trailingAnchor, constant: 16),
            
            reorderButton.topAnchor.constraint(equalTo: totalLabel.bottomAnchor, constant: 16),
            reorderButton.leadingAnchor.constraint(equalTo: billSummaryView.leadingAnchor, constant: 16),
            reorderButton.trailingAnchor.constraint(equalTo: billSummaryView.trailingAnchor, constant: -16),
            reorderButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Empty View
            emptyView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func showStatusTapped() {
          let statusVC = OrderStatusViewController()
          navigationController?.pushViewController(statusVC, animated: true)
      }
      
      @objc private func reorderTapped() {
          let alert = UIAlertController(title: "Reordering...", message: nil, preferredStyle: .alert)
          present(alert, animated: true)
          DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
              alert.dismiss(animated: true)
          }
      }
      
      @objc private func startShoppingTapped() {
          navigationController?.popViewController(animated: true)
      }
    
    // MARK: - API Call
    private func fetchOrderDetails() {
        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
              let secretKey = UserDefaults.standard.string(forKey: "key") else {
            showEmptyState()
            return
        }
        
        let urlString = "https://cabnew.staging-rdegi.com/api/conformorder.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else {
            showEmptyState()
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.handleAPIResponse(data: data, response: response, error: error)
            }
        }
        
        task.resume()
    }
    
    private func handleAPIResponse(data: Data?, response: URLResponse?, error: Error?) {
        loadingIndicator.stopAnimating()
        
        guard let data = data,
              let json = try? JSONSerialization.jsonObject(with: data) else {
            showEmptyState()
            return
        }
        
        var allOrders: [[String: Any]] = []
        
        if let ordersArray = json as? [[String: Any]] {
            allOrders = ordersArray
        } else if let ordersDict = json as? [String: Any] {
            for (_, value) in ordersDict {
                if let orderArray = value as? [[String: Any]] {
                    allOrders = orderArray
                    break
                }
            }
        }
        
        let filteredOrders = allOrders.filter { order in
            return (order["order_id"] as? String) == orderId
        }
        
        if filteredOrders.isEmpty {
            showEmptyState()
            return
        }
        
        var items: [MyOrderItem] = []
        var total: Double = 0.0
        
        for order in filteredOrders {
            let productName = order["Product_name"] as? String ?? order["product_name"] as? String ?? "Unknown Product"
            let priceString = order["price"] as? String ?? order["product_price"] as? String ?? "0"
            let quantityString = order["Product_qty"] as? String ?? order["quantity"] as? String ?? "1"
            let imagePath = order["img_path"] as? String ?? order["image_path"] as? String ?? order["image"] as? String ?? ""
            let status = order["status"] as? String ?? "1"
            let dateCreated = order["date_created"] as? String ?? order["created_at"] as? String ?? Date().description
            let paymentMethod = order["payment_method"] as? String ?? "Cash on Delivery"
            
            let price = Double(priceString) ?? 0.0
            let quantity = Int(quantityString) ?? 1
            
            let item = MyOrderItem(
                productName: productName,
                price: price,
                quantity: quantity,
                imagePath: imagePath,
                orderId: orderId,
                status: status,
                dateCreated: dateCreated,
                paymentMethod: paymentMethod
            )
            
            items.append(item)
            total += item.itemTotal
        }
        
        orderItems = items
        subtotal = total
        orderStatus = getStatusText(from: filteredOrders.first?["status"] as? String ?? "1")
        
        updateUI()
    }
    
    private func getStatusText(from statusCode: String) -> String {
        switch statusCode {
        case "2": return "Shipped"
        case "3": return "Delivered"
        case "4": return "Cancelled"
        default: return "Processing"
        }
    }
    
    private func getStatusColor(for status: String) -> UIColor {
        switch status.lowercased() {
        case "processing": return .systemBlue
        case "shipped": return .systemOrange
        case "delivered": return .systemGreen
        case "cancelled": return .systemRed
        default: return .systemGray
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        if dateString.count >= 10 {
            return String(dateString.prefix(10))
        }
        return dateString
    }
    
    private func updateUI() {
        // Update header
        orderIdLabel.text = "Order #\(orderId)"
        orderStatusLabel.text = "Status: \(orderStatus)"
        orderStatusLabel.textColor = getStatusColor(for: orderStatus)
        
        let dateString = orderItems.first?.dateCreated ?? "Unknown date"
        orderDateLabel.text = "Date: \(formatDate(dateString))"
        
        // Update bill summary
        subtotalValueLabel.text = "₹\(String(format: "%.2f", subtotal))"
        totalValueLabel.text = "₹\(String(format: "%.2f", subtotal + deliveryCharge))"
        
        // Show relevant views
        orderHeaderView.isHidden = false
        tableView.isHidden = false
        billSummaryView.isHidden = false
        emptyView.isHidden = true
        
        tableView.reloadData()
    }
    
    private func showEmptyState() {
        loadingIndicator.stopAnimating()
        orderHeaderView.isHidden = true
        tableView.isHidden = true
        billSummaryView.isHidden = true
        emptyView.isHidden = false
    }
}

// MARK: - TableView DataSource & Delegate
extension OrderDetailViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orderItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderItemCell", for: indexPath) as! OrderItemTableViewCell
        cell.configure(with: orderItems[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}

// MARK: - Custom Table View Cell
class OrderItemTableViewCell: UITableViewCell {
    
    private let containerView = UIView()
    private let productImageView = UIImageView()
    private let productNameLabel = UILabel()
    private let priceQuantityLabel = UILabel()
    private let totalPriceLabel = UILabel()
    
    private let primaryColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let secondaryColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 8
        containerView.layer.borderColor = secondaryColor.cgColor
        containerView.layer.borderWidth = 0.8
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        productImageView.contentMode = .scaleAspectFill
        productImageView.layer.cornerRadius = 8
        productImageView.clipsToBounds = true
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        
        productNameLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        productNameLabel.textColor = primaryColor
        productNameLabel.numberOfLines = 2
        productNameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        priceQuantityLabel.font = UIFont.systemFont(ofSize: 14)
        priceQuantityLabel.textColor = .gray
        priceQuantityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        totalPriceLabel.font = UIFont.boldSystemFont(ofSize: 16)
        totalPriceLabel.textColor = secondaryColor
        totalPriceLabel.textAlignment = .right
        totalPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(containerView)
        containerView.addSubview(productImageView)
        containerView.addSubview(productNameLabel)
        containerView.addSubview(priceQuantityLabel)
        containerView.addSubview(totalPriceLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            productImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 60),
            productImageView.heightAnchor.constraint(equalToConstant: 60),
            
            productNameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            productNameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            productNameLabel.trailingAnchor.constraint(equalTo: totalPriceLabel.leadingAnchor, constant: -8),
            
            priceQuantityLabel.topAnchor.constraint(equalTo: productNameLabel.bottomAnchor, constant: 4),
            priceQuantityLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            priceQuantityLabel.trailingAnchor.constraint(equalTo: totalPriceLabel.leadingAnchor, constant: -8),
            
            totalPriceLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            totalPriceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12)
        ])
    }
    
    func configure(with item: MyOrderItem) {
        productNameLabel.text = item.productName
        priceQuantityLabel.text = "₹\(String(format: "%.2f", item.price)) × \(item.quantity)"
        totalPriceLabel.text = "₹\(String(format: "%.2f", item.itemTotal))"
        
        if let url = URL(string: item.imagePath), !item.imagePath.isEmpty {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data {
                    DispatchQueue.main.async {
                        self?.productImageView.image = UIImage(data: data)
                    }
                }
            }.resume()
        } else {
            productImageView.image = UIImage(systemName: "photo")
            productImageView.tintColor = .gray
        }
    }
}
