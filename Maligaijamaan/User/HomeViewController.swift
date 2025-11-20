import UIKit
import CoreLocation

// Place this code in your HomeViewController

struct Offer: Codable {
    let id: String
    let name: String?
    let percentage: String
    let description: String?
    let categoryId: String?

    
    enum CodingKeys: String, CodingKey {
        case id, name, percentage, description
        case categoryId = "category_id"
    }
    
    // Computed property to safely get the name
    var displayName: String {
        return name ?? "Special Offer"
    }
    
    // Computed property to safely format percentage
    var displayPercentage: String {
        return "\(percentage)%"
    }
}
struct SearchResults {
    var products: [Product]
    var categories: [Category]
}

class HomeViewController: UIViewController {
    
    private let primaryGreen = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
    private let darkGreen = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
    private let accentOrange = UIColor(red: 255/255, green: 95/255, blue: 31/255, alpha: 1.0)
    
    var product: Product?
    
    private var categories: [Category] = []
    private var randomProducts: [Product] = []
    private var offers: [Offer] = []
    private var isSearching = false
    private var searchResults: SearchResults = SearchResults(products: [], categories: [])
    private var currentLocation: String = "Fetching location..."
    
    // Location Manager
    private let locationManager = CLLocationManager()
    
    // MARK: - Custom App Bar
    private let appBar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 48/255, green: 92/255, blue: 40/255, alpha: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "storefront.fill")
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let appNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Maligaijamaan"
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var profileButton: UIButton = {
        let btn = UIButton(type: .custom)
        btn.backgroundColor = .white
        btn.layer.cornerRadius = 20
        btn.layer.borderWidth = 1.5
        btn.layer.borderColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0).cgColor
        btn.addTarget(self, action: #selector(profileTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        
        // Default person icon
        let iconImage = UIImageView(image: UIImage(systemName: "person.fill"))
        iconImage.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        iconImage.contentMode = .scaleAspectFit
        iconImage.translatesAutoresizingMaskIntoConstraints = false
        iconImage.tag = 100 // Tag to identify icon
        btn.addSubview(iconImage)
        
        NSLayoutConstraint.activate([
            iconImage.centerXAnchor.constraint(equalTo: btn.centerXAnchor),
            iconImage.centerYAnchor.constraint(equalTo: btn.centerYAnchor),
            iconImage.widthAnchor.constraint(equalToConstant: 20),
            iconImage.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        return btn
    }()
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.showsVerticalScrollIndicator = false
        sv.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        return view
    }()
    
    // Location Bar
    private let locationBar: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let supportButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "headphones"), for: .normal)
        btn.setTitle(" Support", for: .normal)
        btn.tintColor = UIColor.white
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var locationButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "location.fill"), for: .normal)
        btn.setTitle(" Fetching location...", for: .normal)
        btn.tintColor = UIColor.white
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        btn.addTarget(self, action: #selector(locationTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // Enhanced Search Bar
    private let searchBarContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 48/255, green: 92/255, blue: 40/255, alpha: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Search products, categories..."
        sb.searchBarStyle = .minimal
        sb.layer.cornerRadius = 25
        sb.clipsToBounds = true
        sb.translatesAutoresizingMaskIntoConstraints = false
        return sb
    }()
    
    // Offers Collection View
    private lazy var offersCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 340, height: 200)
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.register(OfferCell.self, forCellWithReuseIdentifier: "OfferCell")
        cv.delegate = self
        cv.dataSource = self
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // Categories Section
    private let categoriesLabel: UILabel = {
        let label = UILabel()
        label.text = "Categories"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = UIColor(red: 33/255, green: 37/255, blue: 41/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var categoriesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 150, height: 150)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
        cv.delegate = self
        cv.dataSource = self
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // Products Section
    private let productsLabel: UILabel = {
        let label = UILabel()
        label.text = "Recommended Products"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = UIColor(red: 33/255, green: 37/255, blue: 41/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var productsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 180, height: 280)
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.register(HomeProductCell.self, forCellWithReuseIdentifier: "HomeProductCell")
        cv.delegate = self
        cv.dataSource = self
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // Search Results Table View
    private lazy var searchResultsTableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        tv.separatorStyle = .none
        tv.register(SearchResultCell.self, forCellReuseIdentifier: "SearchResultCell")
        tv.register(SectionHeaderView.self, forHeaderFooterViewReuseIdentifier: "SectionHeader")
        tv.delegate = self
        tv.dataSource = self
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
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupSearchBar()
        setupLocationManager()
        loadUserProfile()
        requestLocation()
        loadData()

    }
    
    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        
        // Add app bar
        view.addSubview(appBar)
        appBar.addSubview(logoImageView)
        appBar.addSubview(appNameLabel)
        appBar.addSubview(profileButton)
        
        view.addSubview(locationBar)
        locationBar.addSubview(supportButton)
        locationBar.addSubview(locationButton)
        
        view.addSubview(searchBarContainer)
        searchBarContainer.addSubview(searchBar)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        view.addSubview(searchResultsTableView)
        searchResultsTableView.isHidden = true
        
        view.addSubview(loadingIndicator)
        
        setupConstraints()
        setupContentView()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // App Bar
            appBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            appBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            appBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            appBar.heightAnchor.constraint(equalToConstant: 60),
            
            logoImageView.leadingAnchor.constraint(equalTo: appBar.leadingAnchor, constant: 16),
            logoImageView.centerYAnchor.constraint(equalTo: appBar.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 32),
            logoImageView.heightAnchor.constraint(equalToConstant: 32),
            
            appNameLabel.leadingAnchor.constraint(equalTo: logoImageView.trailingAnchor, constant: 12),
            appNameLabel.centerYAnchor.constraint(equalTo: appBar.centerYAnchor),
            
            profileButton.trailingAnchor.constraint(equalTo: appBar.trailingAnchor, constant: -16),
            profileButton.centerYAnchor.constraint(equalTo: appBar.centerYAnchor),
            profileButton.widthAnchor.constraint(equalToConstant: 40),
            profileButton.heightAnchor.constraint(equalToConstant: 40),
            
            // Location Bar
            locationBar.topAnchor.constraint(equalTo: appBar.bottomAnchor),
            locationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            locationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            locationBar.heightAnchor.constraint(equalToConstant: 40),
            
            supportButton.leadingAnchor.constraint(equalTo: locationBar.leadingAnchor, constant: 16),
            supportButton.centerYAnchor.constraint(equalTo: locationBar.centerYAnchor),
            
            locationButton.trailingAnchor.constraint(equalTo: locationBar.trailingAnchor, constant: -16),
            locationButton.centerYAnchor.constraint(equalTo: locationBar.centerYAnchor),
            
            // Search Bar Container
            searchBarContainer.topAnchor.constraint(equalTo: locationBar.bottomAnchor),
            searchBarContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBarContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBarContainer.heightAnchor.constraint(equalToConstant: 80),
            
            searchBar.leadingAnchor.constraint(equalTo: searchBarContainer.leadingAnchor, constant: 20),
            searchBar.trailingAnchor.constraint(equalTo: searchBarContainer.trailingAnchor, constant: -20),
            searchBar.centerYAnchor.constraint(equalTo: searchBarContainer.centerYAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 50),
            
            // Scroll View
            scrollView.topAnchor.constraint(equalTo: searchBarContainer.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Search Results Table View
            searchResultsTableView.topAnchor.constraint(equalTo: searchBarContainer.bottomAnchor),
            searchResultsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchResultsTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchResultsTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
    
    private func setupContentView() {
        contentView.addSubview(offersCollectionView)
        contentView.addSubview(categoriesLabel)
        contentView.addSubview(categoriesCollectionView)
        contentView.addSubview(productsLabel)
        contentView.addSubview(productsCollectionView)
        
        NSLayoutConstraint.activate([
            // Offers
            offersCollectionView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            offersCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            offersCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            offersCollectionView.heightAnchor.constraint(equalToConstant: 220),
            
            // Categories
            categoriesLabel.topAnchor.constraint(equalTo: offersCollectionView.bottomAnchor, constant: 30),
            categoriesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            categoriesLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            categoriesCollectionView.topAnchor.constraint(equalTo: categoriesLabel.bottomAnchor, constant: 16),
            categoriesCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            categoriesCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            categoriesCollectionView.heightAnchor.constraint(equalToConstant: 170),
            
            // Products
            productsLabel.topAnchor.constraint(equalTo: categoriesCollectionView.bottomAnchor, constant: 30),
            productsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            productsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            productsCollectionView.topAnchor.constraint(equalTo: productsLabel.bottomAnchor, constant: 16),
            productsCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            productsCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            productsCollectionView.heightAnchor.constraint(equalToConstant: 280),
            productsCollectionView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
        ])
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        
        if let textField = searchBar.value(forKey: "searchField") as? UITextField {
            textField.backgroundColor = .white
            textField.layer.cornerRadius = 25
            textField.clipsToBounds = true
            textField.textColor = .black
            textField.font = UIFont.systemFont(ofSize: 15, weight: .medium)
            
            textField.layer.shadowColor = UIColor.black.cgColor
            textField.layer.shadowOffset = CGSize(width: 0, height: 2)
            textField.layer.shadowRadius = 8
            textField.layer.shadowOpacity = 0.08
            textField.layer.masksToBounds = false
        }
    }
    
//    // MARK: - Location Setup
//    private func setupLocationManager() {
//        locationManager.delegate = self
//        locationManager.desiredAccuracy = kCLLocationAccuracyBest
//    }
//    
//    private func requestLocation() {
//        let status = CLLocationManager.authorizationStatus()
//        
//        switch status {
//        case .notDetermined:
//            locationManager.requestWhenInUseAuthorization()
//        case .authorizedWhenInUse, .authorizedAlways:
//            locationManager.requestLocation()
//        case .denied, .restricted:
//            updateLocationButton(with: "Location Access Denied")
//        @unknown default:
//            updateLocationButton(with: "Unknown Location")
//        }
//    }
    
//    private func updateLocationButton(with location: String) {
//        DispatchQueue.main.async { [weak self] in
//            self?.currentLocation = location
//            self?.locationButton.setTitle(" \(location)", for: .normal)
//        }
//    }
//    
//    private func reverseGeocodeLocation(_ location: CLLocation) {
//        let geocoder = CLGeocoder()
//        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
//            if let error = error {
//                print("Reverse geocoding error: \(error.localizedDescription)")
//                self?.updateLocationButton(with: "Location Unavailable")
//                return
//            }
//            
//            if let placemark = placemarks?.first {
//                var locationString = ""
//                
//                if let locality = placemark.locality {
//                    locationString = locality
//                }
//                
//                if let postalCode = placemark.postalCode {
//                    locationString += locationString.isEmpty ? postalCode : " \(postalCode)"
//                }
//                
//                if locationString.isEmpty {
//                    locationString = "Current Location"
//                }
//                
//                self?.updateLocationButton(with: locationString)
//            }
//        }
//    }
//    
    // MARK: - User Profile
    private func loadUserProfile() {
        // Check if user is logged in
        guard let userid = UserDefaults.standard.string(forKey: "user_id") else {
            // User not logged in - show default profile icon
            updateProfileButton(with: nil)
            return
        }
        
        // Fetch user profile directly
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/profile.php?id=\(userid)") else {
            updateProfileButton(with: nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                DispatchQueue.main.async {
                    self?.updateProfileButton(with: nil)
                }
                return
            }
            
            // Parse response and get name
            if let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
               let firstObject = jsonArray.first,
               let name = firstObject["name"] as? String {
                DispatchQueue.main.async {
                    self?.updateProfileButton(with: name)
                }
            } else if let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let name = jsonObject["name"] as? String {
                DispatchQueue.main.async {
                    self?.updateProfileButton(with: name)
                }
            } else {
                DispatchQueue.main.async {
                    self?.updateProfileButton(with: nil)
                }
            }
        }.resume()
    }
    
    private func updateProfileButton(with userName: String?) {
        // Remove existing subviews
        profileButton.subviews.forEach { $0.removeFromSuperview() }
        
        if let name = userName, !name.isEmpty {
            // Show first letter of username
            let initial = String(name.prefix(1)).uppercased()
            let label = UILabel()
            label.text = initial
            label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
            label.textColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
            label.textAlignment = .center
            label.translatesAutoresizingMaskIntoConstraints = false
            
            profileButton.addSubview(label)
            
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: profileButton.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: profileButton.centerYAnchor)
            ])
        } else {
            // Show person icon (default for not logged in)
            let iconImage = UIImageView(image: UIImage(systemName: "person.fill"))
            iconImage.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
            iconImage.contentMode = .scaleAspectFit
            iconImage.translatesAutoresizingMaskIntoConstraints = false
            
            profileButton.addSubview(iconImage)
            
            NSLayoutConstraint.activate([
                iconImage.centerXAnchor.constraint(equalTo: profileButton.centerXAnchor),
                iconImage.centerYAnchor.constraint(equalTo: profileButton.centerYAnchor),
                iconImage.widthAnchor.constraint(equalToConstant: 20),
                iconImage.heightAnchor.constraint(equalToConstant: 20)
            ])
        }
    }
    

    // MARK: - API Calls with Enhanced Error Handling

    private func fetchCategories(completion: @escaping (Result<[Category], Error>) -> Void) {
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/categorylist.php") else {
            print("❌ Invalid URL for categories")
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        print("🔄 Fetching categories from: \(url)")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Categories fetch error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response for categories")
                completion(.failure(NSError(domain: "Invalid Response", code: -1)))
                return
            }
            
            print("📡 Categories response status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No data received for categories")
                completion(.failure(NSError(domain: "No Data", code: -1)))
                return
            }
            
            print("📦 Categories data size: \(data.count) bytes")
            
            // Print raw response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 Categories raw response: \(jsonString.prefix(200))...")
            }
            
            do {
                let categories = try JSONDecoder().decode([Category].self, from: data)
                print("✅ Decoded \(categories.count) categories")
                let filtered = categories.filter { $0.delete_flag == "0" }
                print("✅ Filtered to \(filtered.count) active categories")
                completion(.success(filtered))
            } catch {
                print("❌ Categories decode error: \(error)")
                if let decodingError = error as? DecodingError {
                    switch decodingError {
                    case .keyNotFound(let key, let context):
                        print("Missing key: \(key.stringValue) - \(context.debugDescription)")
                    case .typeMismatch(let type, let context):
                        print("Type mismatch for type: \(type) - \(context.debugDescription)")
                    case .valueNotFound(let type, let context):
                        print("Value not found for type: \(type) - \(context.debugDescription)")
                    case .dataCorrupted(let context):
                        print("Data corrupted: \(context.debugDescription)")
                    @unknown default:
                        print("Unknown decoding error")
                    }
                }
                completion(.failure(error))
            }
        }.resume()
    }

    private func fetchRandomProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/productlist.php") else {
            print("❌ Invalid URL for products")
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        print("🔄 Fetching products from: \(url)")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Products fetch error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response for products")
                completion(.failure(NSError(domain: "Invalid Response", code: -1)))
                return
            }
            
            print("📡 Products response status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No data received for products")
                completion(.failure(NSError(domain: "No Data", code: -1)))
                return
            }
            
            print("📦 Products data size: \(data.count) bytes")
            
            // Print raw response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 Products raw response: \(jsonString.prefix(200))...")
            }
            
            do {
                let products = try JSONDecoder().decode([Product].self, from: data)
                print("✅ Decoded \(products.count) products")
                let filtered = products.filter { $0.delete_flag == "0" }
                print("✅ Filtered to \(filtered.count) active products")
                let shuffled = filtered.shuffled()
                let limited = Array(shuffled.prefix(10))
                print("✅ Limited to \(limited.count) random products")
                completion(.success(limited))
            } catch {
                print("❌ Products decode error: \(error)")
                if let decodingError = error as? DecodingError {
                    switch decodingError {
                    case .keyNotFound(let key, let context):
                        print("Missing key: \(key.stringValue) - \(context.debugDescription)")
                    case .typeMismatch(let type, let context):
                        print("Type mismatch for type: \(type) - \(context.debugDescription)")
                    case .valueNotFound(let type, let context):
                        print("Value not found for type: \(type) - \(context.debugDescription)")
                    case .dataCorrupted(let context):
                        print("Data corrupted: \(context.debugDescription)")
                    @unknown default:
                        print("Unknown decoding error")
                    }
                }
                completion(.failure(error))
            }
        }.resume()
    }

    private func fetchOffers(completion: @escaping (Result<[Offer], Error>) -> Void) {
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/offer_list.php") else {
            print("❌ Invalid URL for offers")
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        print("🔄 Fetching offers from: \(url)")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Offers fetch error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response for offers")
                completion(.failure(NSError(domain: "Invalid Response", code: -1)))
                return
            }
            
            print("📡 Offers response status: \(httpResponse.statusCode)")
            
            guard let data = data else {
                print("❌ No data received for offers")
                completion(.failure(NSError(domain: "No Data", code: -1)))
                return
            }
            
            print("📦 Offers data size: \(data.count) bytes")
            
            // Print raw response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 Offers raw response: \(jsonString.prefix(500))...")
            }
            
            do {
                let offers = try JSONDecoder().decode([Offer].self, from: data)
                print("✅ Decoded \(offers.count) offers")
                
                let validOffers = offers.filter { offer in
                    let hasValidName = offer.name != nil && offer.name != "null" && offer.name != ""
                    let hasValidPercentage = offer.percentage != "0" && !offer.percentage.isEmpty
                    print("Offer: \(offer.name ?? "nil") - \(offer.percentage)% - Valid: \(hasValidName && hasValidPercentage)")
                    return hasValidName && hasValidPercentage
                }
                
                print("✅ Filtered to \(validOffers.count) valid offers")
                completion(.success(validOffers))
            } catch {
                print("❌ Offers decode error: \(error)")
                if let decodingError = error as? DecodingError {
                    switch decodingError {
                    case .keyNotFound(let key, let context):
                        print("Missing key: \(key.stringValue) - \(context.debugDescription)")
                    case .typeMismatch(let type, let context):
                        print("Type mismatch for type: \(type) - \(context.debugDescription)")
                    case .valueNotFound(let type, let context):
                        print("Value not found for type: \(type) - \(context.debugDescription)")
                    case .dataCorrupted(let context):
                        print("Data corrupted: \(context.debugDescription)")
                    @unknown default:
                        print("Unknown decoding error")
                    }
                }
                // Return empty array instead of failing for offers
                print("⚠️ Returning empty offers array due to error")
                completion(.success([]))
            }
        }.resume()
    }

    // MARK: - Enhanced loadData with better error handling
    private func loadData() {
        print("🚀 Starting data load...")
        loadingIndicator.startAnimating()
        
        let group = DispatchGroup()
        var categoriesLoaded = false
        var productsLoaded = false
        var offersLoaded = false
        
        group.enter()
        fetchCategories { [weak self] result in
            switch result {
            case .success(let categories):
                print("✅ Categories loaded successfully: \(categories.count) items")
                self?.categories = categories
                categoriesLoaded = true
                DispatchQueue.main.async {
                    self?.categoriesCollectionView.reloadData()
                }
            case .failure(let error):
                print("❌ Categories failed to load: \(error.localizedDescription)")
            }
            group.leave()
        }
        
        group.enter()
        fetchRandomProducts { [weak self] result in
            switch result {
            case .success(let products):
                print("✅ Products loaded successfully: \(products.count) items")
                self?.randomProducts = products
                productsLoaded = true
                DispatchQueue.main.async {
                    self?.productsCollectionView.reloadData()
                }
            case .failure(let error):
                print("❌ Products failed to load: \(error.localizedDescription)")
            }
            group.leave()
        }
        
        group.enter()
        fetchOffers { [weak self] result in
            switch result {
            case .success(let offers):
                print("✅ Offers loaded successfully: \(offers.count) items")
                self?.offers = offers
                offersLoaded = true
                DispatchQueue.main.async {
                    self?.offersCollectionView.reloadData()
                }
            case .failure(let error):
                print("❌ Offers failed to load: \(error.localizedDescription)")
            }
            group.leave()
        }
        
        group.notify(queue: .main) { [weak self] in
            self?.loadingIndicator.stopAnimating()
            print("🏁 Data loading complete")
            print("   Categories: \(categoriesLoaded ? "✅" : "❌")")
            print("   Products: \(productsLoaded ? "✅" : "❌")")
            print("   Offers: \(offersLoaded ? "✅" : "❌")")
            
            if !categoriesLoaded && !productsLoaded && !offersLoaded {
                // Show alert to user
                let alert = UIAlertController(
                    title: "Connection Error",
                    message: "Unable to load data. Please check your internet connection and try again.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in
                    self?.loadData()
                })
                alert.addAction(UIAlertAction(title: "OK", style: .cancel))
                self?.present(alert, animated: true)
            }
        }
    }


    private func searchProductsAndCategories(query: String, completion: @escaping (Result<SearchResults, Error>) -> Void) {
        guard !query.isEmpty else {
            completion(.success(SearchResults(products: [], categories: [])))
            return
        }
        
        var results = SearchResults(products: [], categories: [])
        let group = DispatchGroup()
        
        group.enter()
        fetchRandomProducts { result in
            if case .success(let products) = result {
                results.products = products.filter {
                    $0.name.lowercased().contains(query.lowercased()) ||
                    ($0.description.lowercased().contains(query.lowercased()) ?? false)
                }
            }
            group.leave()
        }
        
        group.enter()
        fetchCategories { result in
            if case .success(let categories) = result {
                results.categories = categories.filter {
                    $0.name.lowercased().contains(query.lowercased())
                }
            }
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion(.success(results))
        }
    }
    
    // MARK: - Actions
    @objc private func profileTapped() {
        let profileVC = ProfileOptionsViewController()
        navigationController?.pushViewController(profileVC, animated: true)
    }
    
    @objc private func locationTapped() {
        // Request location again or show location picker
        requestLocation()
    }
}

