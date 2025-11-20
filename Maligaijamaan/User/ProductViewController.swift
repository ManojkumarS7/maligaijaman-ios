
import UIKit

class ProductListViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UITextFieldDelegate {
   
    
    
    // MARK: - Properties
    private let categoryId: String
    private let categoryName: String
    
    private let storage = UserDefaults.standard
    private var jwt: String?
    private var secretKey: String?
    private var allProducts: [[String: Any]] = []
    private var filteredProducts: [[String: Any]] = []
    private var quantities: [String: Int] = [:]
    private var prices: [String: Double] = [:]
    private var wishlist: [String: Bool] = [:]
    private var isLoading = true
    private var error: String?
    private var sortCriteria = "Default"
    private var sortAscending = true
    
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
    
    private let searchContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Search products"
        tf.backgroundColor = .white
        tf.layer.cornerRadius = 8
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 40))
        tf.leftViewMode = .always
        tf.clearButtonMode = .whileEditing
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private lazy var sortButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Sort", for: .normal)
        btn.setImage(UIImage(systemName: "arrow.up.arrow.down"), for: .normal)
        btn.tintColor = .black
        btn.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.layer.cornerRadius = 8
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor
        btn.addTarget(self, action: #selector(showSortOptions), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemGray6
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .red
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No products found."
        label.textAlignment = .center
        label.textColor = .gray
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Initializer
    init(categoryId: String, categoryName: String) {
        self.categoryId = categoryId
        self.categoryName = categoryName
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
        loadCredentials()
        loadProducts()
        loadWishlistData()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemGray6
        
        // Navigation Bar
        title = categoryName
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationController?.navigationBar.tintColor = .black
        navigationController?.navigationBar.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        
        // Setup Collection View
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ProductCell.self, forCellWithReuseIdentifier: "ProductCell")
        
        // Setup Search TextField
        searchTextField.delegate = self
        
        // Add subviews
        view.addSubview(searchContainer)
        searchContainer.addSubview(searchTextField)
        searchContainer.addSubview(sortButton)
        
        view.addSubview(collectionView)
        view.addSubview(loadingIndicator)
        view.addSubview(errorLabel)
        view.addSubview(emptyLabel)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Search Container
            searchContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchContainer.heightAnchor.constraint(equalToConstant: 80),
            
            // Search TextField
            searchTextField.leadingAnchor.constraint(equalTo: searchContainer.leadingAnchor, constant: 16),
            searchTextField.topAnchor.constraint(equalTo: searchContainer.topAnchor, constant: 16),
            searchTextField.heightAnchor.constraint(equalToConstant: 40),
            
            // Sort Button
            sortButton.leadingAnchor.constraint(equalTo: searchTextField.trailingAnchor, constant: 8),
            sortButton.trailingAnchor.constraint(equalTo: searchContainer.trailingAnchor, constant: -16),
            sortButton.topAnchor.constraint(equalTo: searchContainer.topAnchor, constant: 16),
            sortButton.heightAnchor.constraint(equalToConstant: 40),
            sortButton.widthAnchor.constraint(equalToConstant: 80),
            
            // Collection View
            collectionView.topAnchor.constraint(equalTo: searchContainer.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Error Label
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Empty Label
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
    
    // MARK: - Data Loading
    private func loadCredentials() {
        jwt = storage.string(forKey: "jwt")
        secretKey = storage.string(forKey: "key")
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Perform search after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.filterProducts()
        }
        return true
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        filterProducts()
        return true
    }
    
    
    private func debugPrint(_ message: String) {
         print("🔍 [ProductList] \(message)")
     }
     
     private func debugPrintProduct(_ product: [String: Any]) {
         debugPrint("Product: \(product["name"] ?? "No Name")")
         debugPrint("  - ID: \(product["id"] ?? "No ID")")
         debugPrint("  - Category ID: \(product["category_id "] ?? "No Category ID")")
         debugPrint("  - Price: \(product["price"] ?? "No Price")")
         debugPrint("  - Stock: \(product["stock"] ?? "No Stock")")
         debugPrint("  - Delete Flag: \(product["delete_flag"] ?? "No Delete Flag")")
         debugPrint("  - Image: \(product["image_path"] ?? "No Image")")
     }
     
     // MARK: - Updated Data Loading
     private func loadProducts() {
         debugPrint("Starting to load products for category: \(categoryId)")
         isLoading = true
         error = nil
         updateUI()
         
         fetchProducts(categoryId: categoryId) { [weak self] result in
             DispatchQueue.main.async {
                 self?.isLoading = false
                 
                 switch result {
                 case .success(let products):
                     self?.debugPrint("Successfully loaded \(products.count) products")
                     
                     // Print each product for debugging
                     for product in products {
                         self?.debugPrintProduct(product)
                     }
                     
                     // Initialize quantities and wishlist status
                     for product in products {
                         if let productId = product["id"] as? String {
                             self?.quantities[productId] = 1
                             self?.wishlist[productId] = false
                         }
                     }
                     
                     self?.allProducts = products
                     self?.filteredProducts = products
                     
                 case .failure(let error):
                     self?.debugPrint("Error loading products: \(error.localizedDescription)")
                     self?.error = error.localizedDescription
                 }
                 
                 self?.updateUI()
                 self?.collectionView.reloadData()
             }
         }
     }
     
     private func fetchProducts(categoryId: String, completion: @escaping (Result<[[String: Any]], Error>) -> Void) {
         debugPrint("Fetching products from API...")
         
         guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/productlist.php") else {
             debugPrint("❌ Invalid URL")
             completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
             return
         }
         
         URLSession.shared.dataTask(with: url) { data, response, error in
             // Debug response
             if let httpResponse = response as? HTTPURLResponse {
                 self.debugPrint("Response Status Code: \(httpResponse.statusCode)")
             }
             
             if let error = error {
                 self.debugPrint("❌ Network error: \(error.localizedDescription)")
                 completion(.failure(error))
                 return
             }
             
             guard let data = data else {
                 self.debugPrint("❌ No data received")
                 completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                 return
             }
             
             // Print raw response for debugging
             if let rawString = String(data: data, encoding: .utf8) {
                 self.debugPrint("Raw API Response: \(rawString.prefix(500))...") // First 500 chars
             }
             
             do {
                 if let products = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                     self.debugPrint("✅ Successfully parsed \(products.count) total products")
                     
                     let filteredProducts = products.filter { product in
                         let productCategoryId = product["category_id "] as? String ?? ""
                         let deleteFlag = product["delete_flag"] as? String ?? "1"
                         let matchesCategory = productCategoryId.trimmingCharacters(in: .whitespaces) == categoryId.trimmingCharacters(in: .whitespaces)
                         let isActive = deleteFlag == "0"
                         
                         self.debugPrint("Filtering - Category: '\(productCategoryId)' vs Required: '\(categoryId)', Delete Flag: \(deleteFlag), Matches: \(matchesCategory), Active: \(isActive)")
                         
                         return matchesCategory && isActive
                     }
                     
                     self.debugPrint("✅ Filtered to \(filteredProducts.count) products for category \(categoryId)")
                     completion(.success(filteredProducts))
                 } else {
                     self.debugPrint("❌ Failed to parse JSON as array")
                     completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON format"])))
                 }
             } catch {
                 self.debugPrint("❌ JSON parsing error: \(error.localizedDescription)")
                 completion(.failure(error))
             }
         }.resume()
     }
     
     // MARK: - Updated UI Methods
     private func updateUI() {
         debugPrint("Updating UI - Loading: \(isLoading), Error: \(error ?? "None"), Products: \(filteredProducts.count)")
         
         if isLoading {
             loadingIndicator.startAnimating()
             collectionView.isHidden = true
             errorLabel.isHidden = true
             emptyLabel.isHidden = true
         } else if let error = error {
             loadingIndicator.stopAnimating()
             collectionView.isHidden = true
             errorLabel.isHidden = false
             emptyLabel.isHidden = true
             errorLabel.text = "Error: \(error)"
         } else {
             loadingIndicator.stopAnimating()
             collectionView.isHidden = false
             errorLabel.isHidden = true
             updateEmptyState()
         }
     }
     
     private func updateEmptyState() {
         let isEmpty = filteredProducts.isEmpty
         emptyLabel.isHidden = !isEmpty
         debugPrint("Empty state: \(isEmpty ? "Showing empty" : "Has products")")
         
         if isEmpty && !isLoading {
             emptyLabel.text = allProducts.isEmpty ?
                 "No products found for this category." :
                 "No products match your search."
         }
     }
  
    private func loadWishlistData() {
        guard let jwt = jwt, let secretKey = secretKey else { return }
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/get_wishlist.php") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "jwt=\(jwt)&secretkey=\(secretKey)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            if let data = data,
               let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               responseData["status"] as? String == "success",
               let wishlistData = responseData["data"] as? [[String: Any]] {
                
                DispatchQueue.main.async {
                    // Reset all wishlist items
                    self?.wishlist.removeAll()
                    
                    // Set wishlist status for items in the response
                    for item in wishlistData {
                        if let productId = item["productid"] as? String {
                            self?.wishlist[productId] = true
                        }
                    }
                    self?.collectionView.reloadData()
                }
            }
        }.resume()
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func showSortOptions() {
        let alert = UIAlertController(title: "Sort Products", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Default", style: .default, handler: { [weak self] _ in
            self?.sortProducts(criteria: "Default", ascending: true)
        }))
        
        alert.addAction(UIAlertAction(title: "Price: Low to High", style: .default, handler: { [weak self] _ in
            self?.sortProducts(criteria: "Price", ascending: true)
        }))
        
        alert.addAction(UIAlertAction(title: "Price: High to Low", style: .default, handler: { [weak self] _ in
            self?.sortProducts(criteria: "Price", ascending: false)
        }))
        
        alert.addAction(UIAlertAction(title: "Name: A to Z", style: .default, handler: { [weak self] _ in
            self?.sortProducts(criteria: "Name", ascending: true)
        }))
        
        alert.addAction(UIAlertAction(title: "Name: Z to A", style: .default, handler: { [weak self] _ in
            self?.sortProducts(criteria: "Name", ascending: false)
        }))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func sortProducts(criteria: String, ascending: Bool) {
        sortCriteria = criteria
        sortAscending = ascending
        
        switch criteria {
        case "Price":
            filteredProducts.sort { (a, b) -> Bool in
                let priceA = (a["price"] as? NSString)?.doubleValue ?? 0.0
                let priceB = (b["price"] as? NSString)?.doubleValue ?? 0.0
                return ascending ? priceA < priceB : priceA > priceB
            }
        case "Name":
            filteredProducts.sort { (a, b) -> Bool in
                let nameA = a["name"] as? String ?? ""
                let nameB = b["name"] as? String ?? ""
                return ascending ? nameA < nameB : nameA > nameB
            }
        case "Default":
            filteredProducts = allProducts
            filterProducts()
            return
        default:
            break
        }
        
        collectionView.reloadData()
    }
    
    private func filterProducts() {
        let query = searchTextField.text?.lowercased() ?? ""
        
        if query.isEmpty {
            filteredProducts = allProducts
        } else {
            filteredProducts = allProducts.filter { product in
                let name = (product["name"] as? String ?? "").lowercased()
                return name.contains(query)
            }
        }
        
        collectionView.reloadData()
        updateEmptyState()
    }
    
    // MARK: - API Calls
    private func addToCart(productId: String, productName: String, productPrice: Double, quantity: Int) {
        guard let jwt = jwt, let secretKey = secretKey else {
            showAlert(title: "Login Required", message: "Please login to add items to cart")
            return
        }
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/cart_insert.php") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "secretkey=\(secretKey)&jwt=\(jwt)&productid=\(productId)&productname=\(productName)&productprice=\(productPrice)&qty=\(quantity)"
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.showAlert(title: "Message", message: "Error adding to cart: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    self?.showAlert(title: "Message", message: "Invalid response from server")
                    return
                }
                
                if responseData["status"] as? String == "success" {
                    self?.showAlert(title: "Success", message: "Product added to cart successfully!")
                } else {
                    let message = responseData["message"] as? String ?? "Failed to add product to cart"
                    self?.showAlert(title: "Message", message: message)
                }
            }
        }.resume()
    }
    
    private func toggleWishlist(productId: String) {
        guard let jwt = jwt, let secretKey = secretKey else {
            showAlert(title: "Login Required", message: "Please login to manage wishlist")
            return
        }
        
        guard let product = allProducts.first(where: { $0["id"] as? String == productId }) else { return }
        
        let isCurrentlyWishlisted = wishlist[productId] ?? false
        
        // Optimistically update UI
        wishlist[productId] = !isCurrentlyWishlisted
        collectionView.reloadItems(at: [IndexPath(item: filteredProducts.firstIndex(where: { $0["id"] as? String == productId }) ?? 0, section: 0)])
        
        let urlString = isCurrentlyWishlisted ?
        "\(AppConfig.baseURL)api/delete_wishlist.php" :
        "\(AppConfig.baseURL)api/wishlist_insert.php"
        
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        var body: String
        if isCurrentlyWishlisted {
            body = "jwt=\(jwt)&secretkey=\(secretKey)&productid=\(productId)"
        } else {
            let productName = product["name"] as? String ?? ""
            let productPrice = (product["price"] as? NSString)?.doubleValue ?? 0.0
            body = "jwt=\(jwt)&secretkey=\(secretKey)&productid=\(productId)&productname=\(productName)&productprice=\(productPrice)"
        }
        
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    // Revert UI change
                    self?.wishlist[productId] = isCurrentlyWishlisted
                    self?.collectionView.reloadData()
                    self?.showAlert(title: "Message", message: "Error updating wishlist: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data,
                      let responseData = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    // Revert UI change
                    self?.wishlist[productId] = isCurrentlyWishlisted
                    self?.collectionView.reloadData()
                    self?.showAlert(title: "Message", message: "Invalid response from server")
                    return
                }
                
                if responseData["status"] as? String != "success" {
                    // Revert UI change
                    self?.wishlist[productId] = isCurrentlyWishlisted
                    self?.collectionView.reloadData()
                    let message = responseData["message"] as? String ?? "Failed to update wishlist"
                    self?.showAlert(title: "Message", message: message)
                } else {
                    let message = isCurrentlyWishlisted ? "Removed from wishlist" : "Added to wishlist"
                    self?.showAlert(title: "Success", message: message)
                }
            }
        }.resume()
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension ProductListViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return filteredProducts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProductCell", for: indexPath) as! ProductCell
        let product = filteredProducts[indexPath.item]
        cell.configure(with: product, quantity: quantities, wishlist: wishlist)
        
        cell.onQuantityIncrease = { [weak self] productId in
            self?.quantities[productId] = (self?.quantities[productId] ?? 1) + 1
            collectionView.reloadItems(at: [indexPath])
        }
        
        cell.onQuantityDecrease = { [weak self] productId in
            if (self?.quantities[productId] ?? 1) > 1 {
                self?.quantities[productId] = (self?.quantities[productId] ?? 1) - 1
                collectionView.reloadItems(at: [indexPath])
            }
        }
        
        cell.onAddToCart = { [weak self] productId, productName, productPrice, quantity in
            self?.addToCart(productId: productId, productName: productName, productPrice: productPrice, quantity: quantity)
        }
        
        cell.onWishlistToggle = { [weak self] productId in
            self?.toggleWishlist(productId: productId)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 12
        let collectionViewSize = collectionView.frame.size.width - padding * 3
        let width = collectionViewSize / 2
        return CGSize(width: width, height: 280)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let product = filteredProducts[indexPath.item]
        
        // Check if product is in stock
        let stockValue = Int(product["stock"] as? String ?? "0") ?? 0
        let isOutOfStock = stockValue <= 0
        
        if !isOutOfStock {
            let productId = product["id"] as? String ?? ""
            let productName = product["name"] as? String ?? ""
            let productPrice = (product["price"] as? NSString)?.doubleValue ?? 0.0
            let quantity = quantities[productId] ?? 1
            let imageUrl = product["image_path"] as? String ?? ""
            
            let checkoutVC = CheckoutViewController(
                productId: productId,
                productName: productName,
                productPrice: productPrice,
                quantity: quantity,
                imageUrl: imageUrl
            )
            navigationController?.pushViewController(checkoutVC, animated: true)
        }
    }
}



