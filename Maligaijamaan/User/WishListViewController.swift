////
////  WishListViewController.swift
////  Maligaijamaan
////
////  Created by mano on 27/05/25.
////

import UIKit

class WishlistViewController: UIViewController {
    
    // MARK: - Properties
    private var wishlistItems: [[String: Any]] = []
    private var isLoading = false
    private var isLoggedIn = false
    
    private let storage = UserDefaults.standard
    private var jwt: String?
    private var secretKey: String?
    
    // Color scheme
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let darkGreen = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
    private let goldColor = UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0)
    
    // MARK: - UI Components
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemGray6
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let emptyWishlistView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let loginMessageView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        checkLoginStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if isLoggedIn {
            fetchWishlistItemsAndUpdateUI()
        }
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemGray6
        
        // Navigation Bar
        title = "My Wishlist"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = primaryGreen
        
        // Setup Collection View
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(WishlistItemCell.self, forCellWithReuseIdentifier: "WishlistItemCell")
        
        // Add subviews
        view.addSubview(collectionView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyWishlistView)
        view.addSubview(loginMessageView)
        
        setupEmptyWishlistView()
        setupLoginMessageView()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Collection View
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Empty Wishlist View
            emptyWishlistView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyWishlistView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyWishlistView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyWishlistView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // Login Message View
            loginMessageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            loginMessageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loginMessageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loginMessageView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }
    
    private func setupEmptyWishlistView() {
        let icon = UIImageView(image: UIImage(systemName: "heart"))
        icon.tintColor = .systemGray4
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Your wishlist is empty"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = .darkGray
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = "Save items you love to your wishlist"
        subtitleLabel.font = UIFont.systemFont(ofSize: 16)
        subtitleLabel.textColor = .systemGray
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue Shopping", for: .normal)
        continueButton.setImage(UIImage(systemName: "bag"), for: .normal)
        continueButton.backgroundColor = darkGreen
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        continueButton.layer.cornerRadius = 30
        continueButton.addTarget(self, action: #selector(continueShopping), for: .touchUpInside)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        
        emptyWishlistView.addSubview(icon)
        emptyWishlistView.addSubview(titleLabel)
        emptyWishlistView.addSubview(subtitleLabel)
        emptyWishlistView.addSubview(continueButton)
        
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: emptyWishlistView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: emptyWishlistView.centerYAnchor, constant: -80),
            icon.widthAnchor.constraint(equalToConstant: 80),
            icon.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: emptyWishlistView.centerXAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: emptyWishlistView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: emptyWishlistView.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            subtitleLabel.centerXAnchor.constraint(equalTo: emptyWishlistView.centerXAnchor),
            subtitleLabel.leadingAnchor.constraint(equalTo: emptyWishlistView.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: emptyWishlistView.trailingAnchor, constant: -20),
            
            continueButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 32),
            continueButton.centerXAnchor.constraint(equalTo: emptyWishlistView.centerXAnchor),
            continueButton.widthAnchor.constraint(equalToConstant: 220),
            continueButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
    
    private func setupLoginMessageView() {
        let icon = UIImageView(image: UIImage(systemName: "heart"))
        icon.tintColor = .systemGray4
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Please login to view wishlist"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        titleLabel.textColor = .darkGray
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let loginButton = UIButton(type: .system)
        loginButton.setTitle("Login", for: .normal)
        loginButton.backgroundColor = darkGreen
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        loginButton.layer.cornerRadius = 30
        loginButton.addTarget(self, action: #selector(navigateToLogin), for: .touchUpInside)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        
        loginMessageView.addSubview(icon)
        loginMessageView.addSubview(titleLabel)
        loginMessageView.addSubview(loginButton)
        
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: loginMessageView.centerYAnchor, constant: -60),
            icon.widthAnchor.constraint(equalToConstant: 80),
            icon.heightAnchor.constraint(equalToConstant: 80),
            
            titleLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: loginMessageView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: loginMessageView.trailingAnchor, constant: -20),
            
            loginButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            loginButton.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            loginButton.widthAnchor.constraint(equalToConstant: 120),
            loginButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }
    
    // MARK: - Data Loading
    private func checkLoginStatus() {
        jwt = storage.string(forKey: "jwt")
        secretKey = storage.string(forKey: "key")
        isLoggedIn = jwt != nil && secretKey != nil
        updateUI()
    }
    
    // MARK: - Data Loading