extension HomeViewController: CLLocationManagerDelegate {
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        
        switch status {
        case .notDetermined:
            // Request permission if not determined
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            // Start getting location updates
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            updateLocationButton(with: "Location Access Denied")
        @unknown default:
            updateLocationButton(with: "Unknown Location")
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // Stop updating to save battery (we only need one update)
        locationManager.stopUpdatingLocation()
        
        guard let location = locations.last else {
            updateLocationButton(with: "Location Unavailable")
            return
        }
        
        // Reverse geocode the location
        reverseGeocodeLocation(location)
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location Manager Error: \(error.localizedDescription)")
        
        // Stop updating on error
        locationManager.stopUpdatingLocation()
        
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                updateLocationButton(with: "Location Access Denied")
            case .network:
                updateLocationButton(with: "Network Error")
            case .locationUnknown:
                updateLocationButton(with: "Location Unknown")
            default:
                updateLocationButton(with: "Location Error")
            }
        } else {
            updateLocationButton(with: "Location Error")
        }
    }
}

extension HomeViewController {
    
    func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        // Add timeout for location updates
        locationManager.distanceFilter = kCLDistanceFilterNone
    }
    
    func requestLocation() {
        // Update button to show loading state
        updateLocationButton(with: "Fetching location...")
        
        let status = CLLocationManager.authorizationStatus()
        
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            // Use startUpdatingLocation instead of requestLocation
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            updateLocationButton(with: "Location Access Denied")
            showLocationPermissionAlert()
        @unknown default:
            updateLocationButton(with: "Unknown Location")
        }
    }
    
    func updateLocationButton(with location: String) {
        DispatchQueue.main.async { [weak self] in
            self?.currentLocation = location
            self?.locationButton.setTitle(" \(location)", for: .normal)
        }
    }
    
    func reverseGeocodeLocation(_ location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            if let error = error {
                print("Reverse geocoding error: \(error.localizedDescription)")
                self?.updateLocationButton(with: "Location Unavailable")
                return
            }
            
            guard let placemark = placemarks?.first else {
                self?.updateLocationButton(with: "Location Not Found")
                return
            }
            
            // Build location string similar to Flutter implementation
            var locationString = ""
            var pincode = ""
            
            if let locality = placemark.locality {
                locationString = locality
            } else if let subAdministrativeArea = placemark.subAdministrativeArea {
                locationString = subAdministrativeArea
            }
            
            if let postalCode = placemark.postalCode {
                pincode = postalCode
            }
            
            // Combine city and pincode if both available
            if !locationString.isEmpty && !pincode.isEmpty {
                locationString = "\(locationString), \(pincode)"
            } else if locationString.isEmpty && !pincode.isEmpty {
                locationString = pincode
            } else if locationString.isEmpty {
                locationString = "Current Location"
            }
            
            self?.updateLocationButton(with: locationString)
        }
    }
    
    // Show alert when location permission is denied
    private func showLocationPermissionAlert() {
        let alert = UIAlertController(
            title: "Location Access Required",
            message: "Please enable location access in Settings to see your current location.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsUrl)
            }
        })
        
        present(alert, animated: true)
    }
}

