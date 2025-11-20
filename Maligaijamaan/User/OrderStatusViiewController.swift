//
//  OrderStatusViiewController.swift
//  Maligaijamaan
//
//  Created by mano on 12/06/25.
//

import UIKit

class OrderStatusViewController: UIViewController {
    
    // MARK: - Properties
    private var orderDetails: [String: Any] = [:]
    private var scrollView: UIScrollView!
    private var contentView: UIView!
    
    // MARK: - UI Components
    private let orderInfoCard = UIView()
    private let timelineContainer = UIView()
    private let deliveryInfoCard = UIView()
    private let supportCard = UIView()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Orders"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        loadOrderData()
        setupUI()
        setupConstraints()
        updateTimelineStatus()
    }
    
    // MARK: - Data Management
    private func loadOrderData() {
        // Load order data from UserDefaults
        if let savedOrderData = UserDefaults.standard.dictionary(forKey: "currentOrderDetails") {
            orderDetails = savedOrderData
        } else {
            // Default order data for testing
            orderDetails = [
                "order_id": "12345",
                "status": "2",
                "date_created": "2024-06-01T10:30:00Z",
                "payment_method": "Cash on Delivery"
            ]
        }
    }
    
    private func saveOrderData() {
        UserDefaults.standard.set(orderDetails, forKey: "currentOrderDetails")
    }
    
    // MARK: - Helper Methods
    private func getCurrentStatusIndex() -> Int {
        if let status = orderDetails["status"] as? String {
            return Int(status) ?? 1
        } else if let status = orderDetails["status"] as? Int {
            return status
        }
        return 1
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.string(from: date)
        }
        
        return String(dateString.prefix(10))
    }
    
    private func getEstimatedDeliveryDate() -> String {
        let status = getCurrentStatusIndex()
        guard status < 5 else { return "Delivered" }
        
        let orderDateString = orderDetails["date_created"] as? String ?? ""
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        
        guard let orderDate = formatter.date(from: orderDateString) else {
            return "Delivery date unavailable"
        }
        
        var daysToAdd = 7
        var description = "in 7 days"
        
        switch status {
        case 1:
            daysToAdd = 7
            description = "in 7 days"
        case 2:
            daysToAdd = 5
            description = "in 5 days"
        case 3:
            daysToAdd = 3
            description = "in 3 days"
        case 4:
            daysToAdd = 1
            description = "tomorrow"
        default:
            daysToAdd = 7
            description = "in 7 days"
        }
        
        let deliveryDate = Calendar.current.date(byAdding: .day, value: daysToAdd, to: orderDate)!
        formatter.dateFormat = "yyyy-MM-dd"
        return "\(formatter.string(from: deliveryDate)) (\(description))"
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
        
        // Navigation Bar
//        setupNavigationBar()
        
        // Scroll View
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Setup Cards
        setupOrderInfoCard()
        setupTimelineContainer()
        setupDeliveryInfoCard()
        setupSupportCard()
        
        // Add cards to content view
        [orderInfoCard, timelineContainer, deliveryInfoCard, supportCard].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }
    
    private func setupNavigationBar() {
        title = "Order Status"
        navigationController?.navigationBar.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: UIFont.boldSystemFont(ofSize: 20)
        ]
        navigationController?.navigationBar.barTintColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.isTranslucent = false
    }
    
    private func setupOrderInfoCard() {
        orderInfoCard.backgroundColor = .white
        orderInfoCard.layer.cornerRadius = 12
        orderInfoCard.layer.shadowColor = UIColor.black.cgColor
        orderInfoCard.layer.shadowOpacity = 0.05
        orderInfoCard.layer.shadowOffset = CGSize(width: 0, height: 5)
        orderInfoCard.layer.shadowRadius = 10
        
        let orderId = orderDetails["order_id"] as? String ?? "Unknown"
        let dateCreated = orderDetails["date_created"] as? String ?? "Unknown date"
        let paymentMethod = orderDetails["payment_method"] as? String ?? "Cash on Delivery"
        
        let orderIdLabel = UILabel()
        orderIdLabel.text = "Order #\(orderId)"
        orderIdLabel.font = UIFont.boldSystemFont(ofSize: 18)
        orderIdLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let dateLabel = UILabel()
        dateLabel.text = "Ordered on:"
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        dateLabel.textColor = UIColor.black.withAlphaComponent(0.54)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let dateValueLabel = UILabel()
        dateValueLabel.text = formatDate(dateCreated)
        dateValueLabel.font = UIFont.boldSystemFont(ofSize: 14)
        dateValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let paymentLabel = UILabel()
        paymentLabel.text = "Payment Method:"
        paymentLabel.font = UIFont.systemFont(ofSize: 14)
        paymentLabel.textColor = UIColor.black.withAlphaComponent(0.54)
        paymentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let paymentValueLabel = UILabel()
        paymentValueLabel.text = paymentMethod
        paymentValueLabel.font = UIFont.boldSystemFont(ofSize: 14)
        paymentValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [orderIdLabel, dateLabel, dateValueLabel, paymentLabel, paymentValueLabel].forEach {
            orderInfoCard.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            orderIdLabel.topAnchor.constraint(equalTo: orderInfoCard.topAnchor, constant: 16),
            orderIdLabel.leadingAnchor.constraint(equalTo: orderInfoCard.leadingAnchor, constant: 16),
            orderIdLabel.trailingAnchor.constraint(equalTo: orderInfoCard.trailingAnchor, constant: -16),
            
            dateLabel.topAnchor.constraint(equalTo: orderIdLabel.bottomAnchor, constant: 8),
            dateLabel.leadingAnchor.constraint(equalTo: orderInfoCard.leadingAnchor, constant: 16),
            
            dateValueLabel.centerYAnchor.constraint(equalTo: dateLabel.centerYAnchor),
            dateValueLabel.trailingAnchor.constraint(equalTo: orderInfoCard.trailingAnchor, constant: -16),
            
            paymentLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 4),
            paymentLabel.leadingAnchor.constraint(equalTo: orderInfoCard.leadingAnchor, constant: 16),
            paymentLabel.bottomAnchor.constraint(equalTo: orderInfoCard.bottomAnchor, constant: -16),
            
            paymentValueLabel.centerYAnchor.constraint(equalTo: paymentLabel.centerYAnchor),
            paymentValueLabel.trailingAnchor.constraint(equalTo: orderInfoCard.trailingAnchor, constant: -16)
        ])
    }
    
    private func setupTimelineContainer() {
        let titleLabel = UILabel()
        titleLabel.text = "Order Status"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        timelineContainer.addSubview(titleLabel)
        
        let timelineView = createTimelineView()
        timelineView.translatesAutoresizingMaskIntoConstraints = false
        timelineContainer.addSubview(timelineView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: timelineContainer.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: timelineContainer.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: timelineContainer.trailingAnchor),
            
            timelineView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            timelineView.leadingAnchor.constraint(equalTo: timelineContainer.leadingAnchor),
            timelineView.trailingAnchor.constraint(equalTo: timelineContainer.trailingAnchor),
            timelineView.bottomAnchor.constraint(equalTo: timelineContainer.bottomAnchor)
        ])
    }
    
    private func createTimelineView() -> UIView {
        let container = UIView()
        
        let statuses = [
            ("Order Placed", "Your order has been received", "📄"),
            ("Processing", "Your order is being processed", "📦"),
            ("Packed", "Your order has been packed", "📦"),
            ("Shipped", "Your order is on the way", "🚚"),
            ("Delivered", "Your order has been delivered", "✅")
        ]
        
        var previousView: UIView?
        
        for (index, status) in statuses.enumerated() {
            let timelineItem = createTimelineItem(
                title: status.0,
                subtitle: status.1,
                emoji: status.2,
                isActive: getCurrentStatusIndex() > index,
                isFirst: index == 0,
                isLast: index == statuses.count - 1
            )
            
            container.addSubview(timelineItem)
            
            NSLayoutConstraint.activate([
                timelineItem.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                timelineItem.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                timelineItem.heightAnchor.constraint(equalToConstant: 80)
            ])
            
            if let previous = previousView {
                timelineItem.topAnchor.constraint(equalTo: previous.bottomAnchor).isActive = true
            } else {
                timelineItem.topAnchor.constraint(equalTo: container.topAnchor).isActive = true
            }
            
            if index == statuses.count - 1 {
                timelineItem.bottomAnchor.constraint(equalTo: container.bottomAnchor).isActive = true
            }
            
            previousView = timelineItem
        }
        
        return container
    }
    
    private func createTimelineItem(title: String, subtitle: String, emoji: String, isActive: Bool, isFirst: Bool, isLast: Bool) -> UIView {
        let container = UIView()
        
        // Circle indicator
        let circle = UIView()
        circle.backgroundColor = isActive ? UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0) : UIColor.lightGray
        circle.layer.cornerRadius = 15
        circle.translatesAutoresizingMaskIntoConstraints = false
        
        let emojiLabel = UILabel()
        emojiLabel.text = emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 12)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        circle.addSubview(emojiLabel)
        
        // Line (if not last)
        var line: UIView?
        if !isLast {
            line = UIView()
            line!.backgroundColor = isActive ? UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0) : UIColor.lightGray
            line!.translatesAutoresizingMaskIntoConstraints = false
        }
        
        // Text content
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = isActive ? UIFont.boldSystemFont(ofSize: 16) : UIFont.systemFont(ofSize: 16)
        titleLabel.textColor = isActive ? .black : .gray
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)
        subtitleLabel.textColor = .gray
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(circle)
        container.addSubview(titleLabel)
        container.addSubview(subtitleLabel)
        
        if let line = line {
            container.addSubview(line)
        }
        
        NSLayoutConstraint.activate([
            circle.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            circle.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            circle.widthAnchor.constraint(equalToConstant: 30),
            circle.heightAnchor.constraint(equalToConstant: 30),
            
            emojiLabel.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: circle.trailingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4)
        ])
        
        if let line = line {
            NSLayoutConstraint.activate([
                line.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
                line.topAnchor.constraint(equalTo: circle.bottomAnchor),
                line.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                line.widthAnchor.constraint(equalToConstant: 2)
            ])
        }
        
        return container
    }
    
    private func setupDeliveryInfoCard() {
        guard getCurrentStatusIndex() < 5 else {
            deliveryInfoCard.isHidden = true
            return
        }
        
        deliveryInfoCard.backgroundColor = .white
        deliveryInfoCard.layer.cornerRadius = 12
        deliveryInfoCard.layer.borderWidth = 1
        deliveryInfoCard.layer.borderColor = UIColor(red: 1.0, green: 0.88, blue: 0.51, alpha: 1.0).cgColor
        
        let iconLabel = UILabel()
        iconLabel.text = "⏰"
        iconLabel.font = UIFont.systemFont(ofSize: 28)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Estimated Delivery"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let dateLabel = UILabel()
        dateLabel.text = getEstimatedDeliveryDate()
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        dateLabel.textColor = UIColor.black.withAlphaComponent(0.54)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [iconLabel, titleLabel, dateLabel].forEach {
            deliveryInfoCard.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            iconLabel.leadingAnchor.constraint(equalTo: deliveryInfoCard.leadingAnchor, constant: 16),
            iconLabel.centerYAnchor.constraint(equalTo: deliveryInfoCard.centerYAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: deliveryInfoCard.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: deliveryInfoCard.topAnchor, constant: 16),
            
            dateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            dateLabel.bottomAnchor.constraint(equalTo: deliveryInfoCard.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupSupportCard() {
        supportCard.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        supportCard.layer.cornerRadius = 12
        
        let titleLabel = UILabel()
        titleLabel.text = "Need Help?"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let supportLabel = UILabel()
        supportLabel.text = "👨‍💼 Contact Customer Support"
        supportLabel.font = UIFont.systemFont(ofSize: 14)
        supportLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        supportLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let cancelButton = UIButton(type: .system)
        cancelButton.setTitle("Cancel Order", for: .normal)
        cancelButton.setTitleColor(.red, for: .normal)
        cancelButton.backgroundColor = .white
        cancelButton.layer.borderColor = UIColor.red.cgColor
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.cornerRadius = 8
        cancelButton.addTarget(self, action: #selector(cancelOrderTapped), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        
        [titleLabel, supportLabel, cancelButton].forEach {
            supportCard.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: supportCard.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: supportCard.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: supportCard.trailingAnchor, constant: -16),
            
            supportLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            supportLabel.leadingAnchor.constraint(equalTo: supportCard.leadingAnchor, constant: 16),
            supportLabel.trailingAnchor.constraint(equalTo: supportCard.trailingAnchor, constant: -16),
            
            cancelButton.topAnchor.constraint(equalTo: supportLabel.bottomAnchor, constant: 16),
            cancelButton.leadingAnchor.constraint(equalTo: supportCard.leadingAnchor, constant: 16),
            cancelButton.bottomAnchor.constraint(equalTo: supportCard.bottomAnchor, constant: -16),
            cancelButton.heightAnchor.constraint(equalToConstant: 44),
            cancelButton.widthAnchor.constraint(equalToConstant: 120)
        ])
        
        // Hide cancel button if delivered
        if getCurrentStatusIndex() >= 5 {
            cancelButton.isHidden = true
        }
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
            
            orderInfoCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            orderInfoCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            orderInfoCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            timelineContainer.topAnchor.constraint(equalTo: orderInfoCard.bottomAnchor, constant: 24),
            timelineContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            timelineContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            deliveryInfoCard.topAnchor.constraint(equalTo: timelineContainer.bottomAnchor, constant: 24),
            deliveryInfoCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            deliveryInfoCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            supportCard.topAnchor.constraint(equalTo: deliveryInfoCard.bottomAnchor, constant: 16),
            supportCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            supportCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            supportCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }
    
    private func updateTimelineStatus() {
        // This method can be called to refresh the UI when status changes
        // For now, it's mainly used during initial setup
        setupDeliveryInfoCard()
    }
    
    // MARK: - Actions
    @objc private func cancelOrderTapped() {
        let alert = UIAlertController(title: "Cancel Order", message: "Are you sure you want to cancel this order?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "No", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Yes, Cancel", style: .destructive) { [weak self] _ in
            self?.handleOrderCancellation()
        })
        
        present(alert, animated: true)
    }
    
    private func handleOrderCancellation() {
        // Update order status to cancelled
        orderDetails["status"] = "0" // 0 for cancelled
        saveOrderData()
        
        // Show confirmation
        let alert = UIAlertController(title: "Order Cancelled", message: "Order cancellation request submitted", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    // MARK: - Public Methods
    func updateOrder(with details: [String: Any]) {
        orderDetails = details
        saveOrderData()
        
        DispatchQueue.main.async {
            self.setupOrderInfoCard()
            self.setupDeliveryInfoCard()
            self.updateTimelineStatus()
        }
    }
}


