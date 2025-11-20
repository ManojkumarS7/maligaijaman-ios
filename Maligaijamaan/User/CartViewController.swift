
import UIKit

class CartViewController: UIViewController {
    
    // MARK: - Properties
    private var quantities: [String: Int] = [:]
    private var prices: [String: Double] = [:]
    private var currentCartItems: [[String: Any]] = []
    private var isLoading = false
    private var isUpdatingQuantity = false
    private var isLoggedIn = false
    
    private var basePrices: [String: Double] = [:]
    
    private let storage = UserDefaults.standard
    private var jwt: String?
    private var secretKey: String?
    
//    private var scrollBehavior: TabBarScrollBehavior?
      private var lastContentOffset: CGFloat = 0
      
      // Add this property to enable/disable hiding
      var shouldHideTabBarOnScroll: Bool = true
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .systemGray6
        tv.separatorStyle = .none
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let emptyCartView: UIView = {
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
    
    private let checkoutView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: -2)
        view.layer.shadowRadius = 8
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        checkLoginStatus()
//        setupScrollBehavior()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        showTabBar()
        if isLoggedIn {
            fetchCartItemsAndUpdateUI()
        }
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemGray6
        
        // Navigation Bar
        title = "Shopping Cart"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        // Setup TableView
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(CartItemCell.self, forCellReuseIdentifier: "CartItemCell")
        
        // Add subviews
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyCartView)
        view.addSubview(loginMessageView)
        view.addSubview(checkoutView)
        
        setupEmptyCartView()
        setupLoginMessageView()
        setupCheckoutView()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Table View
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: checkoutView.topAnchor),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Empty Cart View
            emptyCartView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyCartView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyCartView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyCartView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // Login Message View
            loginMessageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            loginMessageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loginMessageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loginMessageView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // Checkout View
            checkoutView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            checkoutView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            checkoutView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
    