//// MARK: - Location Button Action
//extension HomeViewController {
//    
//    @objc func locationTapped() {
//        // Retry fetching location when button is tapped
//        requestLocation()
//    }
//}

// MARK: - UISearchBarDelegate
extension HomeViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            isSearching = false
            searchResultsTableView.isHidden = true
            scrollView.isHidden = false
        } else {
            isSearching = true
            searchResultsTableView.isHidden = false
            scrollView.isHidden = true
            
            searchProductsAndCategories(query: searchText) { [weak self] result in
                if case .success(let results) = result {
                    self?.searchResults = results
                    DispatchQueue.main.async {
                        self?.searchResultsTableView.reloadData()
                    }
                }
            }
        }
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        isSearching = false
        searchResultsTableView.isHidden = true
        scrollView.isHidden = false
    }
}

// MARK: - UICollectionViewDelegate & DataSource
extension HomeViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == offersCollectionView {
            return offers.count
        } else if collectionView == categoriesCollectionView {
            return categories.count
        } else {
            return randomProducts.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == offersCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OfferCell", for: indexPath) as! OfferCell
            cell.configure(with: offers[indexPath.item])
            return cell
        } else if collectionView == categoriesCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.configure(with: categories[indexPath.item])
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeProductCell", for: indexPath) as! HomeProductCell
            cell.configure(with: randomProducts[indexPath.item])
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == categoriesCollectionView {
            let category = categories[indexPath.item]
            let productListVC = ProductListViewController(categoryId: category.id, categoryName: category.name)
            navigationController?.pushViewController(productListVC, animated: true)
        } else if collectionView == productsCollectionView {
            let product = randomProducts[indexPath.item]
            let checkoutVC = CheckoutViewController(
                productId: product.id,
                productName: product.name,
                productPrice: Double(product.price) ?? 0.0,
                quantity: 1,
                imageUrl: product.image_path!,
                description: product.description
            )
            navigationController?.pushViewController(checkoutVC, animated: true)
        } else if collectionView == offersCollectionView {
            let offer = offers[indexPath.item]
            let offerVC = OfferViewController(offer: offer)
            navigationController?.pushViewController(offerVC, animated: true)
        }
    }
}