//    private func checkLoginStatus() {
//        jwt = KeychainHelper.load(key: "jwt")
//        secretKey = KeychainHelper.load(key: "key")
//        isLoggedIn = jwt != nil && secretKey != nil
//        updateUI()
//    }
    
    private func fetchWishlistItemsAndUpdateUI() {
        isLoading = true
        updateUI()
        
        fetchWishlistItems { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let items):
                    self?.wishlistItems = items
                case .failure(let error):
                    print("Error fetching wishlist items: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to load wishlist items")
                }
                
                self?.updateUI()
                self?.collectionView.reloadData()
            }
        }
    }
    
    private func fetchWishlistItems(completion: @escaping (Result<[[String: Any]], Error>) -> Void) {
        guard let jwt = jwt, let secretKey = secretKey else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Authentication tokens not found"])))
            return
        }
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/wishlist.php?jwt=\(jwt)&secretkey=\(secretKey)") else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                return
            }
            
            do {
                if let wishlistItems = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                    completion(.success(wishlistItems))
                } else {
                    completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON format"])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    // MARK: - Actions
    @objc private func continueShopping() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func navigateToLogin() {
        let loginVC = LoginViewController()
        navigationController?.pushViewController(loginVC, animated: true)
    }
    
    private func removeFromWishlist(productId: String) {
        isLoading = true
        updateUI()
        
        // Remove from local state immediately
        wishlistItems.removeAll { $0["id"] as? String == productId }
        
        // API call to remove from server
        guard let jwt = jwt, let secretKey = secretKey,
              let url = URL(string: "https://cabnew.staging-rdegi.com/api/delete_wishlist.php") else {
            isLoading = false
            updateUI()
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "id=\(productId)&jwt=\(jwt)&secretkey=\(secretKey)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    // Revert local state
                    self?.fetchWishlistItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Error removing from wishlist: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    // Revert local state
                    self?.fetchWishlistItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Invalid response from server")
                    return
                }
                
                if responseData["status"] as? String == "success" {
                    self?.showAlert(title: "Success", message: "Product removed from wishlist!")
                    self?.collectionView.reloadData()
                    self?.updateUI()
                } else {
                    // Revert local state
                    self?.fetchWishlistItemsAndUpdateUI()
                    let message = responseData["message"] as? String ?? "Failed to remove from wishlist"
                    self?.showAlert(title: "Message", message: message)
                }
            }
        }.resume()
    }
    
    // MARK: - Helper Methods
    private func updateUI() {
        let hasItems = !wishlistItems.isEmpty
        
        // Show/hide views based on state
        collectionView.isHidden = !isLoggedIn || !hasItems || isLoading
        emptyWishlistView.isHidden = !isLoggedIn || hasItems || isLoading
        loginMessageView.isHidden = isLoggedIn
        
        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension WishlistViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return wishlistItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WishlistItemCell", for: indexPath) as! WishlistItemCell
        let item = wishlistItems[indexPath.item]
        
        cell.configure(with: item)
        
        cell.onRemove = { [weak self] productId in
            self?.removeFromWishlist(productId: productId)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 8
        let collectionViewSize = collectionView.frame.size.width - padding * 3
        let width = collectionViewSize / 2
        return CGSize(width: width, height: width * 1.4) // 0.7 aspect ratio
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = wishlistItems[indexPath.item]
        
        let productId = item["id"] as? String ?? ""
        let productName = item["Product_name"] as? String ?? ""
        let productPrice = Double(item["product_price"] as? String ?? "0.0") ?? 0.0
        let imageUrl = item["img_path"] as? String ?? ""
        let description = item["description"] as? String ?? "No description"
        
        let checkoutVC = CheckoutViewController(
            productId: productId,
            productName: productName,
            productPrice: productPrice,
            quantity: 1,
            imageUrl: imageUrl
        )
        navigationController?.pushViewController(checkoutVC, animated: true)
    }
}

// MARK: - Wishlist Item Cell
class WishlistItemCell: UICollectionViewCell {
    
    var onRemove: ((String) -> Void)?
    private var currentProductId: String = ""
    