class ProductCell: UICollectionViewCell {
    
    var onQuantityIncrease: ((String) -> Void)?
    var onQuantityDecrease: ((String) -> Void)?
    var onAddToCart: ((String, String, Double, Int) -> Void)?
    var onWishlistToggle: ((String) -> Void)?
    
    private var currentProduct: [String: Any] = [:]
    
    // MARK: - UI Components
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 20
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowRadius = 16
        view.layer.shadowOpacity = 0.08
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 255/255, green: 255/255, blue: 255/255, alpha: 1.0).cgColor,
            UIColor(red: 252/255, green: 253/255, blue: 254/255, alpha: 1.0).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = 20
        return gradient
    }()
    
    private let imageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 252/255, alpha: 1.0)
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 16
        iv.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 252/255, alpha: 1.0)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let shimmerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let outOfStockOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.65)
        view.layer.cornerRadius = 16
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let outOfStockLabel: UILabel = {
        let label = UILabel()
        label.text = "OUT OF STOCK"
        label.font = UIFont.systemFont(ofSize: 11, weight: .black)
        label.textColor = .white
        label.textAlignment = .center
        label.backgroundColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1.0)
        label.layer.cornerRadius = 6
        label.clipsToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let wishlistButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.95)
        btn.layer.cornerRadius = 16
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 8
        btn.layer.shadowOpacity = 0.12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let discountBadge: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 69/255, blue: 58/255, alpha: 1.0)
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let discountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        label.numberOfLines = 2
        label.textColor = UIColor(red: 28/255, green: 32/255, blue: 38/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let vendorContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 0.08)
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let vendorIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "storefront.fill")
        iv.tintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let vendorLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 9, weight: .semibold)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let originalPriceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .medium)
        label.textColor = UIColor(red: 148/255, green: 163/255, blue: 184/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .black)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let stockContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let stockDot: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 3
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let stockLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 9, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let unitPriceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 9, weight: .medium)
        label.textColor = UIColor(red: 100/255, green: 116/255, blue: 139/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dividerLine: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 226/255, green: 232/255, blue: 240/255, alpha: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let quantityContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 252/255, alpha: 1.0)
        view.layer.cornerRadius = 14
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let decreaseButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.layer.cornerRadius = 15
        btn.setImage(UIImage(systemName: "minus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)), for: .normal)
        btn.tintColor = .white
        btn.layer.shadowColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.4).cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 6
        btn.layer.shadowOpacity = 1.0
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        label.textAlignment = .center
        label.textColor = UIColor(red: 28/255, green: 32/255, blue: 38/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let increaseButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        btn.layer.cornerRadius = 15
        btn.setImage(UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .bold)), for: .normal)
        btn.tintColor = .white
        btn.layer.shadowColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.4).cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 6
        btn.layer.shadowOpacity = 1.0
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let addToCartButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        btn.setTitle("Add to Cart", for: .normal)
        btn.setImage(UIImage(systemName: "cart.badge.plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)), for: .normal)
        btn.tintColor = .white
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        btn.layer.cornerRadius = 16
        btn.layer.shadowColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 0.4).cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 4)
        btn.layer.shadowRadius = 8
        btn.layer.shadowOpacity = 1.0
        btn.translatesAutoresizingMaskIntoConstraints = false
        
        btn.imageEdgeInsets = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 4)
        btn.titleEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: -4)
        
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
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        
        containerView.addSubview(imageContainerView)
        imageContainerView.addSubview(productImageView)
        imageContainerView.addSubview(shimmerView)
        imageContainerView.addSubview(outOfStockOverlay)
        outOfStockOverlay.addSubview(outOfStockLabel)
        imageContainerView.addSubview(wishlistButton)
        imageContainerView.addSubview(discountBadge)
        discountBadge.addSubview(discountLabel)
        
        containerView.addSubview(nameLabel)
        containerView.addSubview(vendorContainer)
        vendorContainer.addSubview(vendorIcon)
        vendorContainer.addSubview(vendorLabel)
        
        containerView.addSubview(priceContainer)
        priceContainer.addSubview(originalPriceLabel)
        priceContainer.addSubview(priceLabel)
        
        containerView.addSubview(stockContainer)
        stockContainer.addSubview(stockDot)
        stockContainer.addSubview(stockLabel)
        stockContainer.addSubview(unitPriceLabel)
        
        containerView.addSubview(dividerLine)
        
        containerView.addSubview(quantityContainer)
        quantityContainer.addSubview(decreaseButton)
        quantityContainer.addSubview(quantityLabel)
        quantityContainer.addSubview(increaseButton)
        
        containerView.addSubview(addToCartButton)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            // Image Container
            imageContainerView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 10),
            imageContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 10),
            imageContainerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -10),
            imageContainerView.heightAnchor.constraint(equalToConstant: 130),
            
            // Product Image
            productImageView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            productImageView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            productImageView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            productImageView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            // Shimmer View
            shimmerView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            // Out of Stock Overlay
            outOfStockOverlay.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            outOfStockOverlay.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            outOfStockOverlay.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            outOfStockOverlay.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            outOfStockLabel.centerXAnchor.constraint(equalTo: outOfStockOverlay.centerXAnchor),
            outOfStockLabel.centerYAnchor.constraint(equalTo: outOfStockOverlay.centerYAnchor),
            outOfStockLabel.widthAnchor.constraint(equalToConstant: 100),
            outOfStockLabel.heightAnchor.constraint(equalToConstant: 24),
            
            // Wishlist Button
            wishlistButton.topAnchor.constraint(equalTo: imageContainerView.topAnchor, constant: 10),
            wishlistButton.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor, constant: -10),
            wishlistButton.widthAnchor.constraint(equalToConstant: 32),
            wishlistButton.heightAnchor.constraint(equalToConstant: 32),
            
            // Discount Badge
            discountBadge.topAnchor.constraint(equalTo: imageContainerView.topAnchor, constant: 8),
            discountBadge.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor, constant: 10),
            discountBadge.heightAnchor.constraint(equalToConstant: 20),
            
            discountLabel.topAnchor.constraint(equalTo: discountBadge.topAnchor, constant: 2),
            discountLabel.leadingAnchor.constraint(equalTo: discountBadge.leadingAnchor, constant: 8),
            discountLabel.trailingAnchor.constraint(equalTo: discountBadge.trailingAnchor, constant: -8),
            discountLabel.bottomAnchor.constraint(equalTo: discountBadge.bottomAnchor, constant: -3),
            
            // Name Label
            nameLabel.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: 7),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            nameLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 32),
            
            // Vendor Container
            vendorContainer.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            vendorContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            vendorContainer.heightAnchor.constraint(equalToConstant: 22),
            
            vendorIcon.leadingAnchor.constraint(equalTo: vendorContainer.leadingAnchor, constant: 8),
            vendorIcon.centerYAnchor.constraint(equalTo: vendorContainer.centerYAnchor),
            vendorIcon.widthAnchor.constraint(equalToConstant: 12),
            vendorIcon.heightAnchor.constraint(equalToConstant: 12),
            
            vendorLabel.leadingAnchor.constraint(equalTo: vendorIcon.trailingAnchor, constant: 6),
            vendorLabel.trailingAnchor.constraint(equalTo: vendorContainer.trailingAnchor, constant: -8),
            vendorLabel.centerYAnchor.constraint(equalTo: vendorContainer.centerYAnchor),
            
            // Price Container
            priceContainer.topAnchor.constraint(equalTo: vendorContainer.bottomAnchor, constant: 6),
            priceContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            priceContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            originalPriceLabel.topAnchor.constraint(equalTo: priceContainer.topAnchor),
            originalPriceLabel.leadingAnchor.constraint(equalTo: priceContainer.leadingAnchor),
            
            priceLabel.topAnchor.constraint(equalTo: originalPriceLabel.bottomAnchor, constant: 2),
            priceLabel.leadingAnchor.constraint(equalTo: priceContainer.leadingAnchor),
            priceLabel.bottomAnchor.constraint(equalTo: priceContainer.bottomAnchor),
            
            // Stock Container
            stockContainer.topAnchor.constraint(equalTo: priceContainer.bottomAnchor, constant: 6),
            stockContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            stockContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            stockContainer.heightAnchor.constraint(equalToConstant: 16),
            
            stockDot.leadingAnchor.constraint(equalTo: stockContainer.leadingAnchor),
            stockDot.centerYAnchor.constraint(equalTo: stockContainer.centerYAnchor),
            stockDot.widthAnchor.constraint(equalToConstant: 6),
            stockDot.heightAnchor.constraint(equalToConstant: 6),
            
            stockLabel.leadingAnchor.constraint(equalTo: stockDot.trailingAnchor, constant: 6),
            stockLabel.centerYAnchor.constraint(equalTo: stockContainer.centerYAnchor),
            
            unitPriceLabel.trailingAnchor.constraint(equalTo: stockContainer.trailingAnchor),
            unitPriceLabel.centerYAnchor.constraint(equalTo: stockContainer.centerYAnchor),
            
            // Divider Line
            dividerLine.topAnchor.constraint(equalTo: stockContainer.bottomAnchor, constant: 8),
            dividerLine.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            dividerLine.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            dividerLine.heightAnchor.constraint(equalToConstant: 1),
            
            // Quantity Container
            quantityContainer.topAnchor.constraint(equalTo: dividerLine.bottomAnchor, constant: 8),
            quantityContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            quantityContainer.heightAnchor.constraint(equalToConstant: 40),
            quantityContainer.widthAnchor.constraint(equalToConstant: 120),
            quantityContainer.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -10),
            
            decreaseButton.leadingAnchor.constraint(equalTo: quantityContainer.leadingAnchor, constant: 6),
            decreaseButton.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            decreaseButton.widthAnchor.constraint(equalToConstant: 30),
            decreaseButton.heightAnchor.constraint(equalToConstant: 30),
            
            quantityLabel.leadingAnchor.constraint(equalTo: decreaseButton.trailingAnchor, constant: 10),
            quantityLabel.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            quantityLabel.widthAnchor.constraint(equalToConstant: 24),
            
            increaseButton.leadingAnchor.constraint(equalTo: quantityLabel.trailingAnchor, constant: 10),
            increaseButton.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            increaseButton.widthAnchor.constraint(equalToConstant: 30),
            increaseButton.heightAnchor.constraint(equalToConstant: 30),
            increaseButton.trailingAnchor.constraint(equalTo: quantityContainer.trailingAnchor, constant: -6),
            
            // Add to Cart Button
            addToCartButton.leadingAnchor.constraint(equalTo: quantityContainer.trailingAnchor, constant: 8),
            addToCartButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            addToCartButton.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            addToCartButton.heightAnchor.constraint(equalToConstant: 40),
        ])
    }
    
    private func setupActions() {
        decreaseButton.addTarget(self, action: #selector(decreaseQuantity), for: .touchUpInside)
        increaseButton.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        addToCartButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        wishlistButton.addTarget(self, action: #selector(toggleWishlist), for: .touchUpInside)
    }
    

    func configure(with product: [String: Any], quantity: [String: Int], wishlist: [String: Bool]) {
        currentProduct = product
        
        let productId = product["id"] as? String ?? ""
        let name = product["name"] as? String ?? "Unnamed Product"
        let vendorName = product["store_name"] as? String ?? "Unknown Vendor"
        
        // Stock handling
        let stockValue = Int(product["stock"] as? String ?? "0") ?? 0
        let isOutOfStock = stockValue <= 0
        let stockDisplay = isOutOfStock ? "Out of Stock" : "Stock \(stockValue)"
        
        // Price calculation
        let unitPrice = (product["price"] as? NSString)?.doubleValue ?? 0.0
        let originalUnitPrice = unitPrice + 10
        let currentQuantity = quantity[productId] ?? 1
        let totalPrice = unitPrice * Double(currentQuantity)
        let totalOriginalPrice = originalUnitPrice * Double(currentQuantity)
        
        // Check if quantity can be increased
        let canIncreaseQuantity = !isOutOfStock && currentQuantity < stockValue
        
        // Update UI
        nameLabel.text = name
        vendorLabel.text = vendorName
        
        // Price labels
        let attributedString = NSAttributedString(
            string: "₹\(Int(totalOriginalPrice))",
            attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
        )
        originalPriceLabel.attributedText = attributedString
        priceLabel.text = "₹\(Int(totalPrice))"
        
        // Stock label
        stockLabel.text = stockDisplay
        stockLabel.textColor = isOutOfStock ? .red : .gray
        stockLabel.font = isOutOfStock ? UIFont.boldSystemFont(ofSize: 8) : UIFont.systemFont(ofSize: 8)
        
        // Unit price
        unitPriceLabel.text = "(₹\(Int(unitPrice)) each)"
        
        // Quantity
        quantityLabel.text = "\(currentQuantity)"
        quantityLabel.textColor = isOutOfStock ? .gray : .black
        
        // Button states
        decreaseButton.isEnabled = !isOutOfStock && currentQuantity > 1
        decreaseButton.alpha = decreaseButton.isEnabled ? 1.0 : 0.5
        
        increaseButton.isEnabled = canIncreaseQuantity
        increaseButton.alpha = increaseButton.isEnabled ? 1.0 : 0.5
        
        // Add to cart button
        if isOutOfStock {
            addToCartButton.setTitle("Out of Stock", for: .normal)
            addToCartButton.backgroundColor = .systemGray4
            addToCartButton.setTitleColor(.systemGray2, for: .normal)
            addToCartButton.isEnabled = false
        } else {
            addToCartButton.setTitle("Add to Cart", for: .normal)
            addToCartButton.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
            addToCartButton.setTitleColor(.white, for: .normal)
            addToCartButton.isEnabled = true
        }
        
        // Wishlist button
        let isWishlisted = wishlist[productId] ?? false
        let heartImage = isWishlisted ? UIImage(systemName: "heart.fill") : UIImage(systemName: "heart")
        wishlistButton.setImage(heartImage, for: .normal)
        wishlistButton.tintColor = isWishlisted ? .red : .gray
        
        // Out of stock overlay
        outOfStockOverlay.isHidden = !isOutOfStock
        
        // Load image
        if let imageUrlString = product["image_path"] as? String,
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
        guard let productId = currentProduct["id"] as? String else { return }
        onQuantityDecrease?(productId)
    }
    
    @objc private func increaseQuantity() {
        guard let productId = currentProduct["id"] as? String else { return }
        onQuantityIncrease?(productId)
    }
    
    @objc private func addToCartTapped() {
        guard let productId = currentProduct["id"] as? String,
              let productName = currentProduct["name"] as? String else { return }
        
        let productPrice = (currentProduct["price"] as? NSString)?.doubleValue ?? 0.0
        let quantity = Int(quantityLabel.text ?? "1") ?? 1
        
        onAddToCart?(productId, productName, productPrice, quantity)
    }
    
    @objc private func toggleWishlist() {
        guard let productId = currentProduct["id"] as? String else { return }
        onWishlistToggle?(productId)
    }
}