//    private func setupScrollBehavior() {
//         if let tabBarController = tabBarController as? MainTabBarController {
//             scrollBehavior = TabBarScrollBehavior(tabBarController: tabBarController)
//         }
//     }
     
     private func showTabBar() {
         (tabBarController as? MainTabBarController)?.setTabBarHidden(false, animated: true)
     }
     
     private func hideTabBar() {
         (tabBarController as? MainTabBarController)?.setTabBarHidden(true, animated: true)
     }
    
    private func setupEmptyCartView() {
        let icon = UIImageView(image: UIImage(systemName: "cart"))
        icon.tintColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "No products"
        titleLabel.font = UIFont.systemFont(ofSize: 18)
        titleLabel.textColor = .gray
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let continueButton = UIButton(type: .system)
        continueButton.setTitle("Continue Shopping", for: .normal)
        continueButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        continueButton.setTitleColor(.white, for: .normal)
        continueButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        continueButton.layer.cornerRadius = 8
        continueButton.addTarget(self, action: #selector(continueShopping), for: .touchUpInside)
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        
        emptyCartView.addSubview(icon)
        emptyCartView.addSubview(titleLabel)
        emptyCartView.addSubview(continueButton)
        
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: emptyCartView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: emptyCartView.centerYAnchor, constant: -60),
            icon.widthAnchor.constraint(equalToConstant: 64),
            icon.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: emptyCartView.centerXAnchor),
            
            continueButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            continueButton.centerXAnchor.constraint(equalTo: emptyCartView.centerXAnchor),
            continueButton.widthAnchor.constraint(equalToConstant: 200),
            continueButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
    
    private func setupLoginMessageView() {
        let icon = UIImageView(image: UIImage(systemName: "person.crop.circle"))
        icon.tintColor = .gray
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = "Please login to view cart"
        titleLabel.font = UIFont.systemFont(ofSize: 18)
        titleLabel.textColor = .gray
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let loginButton = UIButton(type: .system)
        loginButton.setTitle("Login", for: .normal)
        loginButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.layer.cornerRadius = 8
        loginButton.addTarget(self, action: #selector(navigateToLogin), for: .touchUpInside)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        
        loginMessageView.addSubview(icon)
        loginMessageView.addSubview(titleLabel)
        loginMessageView.addSubview(loginButton)
        
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: loginMessageView.centerYAnchor, constant: -60),
            icon.widthAnchor.constraint(equalToConstant: 64),
            icon.heightAnchor.constraint(equalToConstant: 64),
            
            titleLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            
            loginButton.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            loginButton.centerXAnchor.constraint(equalTo: loginMessageView.centerXAnchor),
            loginButton.widthAnchor.constraint(equalToConstant: 120),
            loginButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }
    
    private func setupCheckoutView() {
        let itemsLabel = UILabel()
        itemsLabel.text = "Items in cart"
        itemsLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        itemsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let itemsCountLabel = UILabel()
        itemsCountLabel.text = "0"
        itemsCountLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        itemsCountLabel.tag = 100  // Tag for items count
        itemsCountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let totalLabel = UILabel()
        totalLabel.text = "Total:"
        totalLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        totalLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let totalAmountLabel = UILabel()
        totalAmountLabel.text = "₹0.00"
        totalAmountLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        totalAmountLabel.textColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        totalAmountLabel.tag = 101  // Tag for total amount
        totalAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let checkoutButton = UIButton(type: .system)
        checkoutButton.setTitle("Proceed to Checkout", for: .normal)
        checkoutButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        checkoutButton.setTitleColor(.white, for: .normal)
        checkoutButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        checkoutButton.layer.cornerRadius = 10
        checkoutButton.tag = 102  // Tag for checkout button
        checkoutButton.addTarget(self, action: #selector(proceedToCheckout), for: .touchUpInside)
        checkoutButton.translatesAutoresizingMaskIntoConstraints = false
        
        checkoutView.addSubview(itemsLabel)
        checkoutView.addSubview(itemsCountLabel)
        checkoutView.addSubview(totalLabel)
        checkoutView.addSubview(totalAmountLabel)
        checkoutView.addSubview(checkoutButton)
        
        NSLayoutConstraint.activate([
            itemsLabel.topAnchor.constraint(equalTo: checkoutView.topAnchor, constant: 16),
            itemsLabel.leadingAnchor.constraint(equalTo: checkoutView.leadingAnchor, constant: 16),
            
            itemsCountLabel.topAnchor.constraint(equalTo: checkoutView.topAnchor, constant: 16),
            itemsCountLabel.trailingAnchor.constraint(equalTo: checkoutView.trailingAnchor, constant: -16),
            
            totalLabel.topAnchor.constraint(equalTo: itemsLabel.bottomAnchor, constant: 8),
            totalLabel.leadingAnchor.constraint(equalTo: checkoutView.leadingAnchor, constant: 16),
            
            totalAmountLabel.topAnchor.constraint(equalTo: itemsCountLabel.bottomAnchor, constant: 8),
            totalAmountLabel.trailingAnchor.constraint(equalTo: checkoutView.trailingAnchor, constant: -16),
            
            checkoutButton.topAnchor.constraint(equalTo: totalLabel.bottomAnchor, constant: 16),
            checkoutButton.leadingAnchor.constraint(equalTo: checkoutView.leadingAnchor, constant: 16),
            checkoutButton.trailingAnchor.constraint(equalTo: checkoutView.trailingAnchor, constant: -16),
            checkoutButton.bottomAnchor.constraint(equalTo: checkoutView.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            checkoutButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
//    // MARK: - Data Loading
    private func checkLoginStatus() {
        jwt = storage.string(forKey: "jwt")
        secretKey = storage.string(forKey: "key")
        isLoggedIn = jwt != nil && secretKey != nil
        updateUI()
    }
    // MARK: - Data Loading

    private func fetchCartItemsAndUpdateUI() {
        isLoading = true
        updateUI()
        
        fetchCartItems { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let items):
                    self?.currentCartItems = items
                case .failure(let error):
                    print("Error fetching cart items: \(error)")
                    self?.showAlert(title: "Error", message: "Failed to load cart items")
                }
                
                self?.updateUI()
                self?.tableView.reloadData()
            }
        }
    }
    
    private func fetchCartItems(completion: @escaping (Result<[[String: Any]], Error>) -> Void) {
        guard let jwt = jwt, let secretKey = secretKey else {
            completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Authentication tokens not found"])))
            return
        }
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/cart.php?jwt=\(jwt)&secretkey=\(secretKey)") else {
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
                if let cartItems = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                    // Initialize quantities and prices
                    for item in cartItems {
                        if let productId = item["id"] as? String {
                            let quantity = Int(item["Product_qty"] as? String ?? "1") ?? 1
                            let basePrice = Double(item["product_price"] as? String ?? "0.0") ?? 0.0
                            
                            self.quantities[productId] = quantity
                            self.basePrices[productId] = basePrice  // Store base price
                            self.prices[productId] = basePrice * Double(quantity)  // Calculate total
                        }
                    }
                    completion(.success(cartItems))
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
        // Navigate to login screen
        let loginVC = LoginViewController()
        navigationController?.pushViewController(loginVC, animated: true)
    }
    
    @objc private func proceedToCheckout() {
        let total = calculateTotal()
        guard total > 0 else { return }
        
        // Store checkout data
        storeCheckoutData()
        
        // Navigate to address screen
        let addressVC = AddressViewViewController()
        navigationController?.pushViewController(addressVC, animated: true)
    }
    
    private func storeCheckoutData() {
        var productsData: [[String: String]] = []
        
        for item in currentCartItems {
            if let productId = item["id"] as? String {
                let currentPrice = prices[productId] ?? (Double(item["product_price"] as? String ?? "0.0") ?? 0.0)
                
                let productData: [String: String] = [
                    "id": productId,
                    "name": item["Product_name"] as? String ?? "",
                    "price": String(currentPrice),
                    "image_url": item["img_path"] as? String ?? "",
                    "quantity": String(quantities[productId] ?? 1)
                ]
                
                productsData.append(productData)
            }
        }
        
        // Store in UserDefaults
        if let encodedData = try? JSONSerialization.data(withJSONObject: productsData, options: []) {
            storage.set(encodedData, forKey: "checkout_products")
        }
        
        storage.set(calculateTotal(), forKey: "checkout_total")
        storage.set(2, forKey: "button_id") // Cart button ID
    }
    
    // MARK: - Cart Operations
    private func removeFromCart(productId: String) {
        isLoading = true
        updateUI()
        
        // Remove from local state immediately
        currentCartItems.removeAll { $0["id"] as? String == productId }
        quantities.removeValue(forKey: productId)
        prices.removeValue(forKey: productId)
        
        // API call to remove from server
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/deletecart.php") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "id=\(productId)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    // Revert local state
                    self?.fetchCartItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Error removing from cart: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    // Revert local state
                    self?.fetchCartItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Invalid response from server")
                    return
                }
                
                if responseData["status"] as? String == "success" {
                    self?.showAlert(title: "Success", message: "Product removed successfully!")
                    self?.tableView.reloadData()
                    self?.updateUI()
                } else {
                    // Revert local state
                    self?.fetchCartItemsAndUpdateUI()
                    let message = responseData["message"] as? String ?? "Failed to remove from cart"
                    self?.showAlert(title: "Message", message: message)
                }
            }
        }.resume()
    }
    
    private func updateCartQuantity(productId: String, quantity: Int) {
        guard quantity >= 1 else { return }
        
        isUpdatingQuantity = true
        
        // Update local state with proper calculation
        quantities[productId] = quantity
        
        // Calculate price using base price
        if let basePrice = basePrices[productId] {
            prices[productId] = basePrice * Double(quantity)
        } else if let product = currentCartItems.first(where: { $0["id"] as? String == productId }),
                  let basePrice = Double(product["product_price"] as? String ?? "0.0") {
            basePrices[productId] = basePrice
            prices[productId] = basePrice * Double(quantity)
        }
        
        // Update UI immediately
        updateUI()
        tableView.reloadData()
        
        // API call to update quantity
        guard let jwt = jwt, let secretKey = secretKey,
              let url = URL(string: "https://cabnew.staging-rdegi.com/api/update_cart.php") else {
            isUpdatingQuantity = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "secretkey=\(secretKey)&jwt=\(jwt)&id=\(productId)&qty=\(quantity)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isUpdatingQuantity = false
                
                if let error = error {
                    self?.fetchCartItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Error updating quantity: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    self?.fetchCartItemsAndUpdateUI()
                    self?.showAlert(title: "Message", message: "Invalid response from server")
                    return
                }
                
                if responseData["status"] as? String == "success" {
                    self?.updateUI()
                } else {
                    self?.fetchCartItemsAndUpdateUI()
                    let message = responseData["message"] as? String ?? "Failed to update quantity"
                    self?.showAlert(title: "Message", message: message)
                }
            }
        }.resume()
    }

    private func increaseQuantity(productId: String) {
        let currentQty = quantities[productId] ?? 1
        updateCartQuantity(productId: productId, quantity: currentQty + 1)
    }
    
    private func decreaseQuantity(productId: String) {
        let currentQty = quantities[productId] ?? 1
        if currentQty > 1 {
            updateCartQuantity(productId: productId, quantity: currentQty - 1)
        }
    }
    
    // MARK: - Helper Methods
    private func calculateTotal() -> Double {
        return prices.values.reduce(0, +)
    }
    
    private func updateUI() {
        let hasItems = !currentCartItems.isEmpty
        let total = calculateTotal()
        
        // Update checkout view using tags
        if let itemsCountLabel = checkoutView.viewWithTag(100) as? UILabel {
            itemsCountLabel.text = "\(currentCartItems.count)"
        }
        
        if let totalAmountLabel = checkoutView.viewWithTag(101) as? UILabel {
            totalAmountLabel.text = String(format: "₹%.2f", total)
        }
        
        if let checkoutButton = checkoutView.viewWithTag(102) as? UIButton {
            checkoutButton.isEnabled = total > 0
            checkoutButton.alpha = total > 0 ? 1.0 : 0.5
        }
        
        // Show/hide views based on state
        tableView.isHidden = !isLoggedIn || !hasItems || isLoading
        emptyCartView.isHidden = !isLoggedIn || hasItems || isLoading
        loginMessageView.isHidden = isLoggedIn
        checkoutView.isHidden = !isLoggedIn || !hasItems
        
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



extension CartViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return currentCartItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CartItemCell", for: indexPath) as! CartItemCell
        let item = currentCartItems[indexPath.row]
        
        cell.configure(with: item, quantity: quantities[item["id"] as? String ?? ""] ?? 1)
        
        cell.onQuantityIncrease = { [weak self] productId in
            self?.increaseQuantity(productId: productId)
        }
        
        cell.onQuantityDecrease = { [weak self] productId in
            self?.decreaseQuantity(productId: productId)
        }
        
        cell.onRemove = { [weak self] productId in
            self?.removeFromCart(productId: productId)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 180
    }
    

}