    // MARK: - UI Components
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray6
        iv.layer.cornerRadius = 12
        iv.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let imageOverlayView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.03)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let removeButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        btn.tintColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
        btn.backgroundColor = .white
        btn.layer.cornerRadius = 16
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 4
        btn.layer.shadowOpacity = 0.15
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0)
        view.layer.cornerRadius = 4
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 8, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.text = "WISHLIST"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.numberOfLines = 2
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let currentPriceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = UIColor(red: 1.0, green: 0.76, blue: 0.03, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let originalPriceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let discountBadge: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
        view.layer.cornerRadius = 4
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let discountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 9, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let addToCartButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Add to Cart", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        btn.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.layer.cornerRadius = 8
        btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        
        containerView.addSubview(productImageView)
        productImageView.addSubview(imageOverlayView)
        containerView.addSubview(removeButton)
        containerView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)
        containerView.addSubview(nameLabel)
        containerView.addSubview(priceContainer)
        priceContainer.addSubview(currentPriceLabel)
        priceContainer.addSubview(originalPriceLabel)
        priceContainer.addSubview(discountBadge)
        discountBadge.addSubview(discountLabel)
        containerView.addSubview(addToCartButton)
        
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            
            // Product Image
            productImageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            productImageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            productImageView.heightAnchor.constraint(equalTo: containerView.widthAnchor, multiplier: 0.75),
            
            // Image Overlay
            imageOverlayView.topAnchor.constraint(equalTo: productImageView.topAnchor),
            imageOverlayView.leadingAnchor.constraint(equalTo: productImageView.leadingAnchor),
            imageOverlayView.trailingAnchor.constraint(equalTo: productImageView.trailingAnchor),
            imageOverlayView.bottomAnchor.constraint(equalTo: productImageView.bottomAnchor),
            
            // Remove Button
            removeButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            removeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            removeButton.widthAnchor.constraint(equalToConstant: 32),
            removeButton.heightAnchor.constraint(equalToConstant: 32),
            
            // Badge View
            badgeView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            badgeView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            badgeView.heightAnchor.constraint(equalToConstant: 16),
            
            // Badge Label
            badgeLabel.topAnchor.constraint(equalTo: badgeView.topAnchor, constant: 2),
            badgeLabel.leadingAnchor.constraint(equalTo: badgeView.leadingAnchor, constant: 6),
            badgeLabel.trailingAnchor.constraint(equalTo: badgeView.trailingAnchor, constant: -6),
            badgeLabel.bottomAnchor.constraint(equalTo: badgeView.bottomAnchor, constant: -2),
            
            // Name Label
            nameLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            // Price Container
            priceContainer.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            priceContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            priceContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            // Current Price
            currentPriceLabel.leadingAnchor.constraint(equalTo: priceContainer.leadingAnchor),
            currentPriceLabel.centerYAnchor.constraint(equalTo: priceContainer.centerYAnchor),
            
            // Original Price
            originalPriceLabel.leadingAnchor.constraint(equalTo: currentPriceLabel.trailingAnchor, constant: 6),
            originalPriceLabel.centerYAnchor.constraint(equalTo: priceContainer.centerYAnchor),
            
            // Discount Badge
            discountBadge.leadingAnchor.constraint(equalTo: originalPriceLabel.trailingAnchor, constant: 6),
            discountBadge.centerYAnchor.constraint(equalTo: priceContainer.centerYAnchor),
            discountBadge.heightAnchor.constraint(equalToConstant: 16),
            
            // Discount Label
            discountLabel.topAnchor.constraint(equalTo: discountBadge.topAnchor, constant: 2),
            discountLabel.leadingAnchor.constraint(equalTo: discountBadge.leadingAnchor, constant: 4),
            discountLabel.trailingAnchor.constraint(equalTo: discountBadge.trailingAnchor, constant: -4),
            discountLabel.bottomAnchor.constraint(equalTo: discountBadge.bottomAnchor, constant: -2),
            
            // Add to Cart Button
            addToCartButton.topAnchor.constraint(equalTo: priceContainer.bottomAnchor, constant: 12),
            addToCartButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            addToCartButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            addToCartButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
            addToCartButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupActions() {
        removeButton.addTarget(self, action: #selector(removeItem), for: .touchUpInside)
        addToCartButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
    }
    
    func configure(with item: [String: Any]) {
        currentProductId = item["id"] as? String ?? ""
        
        nameLabel.text = item["Product_name"] as? String ?? "Unnamed Product"
        
        let unitPrice = Double(item["product_price"] as? String ?? "0.0") ?? 0.0
        let originalUnitPrice = Double(item["original_price"] as? String ?? String(unitPrice)) ?? unitPrice
        
        currentPriceLabel.text = String(format: "₹%.0f", unitPrice)
        
        if originalUnitPrice > unitPrice {
            let attributedString = NSAttributedString(
                string: String(format: "₹%.0f", originalUnitPrice),
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            originalPriceLabel.attributedText = attributedString
            originalPriceLabel.isHidden = false
            
            // Calculate and show discount percentage
            let discountPercentage = Int(((originalUnitPrice - unitPrice) / originalUnitPrice) * 100)
            discountLabel.text = "\(discountPercentage)% OFF"
            discountBadge.isHidden = false
        } else {
            originalPriceLabel.isHidden = true
            discountBadge.isHidden = true
        }
        
        // Load image
        if let imageUrlString = item["img_path"] as? String,
           let imageUrl = URL(string: imageUrlString) {
            loadImage(from: imageUrl)
        } else {
            productImageView.image = UIImage(systemName: "photo")
            productImageView.tintColor = .gray
        }
    }
    
    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self?.productImageView.image = image
                }
            } else {
                DispatchQueue.main.async {
                    self?.productImageView.image = UIImage(systemName: "photo")
                    self?.productImageView.tintColor = .gray
                }
            }
        }.resume()
    }
    
    @objc private func removeItem() {
        onRemove?(currentProductId)
    }
    
    @objc private func addToCartTapped() {
        // You can add addToCart functionality here if needed
        print("Add to cart tapped for product: \(currentProductId)")
    }
}

