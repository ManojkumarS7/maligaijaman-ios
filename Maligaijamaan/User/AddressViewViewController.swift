//
//  AddressViewViewController.swift
//  Maligaijamaan
//
//  Created by mano on 09/06/25.
//


import UIKit
import CoreLocation

// MARK: - Address Model
struct Address: Codable {
    let id: String?
    let name: String?
    let phonenumber: String?
    let state: String?
    let city: String?
    let doorNo: String?
    let streetVillage: String?
    let pincode: String?
    let latitude: Double?
    let longitude: Double?
    let addressLine1: String?
    let addressLine2: String?
    let isDefault: String?
    let addressType: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, phonenumber, state, city, pincode, latitude, longitude
        case doorNo = "door_no"
        case streetVillage = "street_village"
        case addressLine1 = "address_line1"
        case addressLine2 = "address_line2"
        case isDefault = "is_default"
        case addressType = "address_type"
    }
}

// MARK: - API Response Models
struct AddressResponse: Codable {
    let status: String
    let addresses: [Address]?
    let message: String?
}

// MARK: - Generic API Response (for delete operations)
struct GenericAPIResponse: Codable {
    let status: String
    let message: String?
}

// MARK: - AddressViewViewController
class AddressViewViewController: UIViewController {
    
    // MARK: - UI Components
    private let tableView = UITableView()
    private let refreshControl = UIRefreshControl()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateView = UIView()
    private let emptyStateLabel = UILabel()
    private let addAddressButton = UIButton(type: .system)
    
    // Floating Action Buttons
    private let currentLocationButton = UIButton(type: .system)
    private let addAddressFloatingButton = UIButton(type: .system)
    
    // MARK: - Properties
    private var addresses: [Address] = []
    private var isLoading = false
    private var errorMessage: String?
    private var selectedIndex = 0
    
    // Location Manager
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    // Authentication
    private var jwt: String?
    private var secretKey: String?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLocationManager()
        checkLoginStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchAddresses()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Select Addresses"
        
