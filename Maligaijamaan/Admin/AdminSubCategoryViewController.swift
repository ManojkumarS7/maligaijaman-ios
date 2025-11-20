//
//  AdminSubCategoryViewController.swift
//  Maligaijamaan
//
//  Created by mano on 16/06/25.
//

import UIKit
import Foundation

//// MARK: - SubCategory Model
struct SubCategory: Codable {
    let id: String?
    let name: String?
    let description: String?
    let imgpath: String?
    let categoryId: String?
    let deleteFlag: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, imgpath
        case categoryId = "category_id"
        case deleteFlag = "delete_flag"
    }
}

class AdminSubCategoryListViewController: UIViewController {
    
    // MARK: - Properties
    private var allCategories: [SubCategory] = []
    private var filteredCategories: [SubCategory] = []
    
    // MARK: - UI Components
    private lazy var searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.placeholder = "Search products..."
        searchBar.delegate = self
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        return searchBar
    }()
    
    private lazy var tableView: UITableView = {
        let tableView = UITableView()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(SubCategoryTableViewCell.self, forCellReuseIdentifier: "SubCategoryCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.separatorStyle = .singleLine
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return tableView
    }()
    
    private lazy var noDataLabel: UILabel = {
        let label = UILabel()
        label.text = "No products found."
        label.textAlignment = .center
        label.textColor = .gray
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        fetchSubCategories()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Refresh data when returning from detail screen
        fetchSubCategories()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(noDataLabel)
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            // Search Bar
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            // Table View
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // No Data Label
            noDataLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            noDataLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupNavigationBar() {
        title = "SubCategory"
        navigationController?.navigationBar.backgroundColor = .white
        navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.black]
        
        // Back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "chevron.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .systemBlue
        
        // Add button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addButtonTapped)
        )
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func addButtonTapped() {
        let addSubCategoryVC = AddSubCategoryViewController()
        navigationController?.pushViewController(addSubCategoryVC, animated: true)
    }
    
    // MARK: - Network Calls
    private func fetchSubCategories() {
        activityIndicator.startAnimating()
        
        guard let url = URL(string: "\(AppConfig.baseURL)api/subcategory_list.php") else {
            print("Invalid URL")
            activityIndicator.stopAnimating()
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                
                if let error = error {
                    print("Error: \(error)")
                    self?.showAlert(message: "Failed to fetch subcategories: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      httpResponse.statusCode == 200 else {
                    print("Invalid response")
                    self?.showAlert(message: "Failed to load products with invalid response")
                    return
                }
                
                guard let data = data else {
                    print("No data received")
                    self?.showAlert(message: "No data received from server")
                    return
                }
                
                do {
                    let subcategories = try JSONDecoder().decode([SubCategory].self, from: data)
                    
                    // Filter out deleted items (delete_flag != "0")
                    self?.allCategories = subcategories.filter { $0.deleteFlag == "0" }
                    self?.filteredCategories = self?.allCategories ?? []
                    self?.updateUI()
                } catch {
                    print("Decoding error: \(error)")
                    self?.showAlert(message: "Failed to parse data: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func updateUI() {
        tableView.reloadData()
        noDataLabel.isHidden = !filteredCategories.isEmpty
        tableView.isHidden = filteredCategories.isEmpty
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Search Functionality
    private func filterCategories(with searchText: String) {
        if searchText.isEmpty {
            filteredCategories = allCategories
        } else {
            filteredCategories = allCategories.filter { category in
                let name = category.name?.lowercased() ?? ""
                return name.contains(searchText.lowercased())
            }
        }
        updateUI()
    }
}

// MARK: - UITableViewDataSource
extension AdminSubCategoryListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SubCategoryCell", for: indexPath) as! SubCategoryTableViewCell
        let subcategory = filteredCategories[indexPath.row]
        cell.configure(with: subcategory)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension AdminSubCategoryListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let subcategory = filteredCategories[indexPath.row]
        let detailVC = AdminSubCategoryDetailViewController(
            subCategoryId: subcategory.id ?? "",
            name: subcategory.name ?? "Unnamed",
            description: subcategory.description ?? "No description available",
            imageUrl: subcategory.imgpath ?? "",
            categoryId: subcategory.categoryId ?? ""
        )
        
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UISearchBarDelegate
extension AdminSubCategoryListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filterCategories(with: searchText)
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - Custom Table View Cell
class SubCategoryTableViewCell: UITableViewCell {
    
    private lazy var categoryImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = UIColor.systemGray6
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var placeholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "photo")
        imageView.tintColor = .systemGray3
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCell() {
        contentView.addSubview(categoryImageView)
        contentView.addSubview(nameLabel)
        categoryImageView.addSubview(placeholderImageView)
        
        NSLayoutConstraint.activate([
            // Image View
            categoryImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            categoryImageView.widthAnchor.constraint(equalToConstant: 60),
            categoryImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // Placeholder Image View
            placeholderImageView.centerXAnchor.constraint(equalTo: categoryImageView.centerXAnchor),
            placeholderImageView.centerYAnchor.constraint(equalTo: categoryImageView.centerYAnchor),
            placeholderImageView.widthAnchor.constraint(equalToConstant: 24),
            placeholderImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Name Label
            nameLabel.leadingAnchor.constraint(equalTo: categoryImageView.trailingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func configure(with subcategory: SubCategory) {
        nameLabel.text = subcategory.name ?? "Unnamed Product"
        
        // Load image
        if let imageUrlString = subcategory.imgpath,
           !imageUrlString.isEmpty,
           let imageUrl = URL(string: imageUrlString) {
            loadImage(from: imageUrl)
        } else {
            showPlaceholder()
        }
    }
    
    private func loadImage(from url: URL) {
        // Reset to placeholder first
        showPlaceholder()
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data,
                  error == nil,
                  let image = UIImage(data: data) else {
                DispatchQueue.main.async {
                    self?.showPlaceholder()
                }
                return
            }
            
            DispatchQueue.main.async {
                self?.categoryImageView.image = image
                self?.placeholderImageView.isHidden = true
            }
        }.resume()
    }
    
    private func showPlaceholder() {
        categoryImageView.image = nil
        placeholderImageView.isHidden = false
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        categoryImageView.image = nil
        placeholderImageView.isHidden = false
        nameLabel.text = nil
    }
}
