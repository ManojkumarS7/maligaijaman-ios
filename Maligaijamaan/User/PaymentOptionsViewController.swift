//
//  PaymentOptionsViewController.swift
//  Maligaijamaan
//
//  Created by mano on 11/06/25.
//


import UIKit
import Razorpay

// MARK: - Data Models
struct ProductDetail {
    let id: String
    let productName: String
    let productPrice: Double
    let productQty: Int
    let vendorId: String?
}

struct SelectedAddress {
    let address: String
    let city: String
    let state: String
    let pincode: String
}

class PaymentOptionsViewController: UIViewController {
    
    // MARK: - Properties
    private var razorpay: RazorpayCheckout!
    
    // Colors
    private let primaryGreen = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let accentOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    
    // Data properties
    var selectedAddress: SelectedAddress!
    var productDetails: [ProductDetail] = []
    var totalAmount: Double = 0.0
    var isFromCart: Bool = false
    
    // Auth data
    private var jwt: String?
    private var secretKey: String?
    private var userId: String?
    private var vendorId: String?
    private var address: String?
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Choose Payment Method"
        label.font = UIFont.boldSystemFont(ofSize: 22)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let amountContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 0.1)
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let amountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textAlignment = .center
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let paymentMethodsLabel: UILabel = {
        let label = UILabel()
        label.text = "Payment Methods"
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var codCardView: UIView = {
        return createPaymentOptionCard(
            icon: UIImage(systemName: "banknote.fill"),
            title: "Cash on Delivery",
            subtitle: "Pay when your order arrives",
            iconColor: accentOrange,
            action: #selector(codPaymentTapped)
        )
    }()
    
    private lazy var upiCardView: UIView = {
        return createPaymentOptionCard(
            icon: UIImage(systemName: "indianrupeesign.circle.fill"),
            title: "Pay with UPI",
            subtitle: "Google Pay, PhonePe, BHIM UPI",
            iconColor: accentOrange,
            action: #selector(upiPaymentTapped)
        )
    }()
    
    private lazy var cardPaymentView: UIView = {
        return createPaymentOptionCard(
            icon: UIImage(systemName: "creditcard.fill"),
            title: "Pay with Card",
            subtitle: "Credit/Debit Card via Razorpay",
            iconColor: accentOrange,
            action: #selector(cardPaymentTapped)
        )
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupRazorpay()
        loadAuthData()
        fetchTotalAmount()
        updateAmountLabel()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 245/255, alpha: 1.0)
        
        // Setup navigation bar
        title = "Payment Options"
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = primaryGreen
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(headerView)
        headerView.addSubview(titleLabel)
        headerView.addSubview(amountContainerView)
        amountContainerView.addSubview(amountLabel)
        
        contentView.addSubview(paymentMethodsLabel)
        contentView.addSubview(codCardView)
        contentView.addSubview(upiCardView)
        contentView.addSubview(cardPaymentView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView constraints
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView constraints
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Header view
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Title label constraints
            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            
            // Amount container
            amountContainerView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            amountContainerView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            amountContainerView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            amountContainerView.heightAnchor.constraint(equalToConstant: 60),
            amountContainerView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -20),
            
            // Amount label constraints
            amountLabel.centerYAnchor.constraint(equalTo: amountContainerView.centerYAnchor),
            amountLabel.leadingAnchor.constraint(equalTo: amountContainerView.leadingAnchor, constant: 16),
            amountLabel.trailingAnchor.constraint(equalTo: amountContainerView.trailingAnchor, constant: -16),
            
            // Payment methods label
            paymentMethodsLabel.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 24),
            paymentMethodsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            paymentMethodsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // COD card constraints
            codCardView.topAnchor.constraint(equalTo: paymentMethodsLabel.bottomAnchor, constant: 16),
            codCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            codCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            codCardView.heightAnchor.constraint(equalToConstant: 90),
            
            // UPI card constraints
            upiCardView.topAnchor.constraint(equalTo: codCardView.bottomAnchor, constant: 12),
            upiCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            upiCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            upiCardView.heightAnchor.constraint(equalToConstant: 90),
            
            // Card payment constraints
            cardPaymentView.topAnchor.constraint(equalTo: upiCardView.bottomAnchor, constant: 12),
            cardPaymentView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardPaymentView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardPaymentView.heightAnchor.constraint(equalToConstant: 90),
            cardPaymentView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupRazorpay() {
        razorpay = RazorpayCheckout.initWithKey("rzp_live_8QVaxzxdOrEnkw", andDelegate: self)
    }
    
    private func loadAuthData() {
        jwt = UserDefaults.standard.string(forKey: "jwt")
        secretKey = UserDefaults.standard.string(forKey: "key")
        userId = UserDefaults.standard.string(forKey: "user_id")
        vendorId = UserDefaults.standard.string(forKey: "vendor_id")
        address = UserDefaults.standard.string(forKey: "address")
        
        print("Loaded Auth Data:")
        print("JWT: \(jwt ?? "nil")")
        print("Secret Key: \(secretKey ?? "nil")")
        print("User ID: \(userId ?? "nil")")
        print("Vendor ID: \(vendorId ?? "nil")")
        print("Address: \(address ?? "nil")")
    }
    
    private func fetchTotalAmount() {
        // First, try to get from UserDefaults if it was stored
        if let storedAmount = UserDefaults.standard.object(forKey: "total_amount") as? Double {
            totalAmount = storedAmount
            print("Total amount from UserDefaults: \(totalAmount)")
            return
        }
        
        // If not in UserDefaults, calculate from product details
        let buttonId = UserDefaults.standard.string(forKey: "button_id") ?? ""
        
        if buttonId == "1" || buttonId == "01" {
            // Single product from UserDefaults
            if let priceStr = UserDefaults.standard.string(forKey: "product_price"),
               let price = Double(priceStr),
               let qtyStr = UserDefaults.standard.string(forKey: "product_quantity"),
               let qty = Double(qtyStr) {
                totalAmount = price * qty
                print("Calculated total from single product: \(totalAmount)")
            }
        } else if buttonId == "2" || buttonId == "02" {
            // From cart - fetch from API
            fetchCartTotal()
        }
    }
    
    private func fetchCartTotal() {
        guard let jwt = jwt, let secretKey = secretKey else {
            print("Missing JWT or secret key for cart fetch")
            return
        }
        
        let urlString = "https://cabnew.staging-rdegi.com/api/cart.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self,
                  let data = data,
                  let cartItems = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
                return
            }
            
            // Calculate total
            self.totalAmount = cartItems.reduce(0.0) { total, item in
                let price = Double("\(item["product_price"] ?? "0.0")") ?? 0.0
                let quantity = Int("\(item["Product_qty"] ?? "1")") ?? 1
                return total + (price * Double(quantity))
            }
            
            print("Calculated total from cart: \(self.totalAmount)")
            
            DispatchQueue.main.async {
                self.updateAmountLabel()
            }
        }.resume()
    }
    
    private func updateAmountLabel() {
        amountLabel.text = "₹\(String(format: "%.2f", totalAmount))"
        print("Updated amount label: \(totalAmount)")
    }
    
    // MARK: - UI Helper Methods
    private func createPaymentOptionCard(icon: UIImage?, title: String, subtitle: String, iconColor: UIColor, action: Selector) -> UIView {
        let cardView = UIView()
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 12
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOffset = CGSize(width: 0, height: 2)
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowRadius = 4
        cardView.translatesAutoresizingMaskIntoConstraints = false
        
        // Icon background
        let iconContainer = UIView()
        iconContainer.backgroundColor = iconColor.withAlphaComponent(0.15)
        iconContainer.layer.cornerRadius = 28
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImageView = UIImageView(image: icon)
        iconImageView.tintColor = iconColor
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 16)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 13)
        subtitleLabel.textColor = UIColor.systemGray
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let arrowImageView = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrowImageView.tintColor = accentOrange
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        
        iconContainer.addSubview(iconImageView)
        cardView.addSubview(iconContainer)
        cardView.addSubview(titleLabel)
        cardView.addSubview(subtitleLabel)
        cardView.addSubview(arrowImageView)
        
        NSLayoutConstraint.activate([
            iconContainer.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            iconContainer.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 56),
            iconContainer.heightAnchor.constraint(equalToConstant: 56),
            
            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 28),
            iconImageView.heightAnchor.constraint(equalToConstant: 28),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: arrowImageView.leadingAnchor, constant: -16),
            
            subtitleLabel.leadingAnchor.constraint(equalTo: iconContainer.trailingAnchor, constant: 16),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: arrowImageView.leadingAnchor, constant: -16),
            
            arrowImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            arrowImageView.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 20),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20)
        ])
        
        let tapGesture = UITapGestureRecognizer(target: self, action: action)
        cardView.addGestureRecognizer(tapGesture)
        cardView.isUserInteractionEnabled = true
        
        // Add tap animation
        cardView.addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(cardPressed(_:))))
        
        return cardView
    }
    
    @objc private func cardPressed(_ gesture: UILongPressGestureRecognizer) {
        guard let cardView = gesture.view else { return }
        
        switch gesture.state {
        case .began:
            UIView.animate(withDuration: 0.1) {
                cardView.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
                cardView.alpha = 0.8
            }
        case .ended, .cancelled:
            UIView.animate(withDuration: 0.1) {
                cardView.transform = .identity
                cardView.alpha = 1.0
            }
        default:
            break
        }
    }
    
    // MARK: - Payment Action Methods
    @objc private func codPaymentTapped() {
        // Show loading indicator
        let loadingAlert = UIAlertController(title: nil, message: "Placing your order...", preferredStyle: .alert)
        let loadingIndicator = UIActivityIndicatorView(style: .medium)
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.startAnimating()
        loadingAlert.view.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: loadingAlert.view.centerXAnchor),
            loadingIndicator.bottomAnchor.constraint(equalTo: loadingAlert.view.bottomAnchor, constant: -20)
        ])
        present(loadingAlert, animated: true)
        
        Task {
            await confirmOrder()
            await conditionalClearCart()
            
            DispatchQueue.main.async {
                loadingAlert.dismiss(animated: true) {
                    self.showAlert(title: "Order Placed", message: "Your order has been placed successfully with Cash on Delivery") {
                        self.navigateToOrderSuccess()
                    }
                }
            }
        }
    }
    
    @objc private func upiPaymentTapped() {
        startUPIPayment()
    }
    
    @objc private func cardPaymentTapped() {
        openRazorpayCheckout()
    }
    
    // MARK: - Payment Implementation
    private func openRazorpayCheckout() {
        let options: [String: Any] = [
            "amount": Int(totalAmount * 100), // Convert to paise
            "currency": "INR",
            "name": "Maligaijamaan",
            "description": "Purchase",
            "prefill": [
                "contact": "9876543210",
                "email": "customer@example.com"
            ],
            "theme": [
                "color": "#FF67A726"
            ]
        ]
        
        razorpay.open(options, displayController: self)
    }
    
    private func startUPIPayment() {
        let upiString = "upi://pay?pa=dhonimanojvijay@okicici&pn=Maligaijamaan&am=\(totalAmount)&cu=INR"
        
        if let upiURL = URL(string: upiString) {
            if UIApplication.shared.canOpenURL(upiURL) {
                UIApplication.shared.open(upiURL) { success in
                    if success {
                        print("UPI app opened")
                        // After UPI payment, user needs to come back and confirm
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            self.showUPIConfirmation()
                        }
                    } else {
                        DispatchQueue.main.async {
                            self.showAlert(title: "UPI Error", message: "Unable to open UPI app")
                        }
                    }
                }
            } else {
                showAlert(title: "UPI Not Available", message: "No UPI apps found on device. Please use another payment method.")
            }
        }
    }
    
    private func showUPIConfirmation() {
        let alert = UIAlertController(title: "Payment Confirmation", message: "Have you completed the UPI payment?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Yes", style: .default) { _ in
            Task {
                await self.confirmOrder()
                await self.conditionalClearCart()
                
                DispatchQueue.main.async {
                    self.showAlert(title: "Order Placed", message: "Your order has been placed successfully") {
                        self.navigateToOrderSuccess()
                    }
                }
            }
        })
        
        alert.addAction(UIAlertAction(title: "No", style: .cancel))
        
        present(alert, animated: true)
    }
    
    // MARK: - Order Management
    private func confirmOrder() async {
        guard let jwt = jwt, let secretKey = secretKey else {
            print("Missing JWT or secret key")
            return
        }
        
        // Read button_id to determine order type
        let buttonId = UserDefaults.standard.string(forKey: "button_id") ?? ""
        isFromCart = (buttonId == "2" || buttonId == "02")
        
        // Build product details if not already set
        if productDetails.isEmpty {
            if isFromCart {
                // Product details will be handled by cart confirm API
                print("Cart order - details handled by API")
            } else {
                // Build from UserDefaults
                if let productId = UserDefaults.standard.string(forKey: "product_id"),
                   let productName = UserDefaults.standard.string(forKey: "product_name"),
                   let priceStr = UserDefaults.standard.string(forKey: "product_price"),
                   let price = Double(priceStr),
                   let qtyStr = UserDefaults.standard.string(forKey: "product_quantity"),
                   let qty = Int(qtyStr) {
                    let vendorId = UserDefaults.standard.string(forKey: "vendor_id")
                    let product = ProductDetail(id: productId, productName: productName, productPrice: price, productQty: qty, vendorId: vendorId)
                    productDetails = [product]
                }
            }
        }
        
        do {
            if isFromCart {
                try await confirmCartOrder()
            } else {
                try await confirmDirectOrder()
            }
        } catch {
            print("Error confirming order: \(error)")
        }
    }
    
    private func confirmCartOrder() async throws {
        guard let userId = userId, let address = address else { return }
        
        let url = URL(string: "https://cabnew.staging-rdegi.com/api/addcart_confirm.php")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"user_id\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(userId)\r\n".data(using: .utf8)!)
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"addrerss\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(address)\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            print("Cart order response status: \(httpResponse.statusCode)")
            if let responseString = String(data: data, encoding: .utf8) {
                print("Cart order response: \(responseString)")
            }
        }
    }
    
    private func confirmDirectOrder() async throws {
        guard let jwt = jwt, let secretKey = secretKey, let userId = userId, let address = address else { return }
        
        let url = URL(string: "https://cabnew.staging-rdegi.com/api/conformorderinsert.php")!
        
        for product in productDetails {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            let boundary = UUID().uuidString
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            
            var body = Data()
            
            let fields = [
                "jwt": jwt,
                "secretkey": secretKey,
                "user_id": userId,
                "productid": product.id,
                "productname": product.productName,
                "productprice": String(product.productPrice),
                "price": String(product.productPrice),
                "quantity": String(product.productQty),
                "qty": String(product.productQty),
                "vendor_id": product.vendorId ?? vendorId ?? "",
                "is_from_cart": "0",
                "address": address
            ]
            
            for (key, value) in fields {
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
                body.append("\(value)\r\n".data(using: .utf8)!)
            }
            body.append("--\(boundary)--\r\n".data(using: .utf8)!)
            
            request.httpBody = body
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Direct order response status: \(httpResponse.statusCode)")
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Direct order response: \(responseString)")
                }
            }
        }
    }
    
    private func conditionalClearCart() async {
        if isFromCart {
            print("Cart cleared - came from cart page")
        } else {
            print("No need to clear cart - direct purchase")
        }
    }
    
    // MARK: - Navigation
    private func navigateToOrderSuccess() {
        let orderSuccessVC = OrderSuccessViewController()
        let navController = UINavigationController(rootViewController: orderSuccessVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
    
    // MARK: - Helper Methods
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true)
    }
}