        setupNavigationBar()
        setupTableView()
        setupEmptyState()
        setupFloatingButtons()
        setupLoadingIndicator()
        setupConstraints()
    }
    
    private func setupNavigationBar() {
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        
        let refreshBarButton = UIBarButtonItem(
            barButtonSystemItem: .refresh,
            target: self,
            action: #selector(refreshAddresses)
        )
        navigationItem.rightBarButtonItem = refreshBarButton
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        
        refreshControl.addTarget(self, action: #selector(refreshAddresses), for: .valueChanged)
        tableView.refreshControl = refreshControl
        
        tableView.register(AddressTableViewCell.self, forCellReuseIdentifier: AddressTableViewCell.identifier)
        
        view.addSubview(tableView)
    }
    
    private func setupEmptyState() {
        emptyStateLabel.text = "No saved addresses found"
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.font = UIFont.systemFont(ofSize: 16)
        emptyStateLabel.textColor = .systemGray
        
        addAddressButton.setTitle("Add New Address", for: .normal)
        addAddressButton.setTitleColor(.white, for: .normal)
        addAddressButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        addAddressButton.layer.cornerRadius = 8
        addAddressButton.addTarget(self, action: #selector(addNewAddress), for: .touchUpInside)
        
        emptyStateView.addSubview(emptyStateLabel)
        emptyStateView.addSubview(addAddressButton)
        view.addSubview(emptyStateView)
        emptyStateView.isHidden = true
    }
    
    private func setupFloatingButtons() {
        // Current Location Button
        currentLocationButton.setImage(UIImage(systemName: "location.fill"), for: .normal)
        currentLocationButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        currentLocationButton.tintColor = .white
        currentLocationButton.layer.cornerRadius = 28
        currentLocationButton.layer.shadowOpacity = 0.3
        currentLocationButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        currentLocationButton.layer.shadowRadius = 4
        currentLocationButton.addTarget(self, action: #selector(getCurrentLocation), for: .touchUpInside)
        
        // Add Address Button
        addAddressFloatingButton.setImage(UIImage(systemName: "plus"), for: .normal)
        addAddressFloatingButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        addAddressFloatingButton.tintColor = .white
        addAddressFloatingButton.layer.cornerRadius = 28
        addAddressFloatingButton.layer.shadowOpacity = 0.3
        addAddressFloatingButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        addAddressFloatingButton.layer.shadowRadius = 4
        addAddressFloatingButton.addTarget(self, action: #selector(addNewAddress), for: .touchUpInside)
        
        view.addSubview(currentLocationButton)
        view.addSubview(addAddressFloatingButton)
    }
    
    private func setupLoadingIndicator() {
        loadingIndicator.color = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
    }
    
    private func setupConstraints() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateView.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        addAddressButton.translatesAutoresizingMaskIntoConstraints = false
        currentLocationButton.translatesAutoresizingMaskIntoConstraints = false
        addAddressFloatingButton.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // TableView
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            // Empty State
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyStateLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            addAddressButton.topAnchor.constraint(equalTo: emptyStateLabel.bottomAnchor, constant: 16),
            addAddressButton.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            addAddressButton.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            addAddressButton.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            addAddressButton.heightAnchor.constraint(equalToConstant: 44),
            
            // Floating Buttons
            currentLocationButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            currentLocationButton.bottomAnchor.constraint(equalTo: addAddressFloatingButton.topAnchor, constant: -16),
            currentLocationButton.widthAnchor.constraint(equalToConstant: 56),
            currentLocationButton.heightAnchor.constraint(equalToConstant: 56),
            
            addAddressFloatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addAddressFloatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addAddressFloatingButton.widthAnchor.constraint(equalToConstant: 56),
            addAddressFloatingButton.heightAnchor.constraint(equalToConstant: 56),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    // MARK: - Authentication
    private func checkLoginStatus() {
        jwt = UserDefaults.standard.string(forKey: "jwt")
        secretKey = UserDefaults.standard.string(forKey: "key")
        
        print("🔐 Auth Status - JWT: \(jwt != nil ? "✓" : "✗"), Key: \(secretKey != nil ? "✓" : "✗")")
    }
    
    // MARK: - API Methods
    private func fetchAddresses() {
        let defaults = UserDefaults.standard
        guard let jwt = defaults.string(forKey: "jwt"), !jwt.isEmpty,
              let secretKey = defaults.string(forKey: "key"), !secretKey.isEmpty else {
            showError("Authentication details missing")
            return
        }
        
        setLoading(true)
        
        let urlString = "https://cabnew.staging-rdegi.com/api/addressget.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else {
            showError("Invalid URL")
            setLoading(false)
            return
        }
        
        print("🔵 Fetching addresses from: \(urlString)")
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                self?.refreshControl.endRefreshing()
                
                if let error = error {
                    self?.showError("Network error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data, !data.isEmpty else {
                    self?.showError("No data received from server")
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📥 API Response: \(responseString)")
                }
                
                do {
                    // Try to decode as direct array first
                    if let addresses = try? JSONDecoder().decode([Address].self, from: data) {
                        print("✅ Decoded \(addresses.count) addresses (direct array)")
                        self?.addresses = addresses
                        self?.updateUI()
                    } else if let response = try? JSONDecoder().decode(AddressResponse.self, from: data) {
                        // Try to decode as wrapped response
                        if response.status == "success" {
                            print("✅ Decoded \(response.addresses?.count ?? 0) addresses (wrapped response)")
                            self?.addresses = response.addresses ?? []
                            self?.updateUI()
                        } else {
                            self?.showError(response.message ?? "Unknown error occurred")
                        }
                    } else {
                        // If both fail, show raw response for debugging
                        if let responseString = String(data: data, encoding: .utf8) {
                            print("❌ Unable to decode response: \(responseString)")
                        }
                        self?.showError("Failed to parse server response")
                    }
                } catch {
                    print("❌ Decode Error: \(error)")
                    self?.showError("Failed to parse response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func deleteAddress(_ addressId: String) {
        setLoading(true)
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/delete_address.php") else {
            showError("Invalid URL")
            setLoading(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyString = "id=\(addressId)"
        request.httpBody = bodyString.data(using: .utf8)
        
        print("🔵 Deleting address with ID: \(addressId)")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showError("Network error: \(error.localizedDescription)")
                    return
                }
                
                // Check HTTP response status
                if let httpResponse = response as? HTTPURLResponse {
                    print("📡 Delete Response Status Code: \(httpResponse.statusCode)")
                }
                
                guard let data = data, !data.isEmpty else {
                    // If no data but no error, assume success (some APIs return empty response on success)
                    print("⚠️ No data received, assuming deletion was successful")
                    self?.fetchAddresses()
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📥 Delete API Response: \(responseString)")
                }
                
                do {
                    // Try to decode the response
                    if let response = try? JSONDecoder().decode(GenericAPIResponse.self, from: data) {
                        if response.status == "success" {
                            print("✅ Address deleted successfully")
                            self?.fetchAddresses()
                        } else {
                            self?.showError(response.message ?? "Failed to delete address")
                        }
                    } else if let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        // Fallback: Try manual JSON parsing
                        if let status = jsonObject["status"] as? String, status == "success" {
                            print("✅ Address deleted successfully (manual parse)")
                            self?.fetchAddresses()
                        } else {
                            let message = jsonObject["message"] as? String ?? "Failed to delete address"
                            self?.showError(message)
                        }
                    } else {
                        // If we can't decode but have data, assume success and refresh
                        print("⚠️ Could not parse delete response, refreshing list anyway")
                        self?.fetchAddresses()
                    }
                } catch {
                    print("❌ Delete Parse Error: \(error)")
                    // Even if parsing fails, try to refresh the list
                    self?.fetchAddresses()
                }
            }
        }.resume()
    }
    
    // MARK: - Actions
    @objc private func refreshAddresses() {
        fetchAddresses()
    }
    
    @objc private func getCurrentLocation() {
        guard CLLocationManager.locationServicesEnabled() else {
            showError("Location services are disabled")
            return
        }
        
        let status = locationManager.authorizationStatus
        
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            showError("Location permission is denied")
        case .authorizedWhenInUse, .authorizedAlways:
            setLoading(true)
            locationManager.requestLocation()
        @unknown default:
            showError("Unknown location authorization status")
        }
    }
    
    @objc private func addNewAddress() {
        let addAddressVC = AddAddressViewController(
            initialAddress: nil,
            isEditingAddress: false,
            jwt: jwt,
            secretKey: secretKey
        )
        addAddressVC.delegate = self
        let navController = UINavigationController(rootViewController: addAddressVC)
        present(navController, animated: true)
    }
    
    // MARK: - Helper Methods
    private func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading {
            loadingIndicator.startAnimating()
            view.isUserInteractionEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            view.isUserInteractionEnabled = true
        }
    }
    
    private func showError(_ message: String) {
        errorMessage = message
        print("❌ Error: \(message)")
        
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
        
        updateUI()
    }
    
    private func updateUI() {
        if addresses.isEmpty {
            tableView.isHidden = true
            emptyStateView.isHidden = false
        } else {
            tableView.isHidden = false
            emptyStateView.isHidden = true
            tableView.reloadData()
        }
    }
    
    private func showAddressConfirmationDialog(for address: Address) {
        let alert = UIAlertController(
            title: "Confirm Delivery Address",
            message: "Press confirm for selected address for delivery. Would you like to proceed with this address?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "No", style: .cancel))
        alert.addAction(UIAlertAction(title: "Yes", style: .default) { [weak self] _ in
            self?.navigateToPayment(with: address)
        })
        
        present(alert, animated: true)
    }
    
    private func navigateToPayment(with address: Address) {
        let addressDict: [String: Any] = [
            "id": address.id ?? "",
            "name": address.name ?? "",
            "phonenumber": address.phonenumber ?? "",
            "state": address.state ?? "",
            "city": address.city ?? "",
            "door_no": address.doorNo ?? "",
            "street_village": address.streetVillage ?? "",
            "pincode": address.pincode ?? "",
            "latitude": address.latitude ?? 0.0,
            "longitude": address.longitude ?? 0.0,
            "address_line1": address.addressLine1 ?? "",
            "address_line2": address.addressLine2 ?? "",
            "is_default": address.isDefault ?? "",
            "address_type": address.addressType ?? ""
        ]
        
        let paymentVC = OrderVerifyViewController(selectedAddress: addressDict)
        navigationController?.pushViewController(paymentVC, animated: true)
    }
    
    private func showDeleteConfirmation(for address: Address) {
        let alert = UIAlertController(
            title: "Delete Address",
            message: "Are you sure you want to delete this address?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            if let addressId = address.id {
                self?.deleteAddress(addressId)
            }
        })
        
        present(alert, animated: true)
    }
    
    private func addressToDictionary(_ address: Address) -> [String: Any] {
        var dict: [String: Any] = [:]
        
        if let id = address.id { dict["id"] = id }
        if let name = address.name { dict["name"] = name }
        if let phone = address.phonenumber { dict["phonenumber"] = phone }
        if let state = address.state { dict["state"] = state }
        if let city = address.city { dict["city"] = city }
        if let doorNo = address.doorNo { dict["door_no"] = doorNo }
        if let street = address.streetVillage { dict["street_village"] = street }
        if let pincode = address.pincode { dict["pincode"] = pincode }
        if let lat = address.latitude { dict["latitude"] = lat }
        if let lon = address.longitude { dict["longitude"] = lon }
        if let line1 = address.addressLine1 { dict["address_line1"] = line1 }
        if let line2 = address.addressLine2 { dict["address_line2"] = line2 }
        if let isDefault = address.isDefault { dict["is_default"] = isDefault }
        if let type = address.addressType { dict["address_type"] = type }
        
        return dict
    }
}

