//
//  AdminCategoryViewController.swift
//  Maligaijamaan
//
//  Created by mano on 14/06/25.
//

import UIKit
import Foundation

// MARK: - Category Model
//struct Category: Codable {
//    let id: String?
//    let name: String?
//    let description: String?
//    let imgpath: String?
//    let imageUrl: String?
//    let deleteFlag: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case id, name, description, imgpath
//        case imageUrl = "image_url"
//        case deleteFlag = "delete_flag"
//    }
//}
//
//// MARK: - API Response Models
struct CategoryResponse: Codable {
    let data: [Category]
}

class AdminCategoryListViewController: UIViewController {
    
    
    let data : [Category] = []
    
    // MARK: - Properties
    private var allCategories: [Category] = []
    private var filteredCategories: [Category] = []
    private var isLoading = false
    
    // MARK: - UI Components
    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = "Search categories..."
        controller.searchBar.searchBarStyle = .minimal
        return controller
    }()
    
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.translatesAutoresizingMaskIntoConstraints = false
        table.delegate = self
        table.dataSource = self
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.register(CategoryTableViewCell.self, forCellReuseIdentifier: CategoryTableViewCell.identifier)
        
        // Add refresh control
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refreshCategories), for: .valueChanged)
        table.refreshControl = refreshControl
        
        return table
    }()
    
    private lazy var loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private lazy var emptyStateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "No categories found."
        label.textAlignment = .center
        label.textColor = .gray
        label.font = UIFont.systemFont(ofSize: 16)
        label.isHidden = true
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchCategories()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor.white
        
        setupNavigationBar()
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        title = "Categories"
        
        // Back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0) // #00677E
        
        // Add button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addButtonTapped)
        )
        
        // Search controller
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
        
        // Navigation bar appearance
        navigationController?.navigationBar.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        navigationController?.navigationBar.barTintColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.black]
    }
    
    private func setupConstraints() {
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            // Table view
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Empty state label
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            emptyStateLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func addButtonTapped() {
        let addCategoryVC = AdminAddCategoryViewController()
        addCategoryVC.delegate = self
        navigationController?.pushViewController(addCategoryVC, animated: true)
    }
    
    @objc private func refreshCategories() {
        fetchCategories()
    }
    
    // MARK: - API Methods
    private func fetchCategories() {
        guard !isLoading else { return }
        
        isLoading = true
        
        if tableView.refreshControl?.isRefreshing != true {
            loadingIndicator.startAnimating()
        }
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/categorylist.php") else {
            handleError("Invalid URL")
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                self?.loadingIndicator.stopAnimating()
                self?.tableView.refreshControl?.endRefreshing()
                
                if let error = error {
                    self?.handleError("Network error: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.handleError("Invalid response")
                    return
                }
                
                guard httpResponse.statusCode == 200 else {
                    self?.handleError("Failed to load categories: \(httpResponse.statusCode)")
                    return
                }
                
                guard let data = data else {
                    self?.handleError("No data received")
                    return
                }
                
                self?.parseResponse(data)
            }
        }
        
        task.resume()
    }
    
    private func parseResponse(_ data: Data) {
        do {
            // First try to decode as array
            if let categories = try? JSONDecoder().decode([Category].self, from: data) {
                processCategories(categories)
                return
            }
            
            // Then try to decode as object with data property
            if let response = try? JSONDecoder().decode(CategoryResponse.self, from: data) {
                        processCategories(response.data)
                        return
                    }
            
            // If both fail, try parsing as generic JSON
            if let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                let categories = json.compactMap { dict -> Category? in
                    guard let jsonData = try? JSONSerialization.data(withJSONObject: dict) else { return nil }
                    return try? JSONDecoder().decode(Category.self, from: jsonData)
                }
                processCategories(categories)
                return
            }
            
            handleError("Unexpected response format")
            
        } catch {
            print("Parsing error: \(error)")
            handleError("Failed to parse response")
        }
    }
    
    private func processCategories(_ categories: [Category]) {
        // Filter out deleted categories
        let activeCategories = categories.filter { category in
            let deleteFlag = category.delete_flag ?? "0"
            return deleteFlag == "0"
        }
        
        allCategories = activeCategories
        filteredCategories = activeCategories
        
        updateUI()
    }
    
    private func updateUI() {
        tableView.reloadData()
        
        let isEmpty = filteredCategories.isEmpty
        emptyStateLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty && !isLoading
    }
    
    private func handleError(_ message: String) {
        print("Error: \(message)")
        
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Search Methods
    private func filterCategories(with searchText: String) {
        if searchText.isEmpty {
            filteredCategories = allCategories
        } else {
            filteredCategories = allCategories.filter { category in
                let name = category.name.lowercased() ?? ""
                return name.contains(searchText.lowercased())
            }
        }
        updateUI()
    }
}

// MARK: - UITableViewDataSource
extension AdminCategoryListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CategoryTableViewCell.identifier, for: indexPath) as! CategoryTableViewCell
        let category = filteredCategories[indexPath.row]
        cell.configure(with: category)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension AdminCategoryListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let category = filteredCategories[indexPath.row]
        let detailVC = AdminCategoryDetailViewController(category: category)
        detailVC.delegate = self
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

// MARK: - UISearchResultsUpdating
extension AdminCategoryListViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text ?? ""
        filterCategories(with: searchText)
    }
}

// MARK: - Category Management Delegates
extension AdminCategoryListViewController: CategoryManagementDelegate {
    func categoryDidUpdate() {
        fetchCategories()
    }
}

// MARK: - Category Management Protocol
protocol CategoryManagementDelegate: AnyObject {
    func categoryDidUpdate()
}

// MARK: - Custom Table View Cell
class CategoryTableViewCell: UITableViewCell {
    static let identifier = "CategoryTableViewCell"
    
    private let categoryImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .white
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .black
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .gray
        label.numberOfLines = 2
        return label
    }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowOpacity = 0.1
        view.layer.shadowRadius = 4
        return view
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCell() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(categoryImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(descriptionLabel)
        
        NSLayoutConstraint.activate([
            // Container view
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            // Category image
            categoryImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            categoryImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            categoryImageView.widthAnchor.constraint(equalToConstant: 60),
            categoryImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // Name label
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: categoryImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            // Description label
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: categoryImageView.trailingAnchor, constant: 12),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with category: Category) {
        nameLabel.text = category.name ?? "Unnamed Category"
      
        
        // Load image
        let imageUrl = category.imgpath ?? category.imgpath ?? ""
        loadImage(from: imageUrl)
    }
    
    private func loadImage(from urlString: String) {
        // Reset image
        categoryImageView.image = UIImage(systemName: "photo")
        
        guard !urlString.isEmpty, let url = URL(string: urlString) else {
            categoryImageView.image = UIImage(systemName: "photo.artframe")
            return
        }
        
        // Simple image loading (in production, consider using a proper image loading library)
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else {
                DispatchQueue.main.async {
                    self?.categoryImageView.image = UIImage(systemName: "photo.artframe")
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.categoryImageView.image = image
            }
        }.resume()
    }
}

// MARK: - Placeholder View Controllers (You'll need to implement these)
class AdminAddCategoryViewController: UIViewController {
    weak var delegate: CategoryManagementDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Add Category"
        
        // Add your implementation here
        // Remember to call delegate?.categoryDidUpdate() when category is added
    }
}