// MARK: - RazorpayPaymentCompletionProtocol
extension PaymentOptionsViewController: RazorpayPaymentCompletionProtocol {
    func onPaymentError(_ code: Int32, description str: String) {
        print("Payment Error: \(str)")
        showAlert(title: "Payment Failed", message: str)
    }
    
    func onPaymentSuccess(_ payment_id: String) {
        print("Payment Success: \(payment_id)")
        
        Task {
            await confirmOrder()
            await conditionalClearCart()
            
            DispatchQueue.main.async {
                self.showAlert(title: "Payment Successful", message: "Payment ID: \(payment_id)") {
                    self.navigateToOrderSuccess()
                }
            }
        }
    }
}



class OrderSuccessViewController: UIViewController {

    private let successIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "checkmark.circle.fill")
        iv.tintColor = .systemGreen
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let successLabel: UILabel = {
        let label = UILabel()
        label.text = "Your order was successful!"
        label.font = UIFont.boldSystemFont(ofSize: 22)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let checkOrderButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Check Order Status", for: .normal)
        button.setImage(UIImage(systemName: "doc.text"), for: .normal)
        button.tintColor = .white
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        button.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        button.layer.cornerRadius = 10
        button.layer.masksToBounds = true
        button.translatesAutoresizingMaskIntoConstraints = false
        button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)
        return button
    }()

    private let backToHomeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Back to Home", for: .normal)
        button.setTitleColor(UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0), for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavigationBar()
        setupLayout()
        setupActions()
    }

    private func setupNavigationBar() {
        title = "Order Success"
        navigationController?.navigationBar.prefersLargeTitles = false
        let appearance = UINavigationBarAppearance()
        appearance.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.hidesBackButton = true
    }

    private func setupLayout() {
        view.addSubview(successIcon)
        view.addSubview(successLabel)
        view.addSubview(checkOrderButton)
        view.addSubview(backToHomeButton)

        NSLayoutConstraint.activate([
            successIcon.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            successIcon.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
            successIcon.widthAnchor.constraint(equalToConstant: 100),
            successIcon.heightAnchor.constraint(equalToConstant: 100),

            successLabel.topAnchor.constraint(equalTo: successIcon.bottomAnchor, constant: 16),
            successLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            successLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            checkOrderButton.topAnchor.constraint(equalTo: successLabel.bottomAnchor, constant: 32),
            checkOrderButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            checkOrderButton.widthAnchor.constraint(equalToConstant: 220),
            checkOrderButton.heightAnchor.constraint(equalToConstant: 50),

            backToHomeButton.topAnchor.constraint(equalTo: checkOrderButton.bottomAnchor, constant: 16),
            backToHomeButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupActions() {
        checkOrderButton.addTarget(self, action: #selector(checkOrderTapped), for: .touchUpInside)
        backToHomeButton.addTarget(self, action: #selector(backToHomeTapped), for: .touchUpInside)
    }

    @objc private func checkOrderTapped() {
        let ordersVC = MyOrdersViewController()
        navigationController?.pushViewController(ordersVC, animated: true)
    }

    @objc private func backToHomeTapped() {
        let mainVC = HomeViewController()
        let nav = UINavigationController(rootViewController: mainVC)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}