// MARK: - UITableViewDataSource
extension AddressViewViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return addresses.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: AddressTableViewCell.identifier, for: indexPath) as! AddressTableViewCell
        let address = addresses[indexPath.row]
        cell.configure(with: address)
        cell.delegate = self
        return cell
    }
}

// MARK: - UITableViewDelegate
extension AddressViewViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let address = addresses[indexPath.row]
        showAddressConfirmationDialog(for: address)
    }
}

// MARK: - CLLocationManagerDelegate
extension AddressViewViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                self?.setLoading(false)
                
                if let error = error {
                    self?.showError("Failed to get address: \(error.localizedDescription)")
                    return
                }
                
                guard let placemark = placemarks?.first else {
                    self?.showError("Could not determine address from location")
                    return
                }
                
                let addressDict: [String: Any] = [
                    "name": "",
                    "phonenumber": "",
                    "state": placemark.administrativeArea ?? "",
                    "city": placemark.locality ?? "",
                    "door_no": placemark.subThoroughfare ?? "",
                    "street_village": placemark.thoroughfare ?? placemark.subLocality ?? "",
                    "pincode": placemark.postalCode ?? "",
                    "latitude": location.coordinate.latitude,
                    "longitude": location.coordinate.longitude,
                    "address_line1": [placemark.subThoroughfare, placemark.thoroughfare].compactMap { $0 }.joined(separator: ", "),
                    "address_line2": placemark.subLocality ?? "",
                    "address_type": "Home"
                ]
                
                let addAddressVC = AddAddressViewController(
                    initialAddress: addressDict,
                    isEditingAddress: false,
                    jwt: self?.jwt,
                    secretKey: self?.secretKey
                )
                addAddressVC.delegate = self
                let navController = UINavigationController(rootViewController: addAddressVC)
                self?.present(navController, animated: true)
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        setLoading(false)
        showError("Failed to get current location: \(error.localizedDescription)")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            getCurrentLocation()
        case .denied, .restricted:
            showError("Location permission is denied")
        default:
            break
        }
    }
}

