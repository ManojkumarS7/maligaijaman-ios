//
//  VendorDashboardViewController.swift
//  Maligaijamaan
//
//  Created by mano on 17/06/25.
//

import UIKit
import Security

// MARK: - Store Data Model
struct StoreData: Codable {
    let id: String
    let storeName: String
    let storeAddress: String
    let city: String
    let state: String
    let description: String
    let pincode: String
    let openingTime: String
    let closingTime: String
    let categories: String
    let status: String
    let name: String
    let phone: String
    let email: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, phone, email, description, categories, status, pincode
        case storeName = "store_name"
        case storeAddress = "store_address"
        case city, state
        case openingTime = "opening_time"
        case closingTime = "closing_time"
    }
}

// MARK: - Dashboard Card Model
struct DashboardCard {
    let title: String
    let icon: UIImage?
    let subtitle: String
    let color: UIColor
    let viewController: UIViewController.Type
}

// MARK: - Vendor Dashboard View Controller
class VendorDashboardViewController: UIViewController {
    
    // MARK: - Properties
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let lightGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 0.1)
    private let darkGreen = UIColor(red: 65/255, green: 119/255, blue: 27/255, alpha: 1.0)
    
    private var storeData: StoreData?
    private var isLoading = true
    private var errorMessage = ""
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let loadingView = UIView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let loadingLabel = UILabel()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchStoreData()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(white: 0.97, alpha: 1.0)
        
        // Setup navigation bar
        setupNavigationBar()
        
        // Setup loading view
        setupLoadingView()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.prefersLargeTitles = false
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = primaryGreen
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        
        // Logout button
        let logoutButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), style: .plain, target: self, action: #selector(showLogoutMenu))
        logoutButton.tintColor = .white
        navigationItem.rightBarButtonItem = logoutButton
    }
    
    private func setupLoadingView() {
        loadingView.backgroundColor = view.backgroundColor
        view.addSubview(loadingView)
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            loadingView.topAnchor.constraint(equalTo: view.topAnchor),
            loadingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        activityIndicator.color = primaryGreen
        loadingView.addSubview(activityIndicator)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        loadingLabel.text = "Loading dashboard..."
        loadingLabel.textColor = primaryGreen
        loadingLabel.font = .systemFont(ofSize: 16, weight: .medium)
        loadingView.addSubview(loadingLabel)
        loadingLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: loadingView.centerYAnchor),
            
            loadingLabel.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 16),
            loadingLabel.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor)
        ])
        
        activityIndicator.startAnimating()
    }
    
    private func setupScrollView() {
        scrollView.backgroundColor = .clear
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        contentView.backgroundColor = .clear
        scrollView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private func buildErrorView() {
        loadingView.removeFromSuperview()
        
        let errorContainer = UIView()
        errorContainer.backgroundColor = .clear
        view.addSubview(errorContainer)
        errorContainer.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            errorContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorContainer.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            errorContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
        
        let iconContainer = UIView()
        iconContainer.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
        iconContainer.layer.cornerRadius = 48
        errorContainer.addSubview(iconContainer)
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImage = UIImageView(image: UIImage(systemName: "exclamationmark.circle"))
        iconImage.tintColor = .systemRed
        iconImage.contentMode = .scaleAspectFit
        iconContainer.addSubview(iconImage)
        iconImage.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Oops! Something went wrong"
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = UIColor(white: 0.2, alpha: 1.0)
        titleLabel.textAlignment = .center
        errorContainer.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let messageLabel = UILabel()
        messageLabel.text = errorMessage
        messageLabel.font = .systemFont(ofSize: 16, weight: .regular)
        messageLabel.textColor = UIColor(white: 0.4, alpha: 1.0)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        errorContainer.addSubview(messageLabel)
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Try Again", for: .normal)
        retryButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        retryButton.backgroundColor = primaryGreen
        retryButton.setTitleColor(.white, for: .normal)
        retryButton.tintColor = .white
        retryButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        retryButton.layer.cornerRadius = 12
        retryButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 32, bottom: 16, right: 32)
        retryButton.addTarget(self, action: #selector(retryFetch), for: .touchUpInside)
        errorContainer.addSubview(retryButton)
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconContainer.topAnchor.constraint(equalTo: errorContainer.topAnchor),
            iconContainer.centerXAnchor.constraint(equalTo: errorContainer.centerXAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 96),
            iconContainer.heightAnchor.constraint(equalToConstant: 96),
            
            iconImage.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImage.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImage.widthAnchor.constraint(equalToConstant: 64),
            iconImage.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: errorContainer.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: errorContainer.trailingAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            messageLabel.leadingAnchor.constraint(equalTo: errorContainer.leadingAnchor, constant: 32),
            messageLabel.trailingAnchor.constraint(equalTo: errorContainer.trailingAnchor, constant: -32),
            
            retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 32),
            retryButton.centerXAnchor.constraint(equalTo: errorContainer.centerXAnchor),
            retryButton.bottomAnchor.constraint(equalTo: errorContainer.bottomAnchor)
        ])
    }
    
    private func buildApprovalPendingView() {
        loadingView.removeFromSuperview()
        title = "Store Status"
        
        setupScrollView()
        
        let cardView = UIView()
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 24
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        cardView.layer.shadowRadius = 8
        contentView.addSubview(cardView)
        cardView.translatesAutoresizingMaskIntoConstraints = false
        
        let cardContentStack = UIStackView()
        cardContentStack.axis = .vertical
        cardContentStack.spacing = 24
        cardContentStack.alignment = .center
        cardView.addSubview(cardContentStack)
        cardContentStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Icon
        let iconContainer = UIView()
        iconContainer.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.1)
        iconContainer.layer.cornerRadius = 42
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImage = UIImageView(image: UIImage(systemName: "clock.badge.exclamationmark"))
        iconImage.tintColor = .systemOrange
        iconImage.contentMode = .scaleAspectFit
        iconContainer.addSubview(iconImage)
        iconImage.translatesAutoresizingMaskIntoConstraints = false
        
        cardContentStack.addArrangedSubview(iconContainer)
        
        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 84),
            iconContainer.heightAnchor.constraint(equalToConstant: 84),
            iconImage.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImage.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImage.widthAnchor.constraint(equalToConstant: 64),
            iconImage.heightAnchor.constraint(equalToConstant: 64)
        ])
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = "Pending Approval"
        titleLabel.font = .systemFont(ofSize: 26, weight: .bold)
        titleLabel.textColor = primaryGreen
        titleLabel.textAlignment = .center
        cardContentStack.addArrangedSubview(titleLabel)
        
        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Your store is under review"
        subtitleLabel.font = .systemFont(ofSize: 16, weight: .regular)
        subtitleLabel.textColor = UIColor(white: 0.4, alpha: 1.0)
        subtitleLabel.textAlignment = .center
        cardContentStack.addArrangedSubview(subtitleLabel)
        
        // Store details
        if let store = storeData {
            let detailsContainer = buildStoreDetailsView(store: store)
            cardContentStack.addArrangedSubview(detailsContainer)
        }
        
        // Info box
        let infoBox = buildInfoBox()
        cardContentStack.addArrangedSubview(infoBox)
        
        // Check status button
        let checkButton = UIButton(type: .system)
        checkButton.setTitle("Check Status", for: .normal)
        checkButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        checkButton.backgroundColor = primaryGreen
        checkButton.setTitleColor(.white, for: .normal)
        checkButton.tintColor = .white
        checkButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        checkButton.layer.cornerRadius = 12
        checkButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 0, bottom: 16, right: 0)
        checkButton.addTarget(self, action: #selector(retryFetch), for: .touchUpInside)
        cardContentStack.addArrangedSubview(checkButton)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            
            cardContentStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 32),
            cardContentStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 32),
            cardContentStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -32),
            cardContentStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -32),
            
            checkButton.widthAnchor.constraint(equalTo: cardContentStack.widthAnchor)
        ])
    }
    
    private func buildStoreDetailsView(store: StoreData) -> UIView {
        let container = UIView()
        container.backgroundColor = lightGreen
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        container.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Store Details"
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = primaryGreen
        stack.addArrangedSubview(titleLabel)
        
        let details = [
            ("storefront", "Store Name", store.storeName),
            ("location.fill", "Address", store.storeAddress),
            ("building.2.fill", "City", store.city),
            ("map.fill", "State", store.state),
            ("mappin.circle.fill", "Pincode", store.pincode),
            ("clock", "Opening", store.openingTime),
            ("clock.fill", "Closing", store.closingTime)
        ]
        
        for detail in details {
            stack.addArrangedSubview(buildDetailRow(icon: detail.0, label: detail.1, value: detail.2))
        }
        
        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width - 112),
            
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
        ])
        
        return container
    }
    
    private func buildDetailRow(icon: String, label: String, value: String) -> UIView {
        let row = UIView()
        
        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = primaryGreen
        iconView.contentMode = .scaleAspectFit
        row.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        let labelStack = UIStackView()
        labelStack.axis = .vertical
        labelStack.spacing = 2
        
        let labelText = UILabel()
        labelText.text = label
        labelText.font = .systemFont(ofSize: 12, weight: .medium)
        labelText.textColor = UIColor(white: 0.4, alpha: 1.0)
        labelStack.addArrangedSubview(labelText)
        
        let valueText = UILabel()
        valueText.text = value
        valueText.font = .systemFont(ofSize: 15, weight: .semibold)
        valueText.textColor = UIColor(white: 0.2, alpha: 1.0)
        valueText.numberOfLines = 0
        labelStack.addArrangedSubview(valueText)
        
        row.addSubview(labelStack)
        labelStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: row.leadingAnchor),
            iconView.topAnchor.constraint(equalTo: row.topAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 18),
            iconView.heightAnchor.constraint(equalToConstant: 18),
            
            labelStack.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            labelStack.trailingAnchor.constraint(equalTo: row.trailingAnchor),
            labelStack.topAnchor.constraint(equalTo: row.topAnchor),
            labelStack.bottomAnchor.constraint(equalTo: row.bottomAnchor)
        ])
        
        return row
    }
    
    private func buildInfoBox() -> UIView {
        let box = UIView()
        box.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        box.layer.cornerRadius = 12
        box.layer.borderWidth = 1
        box.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.2).cgColor
        box.translatesAutoresizingMaskIntoConstraints = false
        
        let icon = UIImageView(image: UIImage(systemName: "info.circle"))
        icon.tintColor = .systemBlue
        icon.contentMode = .scaleAspectFit
        box.addSubview(icon)
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = "Our team is reviewing your details. You'll be notified once approved."
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor.systemBlue.withAlphaComponent(0.9)
        label.numberOfLines = 0
        box.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            box.widthAnchor.constraint(equalToConstant: UIScreen.main.bounds.width - 112),
            
            icon.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 16),
            icon.topAnchor.constraint(equalTo: box.topAnchor, constant: 16),
            icon.widthAnchor.constraint(equalToConstant: 20),
            icon.heightAnchor.constraint(equalToConstant: 20),
            
            label.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 12),
            label.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -16),
            label.topAnchor.constraint(equalTo: box.topAnchor, constant: 16),
            label.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -16)
        ])
        
        return box
    }
    
    private func buildDashboardView() {
        loadingView.removeFromSuperview()
        
        guard let store = storeData else { return }
        title = "Welcome, \(store.name)"
        
        setupScrollView()
        
        // Header section
        let headerLabel = UILabel()
        headerLabel.text = "Manage Your Store"
        headerLabel.font = .systemFont(ofSize: 22, weight: .bold)
        headerLabel.textColor = UIColor(white: 0.2, alpha: 1.0)
        contentView.addSubview(headerLabel)
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subheaderLabel = UILabel()
        subheaderLabel.text = "Quick access to all your store operations"
        subheaderLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subheaderLabel.textColor = UIColor(white: 0.4, alpha: 1.0)
        contentView.addSubview(subheaderLabel)
        subheaderLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Grid container
        let gridContainer = UIView()
        contentView.addSubview(gridContainer)
        gridContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Dashboard cards
        let cards = [
            DashboardCard(title: "Products", icon: UIImage(systemName: "shippingbox.fill"), subtitle: "Manage inventory", color: UIColor(red: 33/255, green: 150/255, blue: 243/255, alpha: 1.0), viewController: VendorProductListViewController.self),
            DashboardCard(title: "Orders", icon: UIImage(systemName: "bag.fill"), subtitle: "View & fulfill", color: UIColor(red: 76/255, green: 175/255, blue: 80/255, alpha: 1.0), viewController: VendorOrdersViewController.self),
            DashboardCard(title: "Insights", icon: UIImage(systemName: "chart.line.uptrend.xyaxis"), subtitle: "Track performance", color: UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1.0), viewController: SalesInsightsViewController.self),
            DashboardCard(title: "Profile", icon: UIImage(systemName: "person.fill"), subtitle: "Account settings", color: UIColor(red: 156/255, green: 39/255, blue: 176/255, alpha: 1.0), viewController: VendorProfileViewController.self)
        ]
        
        let cardWidth = (UIScreen.main.bounds.width - 56) / 2
        var previousCard: UIView?
        var previousRowCard: UIView?
        
        for (index, card) in cards.enumerated() {
            let cardView = buildDashboardCard(card: card, index: index)
            gridContainer.addSubview(cardView)
            
            NSLayoutConstraint.activate([
                cardView.widthAnchor.constraint(equalToConstant: cardWidth),
                cardView.heightAnchor.constraint(equalToConstant: cardWidth * 1.05)
            ])
            
            if index % 2 == 0 {
                // Left column
                cardView.leadingAnchor.constraint(equalTo: gridContainer.leadingAnchor).isActive = true
                
                if let prev = previousRowCard {
                    cardView.topAnchor.constraint(equalTo: prev.bottomAnchor, constant: 16).isActive = true
                } else {
                    cardView.topAnchor.constraint(equalTo: gridContainer.topAnchor).isActive = true
                }
                previousRowCard = cardView
            } else {
                // Right column
                cardView.trailingAnchor.constraint(equalTo: gridContainer.trailingAnchor).isActive = true
                
                if let prev = previousCard {
                    cardView.topAnchor.constraint(equalTo: prev.topAnchor).isActive = true
                }
            }
            
            previousCard = cardView
            
            if index == cards.count - 1 {
                if index % 2 == 0 {
                    cardView.bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor).isActive = true
                } else {
                    previousRowCard?.bottomAnchor.constraint(equalTo: gridContainer.bottomAnchor).isActive = true
                }
            }
        }
        
        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            subheaderLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            subheaderLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            subheaderLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            gridContainer.topAnchor.constraint(equalTo: subheaderLabel.bottomAnchor, constant: 20),
            gridContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            gridContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            gridContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func buildDashboardCard(card: DashboardCard, index: Int) -> UIView {
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 20
        container.layer.shadowColor = card.color.withAlphaComponent(0.2).cgColor
        container.layer.shadowOpacity = 1
        container.layer.shadowOffset = CGSize(width: 0, height: 6)
        container.layer.shadowRadius = 12
        container.layer.borderWidth = 1
        container.layer.borderColor = card.color.withAlphaComponent(0.2).cgColor
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:)))
        container.addGestureRecognizer(tapGesture)
        container.tag = index
        
        let contentStack = UIStackView()
        contentStack.axis = .vertical
        contentStack.alignment = .center
        contentStack.spacing = 8
        container.addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Icon container
        let iconContainer = UIView()
        iconContainer.layer.cornerRadius = 30
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [card.color.withAlphaComponent(0.8).cgColor, card.color.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        gradientLayer.cornerRadius = 30
        iconContainer.layer.insertSublayer(gradientLayer, at: 0)
        
        let iconView = UIImageView(image: card.icon)
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconContainer.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        contentStack.addArrangedSubview(iconContainer)
        
        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 60),
            iconContainer.heightAnchor.constraint(equalToConstant: 60),
            iconView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 36),
            iconView.heightAnchor.constraint(equalToConstant: 36)
        ])
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = card.title
        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(white: 0.2, alpha: 1.0)
        titleLabel.textAlignment = .center
        contentStack.addArrangedSubview(titleLabel)
        
        // Subtitle
        let subtitleLabel = UILabel()
        subtitleLabel.text = card.subtitle
        subtitleLabel.font = .systemFont(ofSize: 12, weight: .regular)
        subtitleLabel.textColor = UIColor(white: 0.4, alpha: 1.0)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        contentStack.addArrangedSubview(subtitleLabel)
        
        // Action badge
        let badgeContainer = UIView()
        badgeContainer.backgroundColor = card.color.withAlphaComponent(0.1)
        badgeContainer.layer.cornerRadius = 12
        badgeContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let badgeStack = UIStackView()
        badgeStack.axis = .horizontal
        badgeStack.spacing = 4
        badgeStack.alignment = .center
        badgeContainer.addSubview(badgeStack)
        badgeStack.translatesAutoresizingMaskIntoConstraints = false
        
        let badgeLabel = UILabel()
        badgeLabel.text = "Open"
        badgeLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        badgeLabel.textColor = card.color
        badgeStack.addArrangedSubview(badgeLabel)
        
        let badgeIcon = UIImageView(image: UIImage(systemName: "arrow.right"))
        badgeIcon.tintColor = card.color
        badgeIcon.contentMode = .scaleAspectFit
        badgeIcon.translatesAutoresizingMaskIntoConstraints = false
        badgeStack.addArrangedSubview(badgeIcon)
        
        contentStack.addArrangedSubview(badgeContainer)
        
        NSLayoutConstraint.activate([
            badgeIcon.widthAnchor.constraint(equalToConstant: 14),
            badgeIcon.heightAnchor.constraint(equalToConstant: 14),
            
            badgeStack.topAnchor.constraint(equalTo: badgeContainer.topAnchor, constant: 4),
            badgeStack.leadingAnchor.constraint(equalTo: badgeContainer.leadingAnchor, constant: 12),
            badgeStack.trailingAnchor.constraint(equalTo: badgeContainer.trailingAnchor, constant: -12),
            badgeStack.bottomAnchor.constraint(equalTo: badgeContainer.bottomAnchor, constant: -4),
            
            contentStack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            contentStack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            contentStack.leadingAnchor.constraint(greaterThanOrEqualTo: container.leadingAnchor, constant: 12),
            contentStack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -12)
        ])
        
        // Animation
        container.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        container.alpha = 0
        
        UIView.animate(withDuration: 0.5, delay: Double(index) * 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            container.transform = .identity
            container.alpha = 1
        }
        
        return container
    }
    
    // MARK: - Actions
    @objc private func cardTapped(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view else { return }
        
        // Animation feedback
        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                view.transform = .identity
            }
        }
        
        // Navigate based on tag
        let cards = [
            VendorProductListViewController.self,
            VendorOrdersViewController.self,
            SalesInsightsViewController.self,
            VendorProfileViewController.self
        ]
        
        if view.tag < cards.count {
            let vc = cards[view.tag].init()
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @objc private func showLogoutMenu() {
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        let logoutAction = UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            self?.showLogoutConfirmation()
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alert.addAction(logoutAction)
        alert.addAction(cancelAction)
        
        if let popover = alert.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    private func showLogoutConfirmation() {
        let alert = UIAlertController(title: "Logout", message: "Are you sure you want to logout?", preferredStyle: .alert)
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        let logoutAction = UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            self?.performLogout()
        }
        
        alert.addAction(cancelAction)
        alert.addAction(logoutAction)
        
        present(alert, animated: true)
    }
    
    private func performLogout() {
        // Clear UserDefaults
        UserDefaults.standard.removeObject(forKey: "jwt")
        UserDefaults.standard.removeObject(forKey: "key")
        
        // Navigate to login
        let loginVC = LoginViewController()
        let navController = UINavigationController(rootViewController: loginVC)
        navController.modalPresentationStyle = .fullScreen
        
        if let window = view.window {
            window.rootViewController = navController
            window.makeKeyAndVisible()
        }
    }
    
    @objc private func retryFetch() {
        isLoading = true
        errorMessage = ""
        
        // Remove all subviews except loading
        view.subviews.forEach { $0.removeFromSuperview() }
        setupLoadingView()
        
        fetchStoreData()
    }
    
    // MARK: - Network
    private func fetchStoreData() {
        guard let jwt = UserDefaults.standard.string(forKey: "jwt"),
              let secretKey = UserDefaults.standard.string(forKey: "key") else {
            errorMessage = "Authentication tokens not found"
            isLoading = false
            buildErrorView()
            return
        }
        
        let urlString = "\(AppConfig.baseURL)api/store_list.php?jwt=\(jwt)&secretkey=\(secretKey)"
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL"
            isLoading = false
            buildErrorView()
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = "Error fetching store data: \(error.localizedDescription)"
                    self.isLoading = false
                    self.buildErrorView()
                    return
                }
                
                guard let data = data else {
                    self.errorMessage = "No data received"
                    self.isLoading = false
                    self.buildErrorView()
                    return
                }
                
                do {
                    let stores = try JSONDecoder().decode([StoreData].self, from: data)
                    
                    if let store = stores.first {
                        self.storeData = store
                        self.isLoading = false
                        
                        if store.status == "0" {
                            self.buildApprovalPendingView()
                        } else {
                            self.buildDashboardView()
                        }
                    } else {
                        self.errorMessage = "No store data found"
                        self.isLoading = false
                        self.buildErrorView()
                    }
                } catch {
                    self.errorMessage = "Failed to decode store data: \(error.localizedDescription)"
                    self.isLoading = false
                    self.buildErrorView()
                }
            }
        }.resume()
    }
}

// MARK: - UserDefaults Helper Extension
extension UserDefaults {
    // Save string value
    func save(key: String, value: String) {
        set(value, forKey: key)
    }
    
    // Read string value
    func read(key: String) -> String? {
        return string(forKey: key)
    }
    
    // Delete value
    func delete(key: String) {
        removeObject(forKey: key)
    }
}



class SalesInsightsViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Insights"
        
        let label = UILabel()
        label.text = "Sales Insights Screen"
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        view.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