// MARK: - UITableViewDelegate & DataSource
extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return searchResults.categories.count
        } else {
            return searchResults.products.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SearchResultCell", for: indexPath) as! SearchResultCell
        
        if indexPath.section == 0 {
            let category = searchResults.categories[indexPath.row]
            cell.configure(with: category)
        } else {
            let product = searchResults.products[indexPath.row]
            cell.configure(with: product)
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SectionHeader") as! SectionHeaderView
        
        if section == 0 && !searchResults.categories.isEmpty {
            header.configure(with: "Categories")
        } else if section == 1 && !searchResults.products.isEmpty {
            header.configure(with: "Products")
        }
        
        return header
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 && searchResults.categories.isEmpty {
            return 0
        }
        if section == 1 && searchResults.products.isEmpty {
            return 0
        }
        return 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 0 {
            let category = searchResults.categories[indexPath.row]
            let productListVC = ProductListViewController(categoryId: category.id, categoryName: category.name)
            navigationController?.pushViewController(productListVC, animated: true)
        } else {
            let product = searchResults.products[indexPath.row]
            let checkoutVC = CheckoutViewController(
                productId: product.id,
                productName: product.name,
                productPrice: Double(product.price) ?? 0.0,
                quantity: 1,
                imageUrl: product.image_path!,
                description: product.description
            )
            navigationController?.pushViewController(checkoutVC, animated: true)
        }
    }
}
class OfferCell: UICollectionViewCell {
    private let gradientLayer = CAGradientLayer()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        label.numberOfLines = 2
        label.textColor = UIColor.white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let percentageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 48, weight: .black)
        label.textColor = UIColor.white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 8, weight: .medium)
        label.textColor = UIColor.white
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var detailButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("View Details", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        btn.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "offers")
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 14
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 235/255, blue: 205/255, alpha: 1.0)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.text = "OFFER"
        label.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        label.textColor = UIColor(red: 230/255, green: 138/255, blue: 92/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)
        containerView.addSubview(nameLabel)
        containerView.addSubview(percentageLabel)
        containerView.addSubview(descriptionLabel)
        containerView.addSubview(detailButton)
        containerView.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            badgeView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            badgeView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            badgeView.heightAnchor.constraint(equalToConstant: 24),
            
            badgeLabel.topAnchor.constraint(equalTo: badgeView.topAnchor, constant: 4),
            badgeLabel.leadingAnchor.constraint(equalTo: badgeView.leadingAnchor, constant: 10),
            badgeLabel.trailingAnchor.constraint(equalTo: badgeView.trailingAnchor, constant: -10),
            badgeLabel.bottomAnchor.constraint(equalTo: badgeView.bottomAnchor, constant: -4),
            
            nameLabel.topAnchor.constraint(equalTo: badgeView.bottomAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            nameLabel.widthAnchor.constraint(equalToConstant: 160),
            
            percentageLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            percentageLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            
            descriptionLabel.topAnchor.constraint(equalTo: percentageLabel.bottomAnchor, constant: 6),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            descriptionLabel.widthAnchor.constraint(equalToConstant: 150),
            
            detailButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            detailButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -20),
            detailButton.widthAnchor.constraint(equalToConstant: 110),
            detailButton.heightAnchor.constraint(equalToConstant: 36),
            
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 30),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -30),
            imageView.widthAnchor.constraint(equalToConstant: 130),
        ])
        
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 12
        containerView.layer.shadowOpacity = 0.08
    }
    
    func configure(with offer: Offer) {
        nameLabel.text = offer.name!.uppercased()
        percentageLabel.text = "\(offer.percentage)%"
        descriptionLabel.text = offer.description ?? "Special Offer"
    }
}
class HomeProductCell: UICollectionViewCell {
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 255/255, green: 255/255, blue: 255/255, alpha: 1.0).cgColor,
            UIColor(red: 250/255, green: 251/255, blue: 252/255, alpha: 1.0).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.cornerRadius = 24
        return gradient
    }()
    
    private let imageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 252/255, alpha: 1.0)
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 20
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let favoriteButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.95)
        btn.setImage(UIImage(systemName: "heart.fill"), for: .normal)
        btn.tintColor = UIColor(red: 255/255, green: 107/255, blue: 107/255, alpha: 1.0)
        btn.layer.cornerRadius = 18
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOffset = CGSize(width: 0, height: 2)
        btn.layer.shadowRadius = 8
        btn.layer.shadowOpacity = 0.1
        return btn
    }()
    
    private let discountBadge: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 69/255, blue: 58/255, alpha: 1.0)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let discountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        label.textColor = .white
        label.text = "20% OFF"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        label.textColor = UIColor(red: 28/255, green: 32/255, blue: 38/255, alpha: 1.0)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let ratingStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let starImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "star.fill")
        iv.tintColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = UIColor(red: 100/255, green: 116/255, blue: 139/255, alpha: 1.0)
        label.text = "4.8"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let reviewsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .regular)
        label.textColor = UIColor(red: 148/255, green: 163/255, blue: 184/255, alpha: 1.0)
        label.text = "(124)"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceContainerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let addButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        btn.setImage(UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)), for: .normal)
        btn.tintColor = .white
        btn.layer.cornerRadius = 20
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let shimmerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupAnimations()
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
        imageContainerView.addSubview(imageView)
        imageContainerView.addSubview(shimmerView)
        imageContainerView.addSubview(favoriteButton)
        imageContainerView.addSubview(discountBadge)
        discountBadge.addSubview(discountLabel)
        
        containerView.addSubview(nameLabel)
        containerView.addSubview(ratingStackView)
        ratingStackView.addArrangedSubview(starImageView)
        ratingStackView.addArrangedSubview(ratingLabel)
        ratingStackView.addArrangedSubview(reviewsLabel)
        
        containerView.addSubview(priceContainerView)
        priceContainerView.addSubview(priceLabel)
        priceContainerView.addSubview(addButton)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            imageContainerView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            imageContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            imageContainerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            imageContainerView.heightAnchor.constraint(equalToConstant: 160),
            
            imageView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            shimmerView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            
            favoriteButton.topAnchor.constraint(equalTo: imageContainerView.topAnchor, constant: 10),
            favoriteButton.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor, constant: -10),
            favoriteButton.widthAnchor.constraint(equalToConstant: 36),
            favoriteButton.heightAnchor.constraint(equalToConstant: 36),
            
            discountBadge.topAnchor.constraint(equalTo: imageContainerView.topAnchor, constant: 10),
            discountBadge.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor, constant: 10),
            discountBadge.heightAnchor.constraint(equalToConstant: 24),
            
            discountLabel.topAnchor.constraint(equalTo: discountBadge.topAnchor, constant: 4),
            discountLabel.leadingAnchor.constraint(equalTo: discountBadge.leadingAnchor, constant: 8),
            discountLabel.trailingAnchor.constraint(equalTo: discountBadge.trailingAnchor, constant: -8),
            discountLabel.bottomAnchor.constraint(equalTo: discountBadge.bottomAnchor, constant: -4),
            
            nameLabel.topAnchor.constraint(equalTo: imageContainerView.bottomAnchor, constant: 7),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            ratingStackView.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 5),
            ratingStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            
            starImageView.widthAnchor.constraint(equalToConstant: 3),
            starImageView.heightAnchor.constraint(equalToConstant: 14),
            
            priceContainerView.topAnchor.constraint(equalTo: ratingStackView.bottomAnchor, constant: 10),
            priceContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            priceContainerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            priceContainerView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            priceContainerView.heightAnchor.constraint(equalToConstant: 40),
            
            priceLabel.centerYAnchor.constraint(equalTo: priceContainerView.centerYAnchor),
            priceLabel.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor),
            
            addButton.centerYAnchor.constraint(equalTo: priceContainerView.centerYAnchor),
            addButton.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor),
            addButton.widthAnchor.constraint(equalToConstant: 40),
            addButton.heightAnchor.constraint(equalToConstant: 40),
        ])
        
        // Enhanced shadow
        containerView.layer.shadowColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.1).cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 8)
        containerView.layer.shadowRadius = 20
        containerView.layer.shadowOpacity = 1.0
        
        // Add button shadow
        addButton.layer.shadowColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 0.4).cgColor
        addButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        addButton.layer.shadowRadius = 12
        addButton.layer.shadowOpacity = 1.0
    }
    
    private func setupAnimations() {
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        favoriteButton.addTarget(self, action: #selector(favoriteButtonTapped), for: .touchUpInside)
        
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
//        containerView.addGestureRecognizer(tapGesture)
    }
    
    @objc private func addButtonTapped() {
        UIView.animate(withDuration: 0.1, animations: {
            self.addButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.addButton.transform = .identity
            }
        }
        
        // Create and animate checkmark
        let checkmark = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        checkmark.tintColor = UIColor(red: 34/255, green: 197/255, blue: 94/255, alpha: 1.0)
        checkmark.frame = CGRect(x: addButton.frame.midX - 15, y: addButton.frame.midY - 15, width: 30, height: 30)
        checkmark.alpha = 0
        checkmark.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        containerView.addSubview(checkmark)
        
        UIView.animate(withDuration: 0.3, delay: 0.1, options: .curveEaseOut, animations: {
            checkmark.alpha = 1
            checkmark.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            checkmark.frame.origin.y -= 30
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0.3, options: .curveEaseIn, animations: {
                checkmark.alpha = 0
            }) { _ in
                checkmark.removeFromSuperview()
            }
        }
    }
    
    @objc private func favoriteButtonTapped() {
        UIView.animate(withDuration: 0.2, animations: {
            self.favoriteButton.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.favoriteButton.transform = .identity
            }
        }
    }
    
    @objc private func cellTapped() {
        UIView.animate(withDuration: 0.1, animations: {
            self.containerView.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.containerView.transform = .identity
            }
        }
    }
    
    func configure(with product: Product) {
        nameLabel.text = product.name
        priceLabel.text = "₹\(product.price)"
        
        shimmerView.isHidden = false
        addShimmerAnimation()
        
        if let url = URL(string: product.image_path!) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.shimmerView.isHidden = true
                        self?.shimmerView.layer.removeAllAnimations()
                        
                        self?.imageView.alpha = 0
                        self?.imageView.image = image
                        UIView.animate(withDuration: 0.3) {
                            self?.imageView.alpha = 1
                        }
                    }
                }
            }.resume()
        }
    }
    
    private func addShimmerAnimation() {
        let light = UIColor.white.withAlphaComponent(0.5).cgColor
        let dark = UIColor.white.withAlphaComponent(0.2).cgColor
        
        let gradient = CAGradientLayer()
        gradient.colors = [dark, light, dark]
        gradient.frame = CGRect(x: -shimmerView.bounds.width, y: 0, width: shimmerView.bounds.width * 3, height: shimmerView.bounds.height)
        gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradient.locations = [0.0, 0.5, 1.0]
        
        shimmerView.layer.mask = gradient
        
        let animation = CABasicAnimation(keyPath: "locations")
        animation.fromValue = [0.0, 0.0, 0.25]
        animation.toValue = [0.75, 1.0, 1.0]
        animation.duration = 1.5
        animation.repeatCount = .infinity
        gradient.add(animation, forKey: "shimmer")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        shimmerView.layer.removeAllAnimations()
        shimmerView.isHidden = true
    }
}

