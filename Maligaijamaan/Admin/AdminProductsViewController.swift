//
//  AdminProductsViewController.swift
//  Maligaijamaan
//
//  Created by mano on 12/06/25.
//

import UIKit
import Foundation



// MARK: - Custom Product Cell
class AdminProductTableViewCell: UITableViewCell {
    static let identifier = "AdminProductTableViewCell"
    
    private let productImageView = UIImageView()
    private let nameLabel = UILabel()
    private let priceLabel = UILabel()
    private let containerView = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        
        // Container view
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.cornerRadius = 8
        containerView.backgroundColor = UIColor.systemBackground
        contentView.addSubview(containerView)
        
        // Product image
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.contentMode = .scaleAspectFill
        productImageView.clipsToBounds = true
        productImageView.layer.cornerRadius = 8
        productImageView.backgroundColor = UIColor.systemGray6
        containerView.addSubview(productImageView)
        
        // Name label
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        nameLabel.numberOfLines = 2
        containerView.addSubview(nameLabel)
        
        // Price label
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        priceLabel.textColor = UIColor.systemBlue
        containerView.addSubview(priceLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Container view
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            // Product image
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            productImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 60),
            productImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // Name label
            nameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            
            // Price label
            priceLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 16),
            priceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            priceLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])
    }
    
    func configure(with product: Product) {
        nameLabel.text = product.name.isEmpty ? "Unnamed Product" : product.name
        priceLabel.text = product.price.isEmpty ? "0.00" : product.price
        
        // Load image
        if !product.image_path!.isEmpty {
            loadImage(from: product.image_path!)
        } else {
            productImageView.image = UIImage(systemName: "photo")
            productImageView.tintColor = .systemGray3
        }

    }
    
    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else {
            setPlaceholderImage()
            return
        }
        
        // Simple image loading (in production, use a proper image loading library)
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, let image = UIImage(data: data), error == nil else {
                DispatchQueue.main.async {
                    self?.setPlaceholderImage()
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.productImageView.image = image
            }
        }.resume()
    }
    
    private func setPlaceholderImage() {
        productImageView.image = UIImage(systemName: "photo")
        productImageView.tintColor = .systemGray3
    }
}

// MARK: - Admin Product List View Controller
class AdminProductListViewController: UIViewController {
    
    private let searchController = UISearchController(searchResultsController: nil)
    private let tableView = UITableView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateLabel = UILabel()
    
    private var allProducts: [Product] = []
    private var filteredProducts: [Product] = []
    
    private let apiURL = "\(AppConfig.baseURL)api/productlist.php"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSearchController()
        fetchProducts()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh products when returning from detail view
        fetchProducts()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Products"
        
        // Setup navigation bar
        setupNavigationBar()
        
        // Setup table view
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(AdminProductTableViewCell.self, forCellReuseIdentifier: AdminProductTableViewCell.identifier)
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
        view.addSubview(tableView)
        
        // Setup activity indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        
        // Setup empty state label
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.text = "No products found."
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.textColor = .systemGray
        emptyStateLabel.font = UIFont.systemFont(ofSize: 16)
        emptyStateLabel.isHidden = true
        view.addSubview(emptyStateLabel)
        
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        // Add button
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addProductTapped)
        )
        navigationItem.rightBarButtonItem = addButton
        
        // Back button
        navigationItem.hidesBackButton = false
    }
    
    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search products..."
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Table view
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Activity indicator
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Empty state label
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            emptyStateLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    @objc private func addProductTapped() {
        let addProductVC = AddProductViewController()
        let navController = UINavigationController(rootViewController: addProductVC)
        present(navController, animated: true)
    }
    
    private func fetchProducts() {
        guard let url = URL(string: apiURL) else {
            showError("Invalid URL")
            return
        }
        
        activityIndicator.startAnimating()
        emptyStateLabel.isHidden = true
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                
                if let error = error {
                    self?.showError("Network error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.showError("Invalid response")
                    return
                }
                
                guard httpResponse.statusCode == 200 else {
                    self?.showError("Failed to load products with status code: \(httpResponse.statusCode)")
                    return
                }
                
                guard let data = data else {
                    self?.showError("No data received")
                    return
                }
                
                do {
                    let products = try JSONDecoder().decode([Product].self, from: data)
                    
                    // Filter out deleted products
                    let activeProducts = products.filter { product in
                        product.delete_flag != "1"
                    }
                    
                    self?.allProducts = activeProducts
                    self?.filterProducts()
                    
                } catch {
                    print("Decoding error: \(error)")
                    self?.showError("Failed to parse products data")
                }
            }
        }.resume()
    }
    
    private func filterProducts() {
        let searchText = searchController.searchBar.text?.lowercased() ?? ""
        
        if searchText.isEmpty {
            filteredProducts = allProducts
        } else {
            filteredProducts = allProducts.filter { product in
                product.name.lowercased().contains(searchText)
            }
        }
        
        emptyStateLabel.isHidden = !filteredProducts.isEmpty
        tableView.reloadData()
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func navigateToProductDetail(productId: String, categoryId: String?, subcategoryId: String?) {
        // Store category and subcategory IDs in UserDefaults (equivalent to Flutter Secure Storage)
        if let categoryId = categoryId {
            UserDefaults.standard.set(categoryId, forKey: "categoryid")
        }
        if let subcategoryId = subcategoryId {
            UserDefaults.standard.set(subcategoryId, forKey: "subcategoryid")
        }
        
        let detailVC = AdminProductDetailViewController(productId: productId)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - Table View DataSource & Delegate
extension AdminProductListViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredProducts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: AdminProductTableViewCell.identifier, for: indexPath) as? AdminProductTableViewCell else {
            return UITableViewCell()
        }
        
        let product = filteredProducts[indexPath.row]
        cell.configure(with: product)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let product = filteredProducts[indexPath.row]
        navigateToProductDetail(
            productId: product.id,
            categoryId: product.category_id,
            subcategoryId: product.subcategory_id
        )
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 92 // Height to accommodate image and text
    }
}

// MARK: - Search Results Updating
extension AdminProductListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        filterProducts()
    }
}
