//
//  AdminDashboardViewController.swift
//  Maligaijamaan
//
//  Created by mano on 12/06/25.
//

//
//  AdminDashboardViewController.swift
//  Maligaijamaan
//
//  Created by Admin Dashboard
//

//
//  AdminDashboardViewController.swift
//  Maligaijamaan
//
//  Created by Admin Dashboard
//

import UIKit

// MARK: - Dashboard Card Model
struct AdminDashboardCard {
    let title: String
    let icon: UIImage?
    let subtitle: String
    let color: UIColor
    let viewController: UIViewController.Type?
}

// MARK: - Admin Dashboard View Controller
class AdminDashboardViewController: UIViewController {
    
    // MARK: - Properties
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let lightGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 0.1)
    private let darkGreen = UIColor(red: 65/255, green: 119/255, blue: 27/255, alpha: 1.0)
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        buildDashboardView()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(white: 0.97, alpha: 1.0)
        
        // Setup navigation bar
        setupNavigationBar()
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
    
    private func buildDashboardView() {
        title = "Admin Dashboard"
        
        setupScrollView()
        
        // Header section
        let headerLabel = UILabel()
        headerLabel.text = "Manage Your Platform"
        headerLabel.font = .systemFont(ofSize: 22, weight: .bold)
        headerLabel.textColor = UIColor(white: 0.2, alpha: 1.0)
        contentView.addSubview(headerLabel)
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subheaderLabel = UILabel()
        subheaderLabel.text = "Quick access to all administrative operations"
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
            AdminDashboardCard(
                title: "Users",
                icon: UIImage(systemName: "person.2.fill"),
                subtitle: "Manage users",
                color: UIColor(red: 33/255, green: 150/255, blue: 243/255, alpha: 1.0),
                viewController: nil
            ),
            AdminDashboardCard(
                title: "Products",
                icon: UIImage(systemName: "shippingbox.fill"),
                subtitle: "Product catalog",
                color: UIColor(red: 76/255, green: 175/255, blue: 80/255, alpha: 1.0),
                viewController: nil
            ),
            AdminDashboardCard(
                title: "Category",
                icon: UIImage(systemName: "square.grid.2x2.fill"),
                subtitle: "Manage categories",
                color: UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1.0),
                viewController: nil
            ),
            AdminDashboardCard(
                title: "Subcategory",
                icon: UIImage(systemName: "square.stack.3d.up.fill"),
                subtitle: "Subcategory list",
                color: UIColor(red: 156/255, green: 39/255, blue: 176/255, alpha: 1.0),
                viewController: nil
            ),
            AdminDashboardCard(
                title: "Vendors",
                icon: UIImage(systemName: "building.2.fill"),
                subtitle: "Vendor management",
                color: UIColor(red: 233/255, green: 30/255, blue: 99/255, alpha: 1.0),
                viewController: nil
            ),
            AdminDashboardCard(
                title: "Offers",
                icon: UIImage(systemName: "tag.fill"),
                subtitle: "Promotions & deals",
                color: UIColor(red: 0/255, green: 150/255, blue: 136/255, alpha: 1.0),
                viewController: nil
            )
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
    
    private func buildDashboardCard(card: AdminDashboardCard, index: Int) -> UIView {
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
        
        // Navigate based on card index
        switch view.tag {
        case 0:
            navigateToUsers()
        case 1:
            navigateToProducts()
        case 2:
            navigateToCategory()
        case 3:
            navigateToSubcategory()
        case 4:
            navigateToVendors()
//        case 5:
////            navigateToOffers()
        default:
            break
        }
    }
    
    // MARK: - Navigation Methods
    private func navigateToUsers() {
        let vc = AdminUsersViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func navigateToProducts() {
        let vc = AdminProductListViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func navigateToCategory() {
        let vc = AdminCategoryListViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func navigateToSubcategory() {
        let vc = AdminSubCategoryListViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    private func navigateToVendors() {
        let vc = VendorApprovalViewController()
        navigationController?.pushViewController(vc, animated: true)
    }
    
//    private func navigateToOffers() {
//        let vc = OffersViewController()
//        navigationController?.pushViewController(vc, animated: true)
//    }
    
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
        // TODO: Replace with your actual login view controller
        // let loginVC = LoginViewController()
        // let navController = UINavigationController(rootViewController: loginVC)
        // navController.modalPresentationStyle = .fullScreen
        //
        // if let window = view.window {
        //     window.rootViewController = navController
        //     window.makeKeyAndVisible()
        // }
        
        print("Logout performed")
    }
}

// MARK: - Placeholder View Controllers