// MARK: - Enhanced Attractive Category Cell
class CategoryCell: UICollectionViewCell {
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 24
        view.layer.masksToBounds = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 24
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let gradientOverlay: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.black.withAlphaComponent(0.0).cgColor,
            UIColor.black.withAlphaComponent(0.7).cgColor
        ]
        gradient.locations = [0.6, 1.0]
        gradient.cornerRadius = 24
        return gradient
    }()
    
    private let shimmerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 240/255, green: 242/255, blue: 245/255, alpha: 1.0)
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderWidth = 1.5
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        return view
    }()
    
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.tintColor = .white
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        label.textColor = .white
        label.numberOfLines = 2
        label.textAlignment = .left
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 2)
        label.layer.shadowOpacity = 0.5
        label.layer.shadowRadius = 4
        return label
    }()
    
    private let countBadge: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1.0)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()
    
    private let countLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        label.textColor = .white
        label.text = "12"
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let highlightBorder: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 24
        view.layer.borderWidth = 3
        view.layer.borderColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0).cgColor
        view.alpha = 0
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let sparkleView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "sparkles")
        iv.tintColor = UIColor(red: 255/255, green: 193/255, blue: 7/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
        iv.alpha = 0
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    // Color shadow layer
    private let colorShadowLayer = CALayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupAnimations()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(shimmerView)
        containerView.addSubview(imageView)
        containerView.addSubview(iconContainerView)
        iconContainerView.addSubview(iconImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(countBadge)
        countBadge.addSubview(countLabel)
        containerView.addSubview(highlightBorder)
        containerView.addSubview(sparkleView)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            shimmerView.topAnchor.constraint(equalTo: containerView.topAnchor),
            shimmerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            shimmerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            shimmerView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            iconContainerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            iconContainerView.bottomAnchor.constraint(equalTo: nameLabel.topAnchor, constant: -8),
            iconContainerView.widthAnchor.constraint(equalToConstant: 40),
            iconContainerView.heightAnchor.constraint(equalToConstant: 40),
            
            iconImageView.centerXAnchor.constraint(equalTo: iconContainerView.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            nameLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            
            countBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            countBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            countBadge.heightAnchor.constraint(equalToConstant: 24),
            countBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 32),
            
            countLabel.topAnchor.constraint(equalTo: countBadge.topAnchor, constant: 4),
            countLabel.leadingAnchor.constraint(equalTo: countBadge.leadingAnchor, constant: 8),
            countLabel.trailingAnchor.constraint(equalTo: countBadge.trailingAnchor, constant: -8),
            countLabel.bottomAnchor.constraint(equalTo: countBadge.bottomAnchor, constant: -4),
            
            highlightBorder.topAnchor.constraint(equalTo: containerView.topAnchor),
            highlightBorder.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            highlightBorder.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            highlightBorder.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            sparkleView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            sparkleView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            sparkleView.widthAnchor.constraint(equalToConstant: 24),
            sparkleView.heightAnchor.constraint(equalToConstant: 24),
        ])
        
        // Setup color shadow layer
        colorShadowLayer.cornerRadius = 24
        colorShadowLayer.shadowOffset = CGSize(width: 0, height: 12)
        colorShadowLayer.shadowRadius = 28
        colorShadowLayer.shadowOpacity = 0.4
        containerView.layer.insertSublayer(colorShadowLayer, at: 0)
        
        // Add badge shadow
        countBadge.layer.shadowColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 0.5).cgColor
        countBadge.layer.shadowOffset = CGSize(width: 0, height: 4)
        countBadge.layer.shadowRadius = 8
        countBadge.layer.shadowOpacity = 1.0
        
        // Add icon glow
        iconContainerView.layer.shadowColor = UIColor.white.cgColor
        iconContainerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        iconContainerView.layer.shadowRadius = 8
        iconContainerView.layer.shadowOpacity = 0.6
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientOverlay.frame = imageView.bounds
        if gradientOverlay.superlayer == nil {
            imageView.layer.addSublayer(gradientOverlay)
        }
        
        // Update color shadow frame
        colorShadowLayer.frame = containerView.bounds
        colorShadowLayer.shadowPath = UIBezierPath(roundedRect: containerView.bounds, cornerRadius: 24).cgPath
    }
    
    private func setupAnimations() {
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cellTapped))
//        containerView.addGestureRecognizer(tapGesture)
        
        // Add subtle floating animation