// MARK: - Cart Item Cell
class CartItemCell: UITableViewCell {
    
    var onQuantityIncrease: ((String) -> Void)?
    var onQuantityDecrease: ((String) -> Void)?
    var onRemove: ((String) -> Void)?
    
    private var currentProductId: String = ""
    
    // MARK: - UI Components
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 6
        view.layer.shadowOpacity = 0.08
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 10
        iv.backgroundColor = .systemGray6
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.numberOfLines = 2
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let quantityStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.alignment = .center
        stack.distribution = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let quantityLabelContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        view.layer.cornerRadius = 6
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let decreaseButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "minus"), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.layer.cornerRadius = 6
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textAlignment = .center
        label.textColor =  .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let increaseButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "plus"), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.layer.cornerRadius = 6
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let quantityTypeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .gray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let removeButton: UIButton = {
        let btn = UIButton(type: .system)
//        btn.setImage(UIImage(systemName: "trash.fill"), for: .normal)
        btn.setTitle(" Remove", for: .normal)
        btn.tintColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.setTitleColor(UIColor.white, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.backgroundColor =  UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.layer.cornerRadius = 8
        btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupActions()
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        
        containerView.addSubview(productImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(priceLabel)
        containerView.addSubview(quantityStackView)
        containerView.addSubview(separatorView)
        containerView.addSubview(removeButton)
        
        // Add quantity controls to stack view
        quantityStackView.addArrangedSubview(decreaseButton)
        quantityStackView.addArrangedSubview(quantityLabelContainer)
        quantityLabelContainer.addSubview(quantityLabel)
        quantityStackView.addArrangedSubview(increaseButton)
        quantityStackView.addArrangedSubview(quantityTypeLabel)
        
        // Set fixed sizes for buttons
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            // Product Image
            productImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            productImageView.widthAnchor.constraint(equalToConstant: 90),
            productImageView.heightAnchor.constraint(equalToConstant: 90),
            
            // Name Label
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // Price Label
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            priceLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            
            // Quantity Stack View
            quantityStackView.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 16),
            quantityStackView.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            quantityStackView.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -16),
            
            // Quantity Buttons
            decreaseButton.widthAnchor.constraint(equalToConstant: 32),
            decreaseButton.heightAnchor.constraint(equalToConstant: 32),
            
            increaseButton.widthAnchor.constraint(equalToConstant: 32),
            increaseButton.heightAnchor.constraint(equalToConstant: 32),
            
            // Quantity Label Container
            quantityLabelContainer.widthAnchor.constraint(equalToConstant: 40),
            quantityLabelContainer.heightAnchor.constraint(equalToConstant: 32),
            
            quantityLabel.centerXAnchor.constraint(equalTo: quantityLabelContainer.centerXAnchor),
            quantityLabel.centerYAnchor.constraint(equalTo: quantityLabelContainer.centerYAnchor),
            
            // Separator
            separatorView.topAnchor.constraint(equalTo: quantityStackView.bottomAnchor, constant: 14),
            separatorView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            separatorView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            separatorView.heightAnchor.constraint(equalToConstant: 1),
            
            // Remove Button
            removeButton.topAnchor.constraint(equalTo: separatorView.bottomAnchor, constant: 7),
            removeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            removeButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12),
            
            // Ensure container height is sufficient
            containerView.heightAnchor.constraint(greaterThanOrEqualToConstant: 160)
        ])
    }
    
    private func setupActions() {
        decreaseButton.addTarget(self, action: #selector(decreaseQuantity), for: .touchUpInside)
        increaseButton.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        removeButton.addTarget(self, action: #selector(removeItem), for: .touchUpInside)
    }
    
    func configure(with item: [String: Any], quantity: Int) {
        currentProductId = item["id"] as? String ?? ""
        
        nameLabel.text = item["Product_name"] as? String ?? "Unnamed Product"
        
        // Calculate and display the correct price based on quantity
        let basePrice = Double(item["product_price"] as? String ?? "0.0") ?? 0.0
        let totalPrice = basePrice * Double(quantity)
        
        priceLabel.text = String(format: "₹%.2f", totalPrice)
        quantityLabel.text = "\(quantity)"
        quantityTypeLabel.text = item["quantity_type"] as? String ?? "pcs"
        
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
    
    @objc private func decreaseQuantity() {
        onQuantityDecrease?(currentProductId)
    }
    
    @objc private func increaseQuantity() {
        onQuantityIncrease?(currentProductId)
    }
    
    @objc private func removeItem() {
        onRemove?(currentProductId)
    }
}

class AddressViewScreen: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = "Address"
    }
}


