//
//  VendorProductViewController.swift
//  Maligaijamaan
//
//  Created by mano on 17/06/25.
//

import UIKit



// MARK: - Storage Manager
class StorageManager {
    static let shared = StorageManager()
    private let userDefaults = UserDefaults.standard
    
    func save(key: String, value: String) {
        userDefaults.set(value, forKey: key)
        userDefaults.synchronize()
    }
    
    func read(key: String) -> String? {
        return userDefaults.string(forKey: key)
    }
    
    func delete(key: String) {
        userDefaults.removeObject(forKey: key)
        userDefaults.synchronize()
    }
}

// MARK: - Product Cell
class ProductTableViewCell: UITableViewCell {
    static let identifier = "ProductTableViewCell"
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        iv.backgroundColor = .systemGray6
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = .systemGreen
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let stockLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let arrowImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "chevron.right")
        iv.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(productImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(priceLabel)
        contentView.addSubview(stockLabel)
        contentView.addSubview(arrowImageView)
        
        NSLayoutConstraint.activate([
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 60),
            productImageView.heightAnchor.constraint(equalToConstant: 60),
            
            nameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8),
            
            priceLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            
            stockLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            stockLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 2),
            stockLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            arrowImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            arrowImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 20),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    func configure(with product: Product) {
        nameLabel.text = product.name
        priceLabel.text = "₹\(product.price)"
        stockLabel.text = "Stock: \(product.stock ?? "0") \(product.quantity_type ?? "")"
        
        if let imagePath = product.image_path, let url = URL(string: imagePath) {
            loadImage(from: url)
        } else {
            productImageView.image = UIImage(systemName: "photo")
        }
    }
    
    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.productImageView.image = image
            }
        }.resume()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        productImageView.image = nil
        nameLabel.text = nil
        priceLabel.text = nil
        stockLabel.text = nil
    }
}

// MARK: - View Controller
class VendorProductListViewController: UIViewController {
    
    private var allProducts: [Product] = []
    private var filteredProducts: [Product] = []
    private var jwt: String?
    private var secretKey: String?
    private var vendorId: String?
    private let storage = StorageManager.shared
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Search products..."
        sb.translatesAutoresizingMaskIntoConstraints = false
        return sb
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .white
        tv.separatorStyle = .none
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No products found."
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16)
        label.textColor = .darkGray
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let addProductButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Add Product", for: .normal)
        btn.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1)
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 8
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        btn.isHidden = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadCredentials()
    }
    
    private func setupUI() {
        view.backgroundColor = .white
        title = "My Products"
        
        // Navigation bar styling
        navigationController?.navigationBar.barTintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1)
        navigationController?.navigationBar.tintColor = .black
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.black]
        
        // Add navigation items
        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addProductTapped))
        let refreshButton = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(refreshProducts))
        navigationItem.rightBarButtonItems = [refreshButton, addButton]
        
        // Setup search bar
        searchBar.delegate = self
        
        // Setup table view
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ProductTableViewCell.self, forCellReuseIdentifier: ProductTableViewCell.identifier)
        
        // Add subviews
        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyStateLabel)
        view.addSubview(addProductButton)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            
            addProductButton.topAnchor.constraint(equalTo: emptyStateLabel.bottomAnchor, constant: 16),
            addProductButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            addProductButton.widthAnchor.constraint(equalToConstant: 150),
            addProductButton.heightAnchor.constraint(equalToConstant: 44)
        ])
        
        addProductButton.addTarget(self, action: #selector(addProductTapped), for: .touchUpInside)
    }
    
    private func loadCredentials() {
        jwt = storage.read(key: "jwt")
        secretKey = storage.read(key: "key")
        vendorId = storage.read(key: "vendor_id")
        
        print("Vendor ID: \(vendorId ?? "nil")")
        
        if jwt == nil || secretKey == nil {
            showAlert(title: "Authentication Required", message: "Please login to continue") { [weak self] in
                // Navigate to login screen
                self?.navigationController?.popToRootViewController(animated: true)
            }
        } else {
            fetchProducts()
        }
    }
    
    @objc private func refreshProducts() {
        fetchProducts()
    }
    
    private func fetchProducts() {
        loadingIndicator.startAnimating()
        tableView.isHidden = true
        emptyStateLabel.isHidden = true
        addProductButton.isHidden = true
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/productlist.php") else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.loadingIndicator.stopAnimating()
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to fetch products: \(error.localizedDescription)")
                }
                return
            }
            
            guard let data = data else { return }
            
            do {
                let products = try JSONDecoder().decode([Product].self, from: data)
                
                // Filter products
                let filtered = products.filter { product in
                    let notDeleted = product.delete_flag == "0"
                    
                    if let vendorId = self.vendorId, !vendorId.isEmpty {
                        return notDeleted && product.vendor_id == vendorId
                    }
                    
                    return notDeleted
                }
                
                DispatchQueue.main.async {
                    self.allProducts = filtered
                    self.filteredProducts = filtered
                    self.tableView.reloadData()
                    self.updateEmptyState()
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse products: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func updateEmptyState() {
        let isEmpty = filteredProducts.isEmpty
        tableView.isHidden = isEmpty
        emptyStateLabel.isHidden = !isEmpty
        
        if isEmpty && vendorId != nil {
            addProductButton.isHidden = false
        } else {
            addProductButton.isHidden = true
        }
    }
    
    @objc private func addProductTapped() {
        // Navigate to add product screen
        let addProductVC = VendorAddProductsViewController()
        navigationController?.pushViewController(addProductVC, animated: true)
    }
    
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate & DataSource
extension VendorProductListViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredProducts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier, for: indexPath) as? ProductTableViewCell else {
            return UITableViewCell()
        }
        
        let product = filteredProducts[indexPath.row]
        cell.configure(with: product)
        cell.selectionStyle = .none
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let product = filteredProducts[indexPath.row]
        
        // Save category IDs to storage
        if let categoryId = product.category_id {
            storage.save(key: "categoryid", value: categoryId)
        }
        if let subcategoryId = product.subcategory_id {
            storage.save(key: "subcategoryid", value: subcategoryId)
        }
        
        // Navigate to product detail
        let detailVC = AdminProductDetailViewController(productId: product.id)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UISearchBarDelegate
extension VendorProductListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            filteredProducts = allProducts
        } else {
            filteredProducts = allProducts.filter { product in
                product.name.lowercased().contains(searchText.lowercased())
            }
        }
        tableView.reloadData()
        updateEmptyState()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