//        addFloatingAnimation()
    }
    
    private func addFloatingAnimation() {
        let animation = CABasicAnimation(keyPath: "transform.translation.y")
        animation.fromValue = -2
        animation.toValue = 2
        animation.duration = 2.5
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        containerView.layer.add(animation, forKey: "floating")
    }
    
    @objc private func cellTapped() {
        // Scale down animation
        UIView.animate(withDuration: 0.15, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: []) {
            self.containerView.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            self.highlightBorder.alpha = 1
        } completion: { _ in
            // Scale back with bounce
            UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 1.0, options: []) {
                self.containerView.transform = .identity
            }
            
            UIView.animate(withDuration: 0.3, delay: 0.1) {
                self.highlightBorder.alpha = 0
            }
        }
        
        // Sparkle animation
        sparkleView.alpha = 1
        sparkleView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5).rotated(by: -.pi / 4)
        
        UIView.animateKeyframes(withDuration: 0.8, delay: 0, options: []) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.4) {
                self.sparkleView.transform = CGAffineTransform(scaleX: 1.2, y: 1.2).rotated(by: .pi / 4)
            }
            UIView.addKeyframe(withRelativeStartTime: 0.4, relativeDuration: 0.3) {
                self.sparkleView.transform = CGAffineTransform(scaleX: 1.0, y: 1.0).rotated(by: .pi / 2)
            }
            UIView.addKeyframe(withRelativeStartTime: 0.6, relativeDuration: 0.4) {
                self.sparkleView.alpha = 0
                self.sparkleView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5).rotated(by: .pi)
            }
        }
        
        // Icon pulse
        UIView.animate(withDuration: 0.2, delay: 0.1, options: [.curveEaseOut]) {
            self.iconContainerView.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
        } completion: { _ in
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 1.0) {
                self.iconContainerView.transform = .identity
            }
        }
    }
    
    func configure(with category: Category, itemCount: Int? = nil) {
        nameLabel.text = category.name
        
        // Show count badge if provided
        if let count = itemCount {
            countBadge.isHidden = false
            countLabel.text = "\(count)"
        } else {
            countBadge.isHidden = true
        }
        
        // Set category icon and color shadow based on name
        let categoryColor = setCategoryIcon(for: category.name)
        updateColorShadow(with: categoryColor)
        
        shimmerView.isHidden = false
        addShimmerAnimation()
        
        if let url = URL(string: category.imgpath) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.shimmerView.isHidden = true
                        self?.shimmerView.layer.removeAllAnimations()
                        
                        self?.imageView.alpha = 0
                        self?.imageView.image = image
                        
                        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseOut) {
                            self?.imageView.alpha = 1
                        }
                        
                        // Animate icon entrance
                        self?.iconContainerView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                        self?.iconContainerView.alpha = 0
                        UIView.animate(withDuration: 0.5, delay: 0.2, usingSpringWithDamping: 0.6, initialSpringVelocity: 1.0) {
                            self?.iconContainerView.transform = .identity
                            self?.iconContainerView.alpha = 1
                        }
                    }
                }
            }.resume()
        }
    }
    
    private func setCategoryIcon(for categoryName: String) -> UIColor {
        let iconName: String
        let shadowColor: UIColor
        let lowerName = categoryName.lowercased()
        
        if lowerName.contains("vegetable") || lowerName.contains("veggies") {
            iconName = "carrot.fill"
            shadowColor = UIColor(red: 34/255, green: 197/255, blue: 94/255, alpha: 1.0) // Green
        } else if lowerName.contains("fruit") {
            iconName = "apple.logo"
            shadowColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1.0) // Red
        } else if lowerName.contains("dairy") || lowerName.contains("milk") {
            iconName = "drop.fill"
            shadowColor = UIColor(red: 59/255, green: 130/255, blue: 246/255, alpha: 1.0) // Blue
        } else if lowerName.contains("meat") || lowerName.contains("chicken") {
            iconName = "flame.fill"
            shadowColor = UIColor(red: 249/255, green: 115/255, blue: 22/255, alpha: 1.0) // Orange
        } else if lowerName.contains("bakery") || lowerName.contains("bread") {
            iconName = "birthday.cake.fill"
            shadowColor = UIColor(red: 236/255, green: 72/255, blue: 153/255, alpha: 1.0) // Pink
        } else if lowerName.contains("snack") {
            iconName = "bag.fill"
            shadowColor = UIColor(red: 168/255, green: 85/255, blue: 247/255, alpha: 1.0) // Purple
        } else if lowerName.contains("beverage") || lowerName.contains("drink") {
            iconName = "cup.and.saucer.fill"
            shadowColor = UIColor(red: 20/255, green: 184/255, blue: 166/255, alpha: 1.0) // Teal
        } else if lowerName.contains("frozen") {
            iconName = "snowflake"
            shadowColor = UIColor(red: 96/255, green: 165/255, blue: 250/255, alpha: 1.0) // Light Blue
        } else {
            iconName = "cart.fill"
            shadowColor = UIColor(red: 245/255, green: 158/255, blue: 11/255, alpha: 1.0) // Amber
        }
        
        iconImageView.image = UIImage(systemName: iconName)
        return shadowColor
    }
    
    private func updateColorShadow(with color: UIColor) {
        colorShadowLayer.shadowColor = color.cgColor
        
        // Animate shadow color change
        let animation = CABasicAnimation(keyPath: "shadowColor")
        animation.fromValue = colorShadowLayer.shadowColor
        animation.toValue = color.cgColor
        animation.duration = 0.3
        colorShadowLayer.add(animation, forKey: "shadowColorAnimation")
    }
    
    private func addShimmerAnimation() {
        let light = UIColor.white.withAlphaComponent(0.3).cgColor
        let dark = UIColor(red: 240/255, green: 242/255, blue: 245/255, alpha: 1.0).cgColor
        
        let gradient = CAGradientLayer()
        gradient.colors = [dark, light, dark]
        gradient.frame = CGRect(x: -shimmerView.bounds.width, y: 0, width: shimmerView.bounds.width * 3, height: shimmerView.bounds.height)
        gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradient.locations = [0.0, 0.5, 1.0]
        
        shimmerView.layer.mask = gradient
        
        let animation = CABasicAnimation(keyPath: "locations")
        animation.fromValue = [0.0, 0.0, 0.25]
        animation.toValue = [0.75, 1.0, 1.0]
        animation.duration = 1.5
        animation.repeatCount = .infinity
        gradient.add(animation, forKey: "shimmer")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        shimmerView.layer.removeAllAnimations()
        shimmerView.isHidden = true
        iconImageView.image = nil
        countBadge.isHidden = true
        iconContainerView.alpha = 1
        iconContainerView.transform = .identity
    }
}