// MARK: - AddressTableViewCellDelegate
extension AddressViewViewController: AddressTableViewCellDelegate {
    func addressCellDidTapEdit(_ cell: AddressTableViewCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let address = addresses[indexPath.row]
        
        let addressDict = addressToDictionary(address)
        
        let addAddressVC = AddAddressViewController(
            initialAddress: addressDict,
            isEditingAddress: true,
            jwt: jwt,
            secretKey: secretKey
        )
        addAddressVC.delegate = self
        let navController = UINavigationController(rootViewController: addAddressVC)
        present(navController, animated: true)
    }
    
    func addressCellDidTapDelete(_ cell: AddressTableViewCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }
        let address = addresses[indexPath.row]
        showDeleteConfirmation(for: address)
    }
}

// MARK: - AddAddressViewControllerDelegate
extension AddressViewViewController: AddAddressViewControllerDelegate {
    func addAddressViewController(_ controller: AddAddressViewController, didSaveAddress address: [String: Any]) {
        print("✅ Address saved, refreshing list")
        fetchAddresses()
    }
    
    func addAddressViewControllerDidCancel(_ controller: AddAddressViewController) {
        print("ℹ️ Address editing cancelled")
    }
}

class PaymentViewController: UIViewController {
    var selectedAddress: Address?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Payment"
    }
}