// MARK: - Enhanced Search Result Cell
class SearchResultCell: UITableViewCell {
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let cellImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = UIColor(red: 33/255, green: 37/255, blue: 41/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13)
        label.textColor = UIColor(red: 108/255, green: 117/255, blue: 125/255, alpha: 1.0)
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        label.textColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let arrowIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "chevron.right")
        iv.tintColor = UIColor(red: 230/255, green: 138/255, blue: 92/255, alpha: 1.0)
        iv.contentMode = .scaleAspectFit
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
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.addSubview(cellImageView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(subtitleLabel)
        containerView.addSubview(priceLabel)
        containerView.addSubview(arrowIcon)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            cellImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            cellImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            cellImageView.widthAnchor.constraint(equalToConstant: 60),
            cellImageView.heightAnchor.constraint(equalToConstant: 60),
            
            titleLabel.leadingAnchor.constraint(equalTo: cellImageView.trailingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: priceLabel.leadingAnchor, constant: -12),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: cellImageView.trailingAnchor, constant: 16),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.trailingAnchor.constraint(equalTo: priceLabel.leadingAnchor, constant: -12),
            subtitleLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            
            priceLabel.trailingAnchor.constraint(equalTo: arrowIcon.leadingAnchor, constant: -12),
            priceLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            
            arrowIcon.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            arrowIcon.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            arrowIcon.widthAnchor.constraint(equalToConstant: 20),
            arrowIcon.heightAnchor.constraint(equalToConstant: 20),
        ])
        
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 8
        containerView.layer.shadowOpacity = 0.06
    }
    
    func configure(with category: Category) {
        titleLabel.text = category.name
        subtitleLabel.text = "Browse category"
        priceLabel.text = ""
        
        if let url = URL(string: category.imgpath) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.cellImageView.image = image
                    }
                }
            }.resume()
        }
    }
    
    func configure(with product: Product) {
        titleLabel.text = product.name
        subtitleLabel.text = product.description
        priceLabel.text = "₹\(product.price)"
        
        if let url = URL(string: product.image_path!) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.cellImageView.image = image
                    }
                }
            }.resume()
        }
    }
}

// MARK: - Enhanced Section Header View
class SectionHeaderView: UITableViewHeaderFooterView {
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = UIColor(red: 33/255, green: 37/255, blue: 41/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = UIColor(red: 248/255, green: 249/255, blue: 250/255, alpha: 1.0)
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
        ])
    }
    
    func configure(with title: String) {
        titleLabel.text = title
    }
}

class OfferViewController: UIViewController {
    private let offer: Offer
    
    init(offer: Offer) {
        self.offer = offer
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        title = offer.name
    }
}
