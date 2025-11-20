//
//  ProductDetailViewController.swift
//  Maligaijamaan
//
//  Created by manoj on 03/08/24.
//

import UIKit
import Security
import Foundation

// MARK: - Review Model
struct Review: Codable {
    let id: String
    let productId: String
    let username: String
    let review: String
    let date: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case productId = "product_id"
        case username
        case review
        case date
    }
}

// MARK: - API Response Models
struct APIResponse: Codable {
    let status: String
    let message: String?
}

class CheckoutViewController: UIViewController {
    
    // MARK: - Properties
    var productId: String
    var productName: String
    var productPrice: Double
    var quantity: Int
    var imageUrl: String
    var productDescription: String
    
    private var reviews: [Review] = []
    private var isLoadingReviews = false
    
    // Stored credentials
    private var jwt: String?
    private var secretKey: String?
    private var username: String?
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let productImageView = UIImageView()
    private let productNameLabel = UILabel()
    private let priceLabel = UILabel()
    private let originalPriceLabel = UILabel()
    private let quantityLabel = UILabel()
    private let quantityStepper = UIStepper()
    private let quantityValueLabel = UILabel()
    
    private let descriptionContainerView = UIView()
    private let descriptionTitleLabel = UILabel()
    private let descriptionTextLabel = UILabel()
    
    private let reviewsContainerView = UIView()
    private let reviewsTitleLabel = UILabel()
    private let refreshButton = UIButton()
    private let reviewTextView = UITextView()
    private let submitReviewButton = UIButton()
    private let reviewsTableView = UITableView()
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let noReviewsLabel = UILabel()
    
    private let bottomView = UIView()
    private let addToCartButton = UIButton()
    private let buyNowButton = UIButton()
    
//    private var scrollBehavior: TabBarScrollBehavior?
    private var lastContentOffset: CGFloat = 0
      
      // Add this property to enable/disable hiding
    var shouldHideTabBarOnScroll: Bool = true
    
    // MARK: - Initialization
    init(productId: String, productName: String, productPrice: Double, quantity: Int, imageUrl: String, description: String = "No description available.") {
        self.productId = productId
        self.productName = productName
        self.productPrice = productPrice
        self.quantity = quantity
        self.imageUrl = imageUrl
        self.productDescription = description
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
        fetchReviews()
        
        print("Product ID: \(productId)")
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Navigation Bar
        title = "Shopping Cart"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        // Scroll View
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = true
        scrollView.bounces = true
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Product Image
        setupProductImage()
        
        // Product Info
        setupProductInfo()
        
        // Quantity Selector
        setupQuantitySelector()
        
        // Description Section
        setupDescriptionSection()
        
        // Reviews Section
        setupReviewsSection()
        
        // Bottom Buttons
        setupBottomButtons()
        
//        setupScrollBehavior()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        showTabBar()
      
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
//    private func setupNavigationBar() {
//        navigationItem.title = "Product Details"
//        navigationController?.navigationBar.prefersLargeTitles = false
//        navigationController?.navigationBar.tintColor = .white
//        navigationController?.navigationBar.barTintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
//        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
//        navigationController?.navigationBar.titleTextAttributes = [
//            .foregroundColor: UIColor.white,
//            .font: UIFont(name: "Montserrat-SemiBold", size: 18) ?? UIFont.systemFont(ofSize: 18, weight: .semibold)
//        ]
//        
//        // Custom back button
//        let backButton = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(backButtonTapped))
//        backButton.tintColor = .white
//        navigationItem.leftBarButtonItem = backButton
//    }
//
        
    private func setupProductImage() {
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.contentMode = .scaleAspectFit
        productImageView.backgroundColor = .systemGray6
        productImageView.layer.cornerRadius = 12
        productImageView.layer.masksToBounds = true
        productImageView.layer.shadowColor = UIColor.black.cgColor
        productImageView.layer.shadowOpacity = 0.1
        productImageView.layer.shadowOffset = CGSize(width: 0, height: 4)
        productImageView.layer.shadowRadius = 8
        
        // Load image from URL
        loadImage(from: imageUrl)
        
        contentView.addSubview(productImageView)
    }
    
    private func setupProductInfo() {
        // Product Name
        productNameLabel.translatesAutoresizingMaskIntoConstraints = false
        productNameLabel.text = productName
        productNameLabel.font = UIFont(name: "Montserrat-Bold", size: 28) ?? UIFont.systemFont(ofSize: 28, weight: .bold)
        productNameLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        productNameLabel.numberOfLines = 0
        contentView.addSubview(productNameLabel)
        
        // Price
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.text = String(format: "%.2f INR", productPrice * Double(quantity))
        priceLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        priceLabel.textColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        contentView.addSubview(priceLabel)
        
        // Original Price (strikethrough)
        originalPriceLabel.translatesAutoresizingMaskIntoConstraints = false
        let originalPrice = String(format: "%.2f INR", (productPrice * 1.2) * Double(quantity))
        let attributedString = NSAttributedString(string: originalPrice, attributes: [
            .strikethroughStyle: NSUnderlineStyle.single.rawValue,
            .foregroundColor: UIColor.gray,
            .font: UIFont.systemFont(ofSize: 16)
        ])
        originalPriceLabel.attributedText = attributedString
        contentView.addSubview(originalPriceLabel)
    }
    
    private func setupQuantitySelector() {
        quantityLabel.translatesAutoresizingMaskIntoConstraints = false
        quantityLabel.text = "Quantity: "
        quantityLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        contentView.addSubview(quantityLabel)
        
        // Quantity container
        let quantityContainer = UIView()
        quantityContainer.translatesAutoresizingMaskIntoConstraints = false
        quantityContainer.backgroundColor = .systemBackground
        quantityContainer.layer.borderColor = UIColor.systemGray4.cgColor
        quantityContainer.layer.borderWidth = 1
        quantityContainer.layer.cornerRadius = 8
        contentView.addSubview(quantityContainer)
        
        let minusButton = UIButton()
        minusButton.translatesAutoresizingMaskIntoConstraints = false
        minusButton.setImage(UIImage(systemName: "minus"), for: .normal)
        minusButton.tintColor = .label
        minusButton.addTarget(self, action: #selector(decreaseQuantity), for: .touchUpInside)
        quantityContainer.addSubview(minusButton)
        
        quantityValueLabel.translatesAutoresizingMaskIntoConstraints = false
        quantityValueLabel.text = "\(quantity)"
        quantityValueLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        quantityValueLabel.textAlignment = .center
        quantityContainer.addSubview(quantityValueLabel)
        
        let plusButton = UIButton()
        plusButton.translatesAutoresizingMaskIntoConstraints = false
        plusButton.setImage(UIImage(systemName: "plus"), for: .normal)
        plusButton.tintColor = .label
        plusButton.addTarget(self, action: #selector(increaseQuantity), for: .touchUpInside)
        quantityContainer.addSubview(plusButton)
        
        // Constraints for quantity container
        NSLayoutConstraint.activate([
            quantityContainer.widthAnchor.constraint(equalToConstant: 120),
            quantityContainer.heightAnchor.constraint(equalToConstant: 44),
            
            minusButton.leadingAnchor.constraint(equalTo: quantityContainer.leadingAnchor, constant: 12),
            minusButton.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            minusButton.widthAnchor.constraint(equalToConstant: 24),
            minusButton.heightAnchor.constraint(equalToConstant: 24),
            
            quantityValueLabel.centerXAnchor.constraint(equalTo: quantityContainer.centerXAnchor),
            quantityValueLabel.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            quantityValueLabel.widthAnchor.constraint(equalToConstant: 40),
            
            plusButton.trailingAnchor.constraint(equalTo: quantityContainer.trailingAnchor, constant: -12),
            plusButton.centerYAnchor.constraint(equalTo: quantityContainer.centerYAnchor),
            plusButton.widthAnchor.constraint(equalToConstant: 24),
            plusButton.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    private func setupDescriptionSection() {
        descriptionContainerView.translatesAutoresizingMaskIntoConstraints = false
        descriptionContainerView.backgroundColor = UIColor.systemGray6
        descriptionContainerView.layer.cornerRadius = 12
        contentView.addSubview(descriptionContainerView)
        
        descriptionTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionTitleLabel.text = "Product Description"
        descriptionTitleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        descriptionTitleLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        descriptionContainerView.addSubview(descriptionTitleLabel)
        
        descriptionTextLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionTextLabel.text = productDescription
        descriptionTextLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionTextLabel.textColor = UIColor.black.withAlphaComponent(0.54)
        descriptionTextLabel.numberOfLines = 0
        descriptionContainerView.addSubview(descriptionTextLabel)
    }
    
    private func setupReviewsSection() {
        reviewsContainerView.translatesAutoresizingMaskIntoConstraints = false
        reviewsContainerView.backgroundColor = UIColor.systemGray6
        reviewsContainerView.layer.cornerRadius = 12
        contentView.addSubview(reviewsContainerView)
        
        // Title and refresh button
        reviewsTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        reviewsTitleLabel.text = "Customer Reviews"
        reviewsTitleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        reviewsTitleLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        reviewsContainerView.addSubview(reviewsTitleLabel)
        
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.setImage(UIImage(systemName: "arrow.clockwise"), for: .normal)
        refreshButton.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        refreshButton.addTarget(self, action: #selector(refreshReviews), for: .touchUpInside)
        reviewsContainerView.addSubview(refreshButton)
        
        // Review submission section
        let reviewSubmissionView = UIView()
        reviewSubmissionView.translatesAutoresizingMaskIntoConstraints = false
        reviewSubmissionView.backgroundColor = .systemBackground
        reviewSubmissionView.layer.cornerRadius = 8
        reviewSubmissionView.layer.borderColor = UIColor.systemGray5.cgColor
        reviewSubmissionView.layer.borderWidth = 1
        reviewsContainerView.addSubview(reviewSubmissionView)
        
        let writeReviewLabel = UILabel()
        writeReviewLabel.translatesAutoresizingMaskIntoConstraints = false
        writeReviewLabel.text = "Write a Review"
        writeReviewLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        reviewSubmissionView.addSubview(writeReviewLabel)
        
        reviewTextView.translatesAutoresizingMaskIntoConstraints = false
        reviewTextView.font = UIFont.systemFont(ofSize: 14)
        reviewTextView.layer.borderColor = UIColor.systemGray4.cgColor
        reviewTextView.layer.borderWidth = 1
        reviewTextView.layer.cornerRadius = 8
        reviewTextView.text = "Share your thoughts about this product..."
        reviewTextView.textColor = .placeholderText
        reviewTextView.delegate = self
        reviewSubmissionView.addSubview(reviewTextView)
        
        submitReviewButton.translatesAutoresizingMaskIntoConstraints = false
        submitReviewButton.setTitle("Submit Review", for: .normal)
        submitReviewButton.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        submitReviewButton.setTitleColor(.white, for: .normal)
        submitReviewButton.layer.cornerRadius = 8
        submitReviewButton.addTarget(self, action: #selector(submitReview), for: .touchUpInside)
        reviewSubmissionView.addSubview(submitReviewButton)
        
        // Reviews table view
        reviewsTableView.translatesAutoresizingMaskIntoConstraints = false
        reviewsTableView.delegate = self
        reviewsTableView.dataSource = self
        reviewsTableView.backgroundColor = .clear
        reviewsTableView.separatorStyle = .none
        reviewsTableView.register(ReviewTableViewCell.self, forCellReuseIdentifier: "ReviewCell")
        reviewsContainerView.addSubview(reviewsTableView)
        
        // Loading indicator
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.color = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        reviewsContainerView.addSubview(loadingIndicator)
        
        // No reviews label
        noReviewsLabel.translatesAutoresizingMaskIntoConstraints = false
        noReviewsLabel.text = "No reviews yet. Be the first to review!"
        noReviewsLabel.textColor = .gray
        noReviewsLabel.font = UIFont.italicSystemFont(ofSize: 16)
        noReviewsLabel.textAlignment = .center
        noReviewsLabel.isHidden = true
        reviewsContainerView.addSubview(noReviewsLabel)
        
        // Constraints for review submission view
        NSLayoutConstraint.activate([
            reviewSubmissionView.topAnchor.constraint(equalTo: refreshButton.bottomAnchor, constant: 12),
            reviewSubmissionView.leadingAnchor.constraint(equalTo: reviewsContainerView.leadingAnchor, constant: 16),
            reviewSubmissionView.trailingAnchor.constraint(equalTo: reviewsContainerView.trailingAnchor, constant: -16),
            
            writeReviewLabel.topAnchor.constraint(equalTo: reviewSubmissionView.topAnchor, constant: 12),
            writeReviewLabel.leadingAnchor.constraint(equalTo: reviewSubmissionView.leadingAnchor, constant: 12),
            writeReviewLabel.trailingAnchor.constraint(equalTo: reviewSubmissionView.trailingAnchor, constant: -12),
            
            reviewTextView.topAnchor.constraint(equalTo: writeReviewLabel.bottomAnchor, constant: 8),
            reviewTextView.leadingAnchor.constraint(equalTo: reviewSubmissionView.leadingAnchor, constant: 12),
            reviewTextView.trailingAnchor.constraint(equalTo: reviewSubmissionView.trailingAnchor, constant: -12),
            reviewTextView.heightAnchor.constraint(equalToConstant: 80),
            
            submitReviewButton.topAnchor.constraint(equalTo: reviewTextView.bottomAnchor, constant: 8),
            submitReviewButton.leadingAnchor.constraint(equalTo: reviewSubmissionView.leadingAnchor, constant: 12),
            submitReviewButton.trailingAnchor.constraint(equalTo: reviewSubmissionView.trailingAnchor, constant: -12),
            submitReviewButton.bottomAnchor.constraint(equalTo: reviewSubmissionView.bottomAnchor, constant: -12),
            submitReviewButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    private func setupBottomButtons() {
        bottomView.translatesAutoresizingMaskIntoConstraints = false
        bottomView.backgroundColor = .systemBackground
        bottomView.layer.shadowColor = UIColor.black.cgColor
        bottomView.layer.shadowOpacity = 0.12
        bottomView.layer.shadowOffset = CGSize(width: 0, height: -5)
        bottomView.layer.shadowRadius = 10
        view.addSubview(bottomView)
        
        addToCartButton.translatesAutoresizingMaskIntoConstraints = false
        addToCartButton.setTitle("Add to Cart", for: .normal)
        addToCartButton.backgroundColor = .systemBackground
        addToCartButton.setTitleColor(UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 1.0), for: .normal)
        addToCartButton.layer.borderColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0).cgColor
        addToCartButton.layer.borderWidth = 1
        addToCartButton.layer.cornerRadius = 8
        addToCartButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        addToCartButton.addTarget(self, action: #selector(addToCartTapped), for: .touchUpInside)
        bottomView.addSubview(addToCartButton)
        
        buyNowButton.translatesAutoresizingMaskIntoConstraints = false
        buyNowButton.setTitle("Buy Now", for: .normal)
        buyNowButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        buyNowButton.setTitleColor(.white, for: .normal)
        buyNowButton.layer.cornerRadius = 8
        buyNowButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        buyNowButton.addTarget(self, action: #selector(buyNowTapped), for: .touchUpInside)
        bottomView.addSubview(buyNowButton)
    }
    
    // MARK: - Constraints
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll View
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomView.topAnchor),
            
            // Content View
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: view.widthAnchor),
            
            // Product Image
            productImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            productImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            productImageView.heightAnchor.constraint(equalToConstant: 250),
            
            // Product Name
            productNameLabel.topAnchor.constraint(equalTo: productImageView.bottomAnchor, constant: 24),
            productNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Price Labels
            priceLabel.topAnchor.constraint(equalTo: productNameLabel.bottomAnchor, constant: 8),
            priceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            originalPriceLabel.centerYAnchor.constraint(equalTo: priceLabel.centerYAnchor),
            originalPriceLabel.leadingAnchor.constraint(equalTo: priceLabel.trailingAnchor, constant: 8),
            
            // Quantity
            quantityLabel.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 16),
            quantityLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            // Description Container
            descriptionContainerView.topAnchor.constraint(equalTo: quantityLabel.bottomAnchor, constant: 24),
            descriptionContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            descriptionTitleLabel.topAnchor.constraint(equalTo: descriptionContainerView.topAnchor, constant: 16),
            descriptionTitleLabel.leadingAnchor.constraint(equalTo: descriptionContainerView.leadingAnchor, constant: 16),
            descriptionTitleLabel.trailingAnchor.constraint(equalTo: descriptionContainerView.trailingAnchor, constant: -16),
            
            descriptionTextLabel.topAnchor.constraint(equalTo: descriptionTitleLabel.bottomAnchor, constant: 8),
            descriptionTextLabel.leadingAnchor.constraint(equalTo: descriptionContainerView.leadingAnchor, constant: 16),
            descriptionTextLabel.trailingAnchor.constraint(equalTo: descriptionContainerView.trailingAnchor, constant: -16),
            descriptionTextLabel.bottomAnchor.constraint(equalTo: descriptionContainerView.bottomAnchor, constant: -16),
            
            // Reviews Container
            reviewsContainerView.topAnchor.constraint(equalTo: descriptionContainerView.bottomAnchor, constant: 24),
            reviewsContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            reviewsContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            reviewsContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16),
            
            reviewsTitleLabel.topAnchor.constraint(equalTo: reviewsContainerView.topAnchor, constant: 16),
            reviewsTitleLabel.leadingAnchor.constraint(equalTo: reviewsContainerView.leadingAnchor, constant: 16),
            
            refreshButton.centerYAnchor.constraint(equalTo: reviewsTitleLabel.centerYAnchor),
            refreshButton.trailingAnchor.constraint(equalTo: reviewsContainerView.trailingAnchor, constant: -16),
            refreshButton.widthAnchor.constraint(equalToConstant: 30),
            refreshButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Reviews Table View
            reviewsTableView.topAnchor.constraint(equalTo: submitReviewButton.bottomAnchor, constant: 16),
            reviewsTableView.leadingAnchor.constraint(equalTo: reviewsContainerView.leadingAnchor, constant: 16),
            reviewsTableView.trailingAnchor.constraint(equalTo: reviewsContainerView.trailingAnchor, constant: -16),
            reviewsTableView.bottomAnchor.constraint(equalTo: reviewsContainerView.bottomAnchor, constant: -16),
            reviewsTableView.heightAnchor.constraint(lessThanOrEqualToConstant: 400),
            
            // Loading Indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: reviewsContainerView.centerXAnchor),
            loadingIndicator.topAnchor.constraint(equalTo: submitReviewButton.bottomAnchor, constant: 20),
            
            // No Reviews Label
            noReviewsLabel.centerXAnchor.constraint(equalTo: reviewsContainerView.centerXAnchor),
            noReviewsLabel.topAnchor.constraint(equalTo: submitReviewButton.bottomAnchor, constant: 20),
            
            // Bottom View
            bottomView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomView.heightAnchor.constraint(equalToConstant: 82),
            
            // Bottom Buttons
            addToCartButton.topAnchor.constraint(equalTo: bottomView.topAnchor, constant: 16),
            addToCartButton.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor, constant: 16),
            addToCartButton.heightAnchor.constraint(equalToConstant: 50),
            
            buyNowButton.topAnchor.constraint(equalTo: bottomView.topAnchor, constant: 16),
            buyNowButton.leadingAnchor.constraint(equalTo: addToCartButton.trailingAnchor, constant: 16),
            buyNowButton.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor, constant: -16),
            buyNowButton.heightAnchor.constraint(equalToConstant: 50),
            buyNowButton.widthAnchor.constraint(equalTo: addToCartButton.widthAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func decreaseQuantity() {
        if quantity > 1 {
            quantity -= 1
            updateQuantityDisplay()
        }
    }
    
    @objc private func increaseQuantity() {
        quantity += 1
        updateQuantityDisplay()
    }
    
    private func updateQuantityDisplay() {
        quantityValueLabel.text = "\(quantity)"
        priceLabel.text = String(format: "%.2f INR", productPrice * Double(quantity))
        let originalPrice = String(format: "%.2f INR", (productPrice * 1.2) * Double(quantity))
        let attributedString = NSAttributedString(string: originalPrice, attributes: [
            .strikethroughStyle: NSUnderlineStyle.single.rawValue,
            .foregroundColor: UIColor.gray,
            .font: UIFont.systemFont(ofSize: 16)
        ])
        originalPriceLabel.attributedText = attributedString
    }
    
    @objc private func refreshReviews() {
        fetchReviews()
    }
    
    @objc private func submitReview() {
        guard let reviewText = reviewTextView.text, !reviewText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              reviewText != "Share your thoughts about this product..." else {
            showAlert(title: "Error", message: "Please enter a review")
            return
        }
        
        submitReviewToServer(reviewText: reviewText.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    
    @objc private func addToCartTapped() {
        storeButtonId(2)
        storeProductDetails()
        addToCart()
    }
    
    @objc private func buyNowTapped() {
        storeButtonId(1)
        storeProductDetails()
        // Navigate to AddressViewScreen - you'll need to implement this
        navigateToAddressView()
    }
    
    // MARK: - Keychain Helper Methods
    private func loadCredentials() {
        jwt = UserDefaults.standard.string(forKey: "jwt")
        secretKey = UserDefaults.standard.string(forKey: "key")
        username = UserDefaults.standard.string(forKey: "name")
        
        print("JWT: \(jwt ?? "nil")")
        print("Secret Key: \(secretKey ?? "nil")")
        print("Username: \(username ?? "nil")")
    }

    private func storeButtonId(_ id: Int) {
        UserDefaults.standard.set(id, forKey: "button_id")
        print("Button ID stored: \(id)")
    }

    private func storeProductDetails() {
        UserDefaults.standard.set(productId, forKey: "product_id")
        UserDefaults.standard.set(productName, forKey: "product_name")
        UserDefaults.standard.set(productPrice, forKey: "product_price")
        UserDefaults.standard.set(quantity, forKey: "product_quantity")
        UserDefaults.standard.set(imageUrl, forKey: "product_image")
        
        print("Product Details stored in UserDefaults.")
    }

    // MARK: - Network Methods
    private func fetchReviews() {
        isLoadingReviews = true
        loadingIndicator.startAnimating()
        reviewsTableView.isHidden = true
        noReviewsLabel.isHidden = true
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/review.php") else {
            handleReviewsFetchError("Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoadingReviews = false
                self.loadingIndicator.stopAnimating()
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.handleReviewsFetchError("Network error: \(error.localizedDescription)")
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.handleReviewsFetchError("No data received")
                }
                return
            }
            
            do {
                let allReviews = try JSONDecoder().decode([Review].self, from: data)
                let filteredReviews = allReviews.filter { $0.productId == self.productId }
                
                DispatchQueue.main.async {
                    self.reviews = filteredReviews
                    if filteredReviews.isEmpty {
                        self.noReviewsLabel.isHidden = false
                        self.reviewsTableView.isHidden = true
                    } else {
                        self.noReviewsLabel.isHidden = true
                        self.reviewsTableView.isHidden = false
                        self.reviewsTableView.reloadData()
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.handleReviewsFetchError("Failed to parse reviews: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    private func handleReviewsFetchError(_ message: String) {
        showAlert(title: "Error", message: "Error loading reviews: \(message)")
        noReviewsLabel.text = "Failed to load reviews"
        noReviewsLabel.isHidden = false
        reviewsTableView.isHidden = true
    }
    
    private func submitReviewToServer(reviewText: String) {
        guard let username = username, !username.isEmpty else {
            showAlert(title: "Error", message: "Please login to submit a review")
            return
        }
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/review_insert.php") else {
            showAlert(title: "Error", message: "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let parameters = [
            "product_id": productId,
            "username": username,
            "review": reviewText
        ]
        
        let parameterString = parameters.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")" }
            .joined(separator: "&")
        
        request.httpBody = parameterString.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Error submitting review: \(error.localizedDescription)")
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "No response data")
                }
                return
            }
            
            do {
                let response = try JSONDecoder().decode(APIResponse.self, from: data)
                DispatchQueue.main.async {
                    if response.status == "success" {
                        self.showAlert(title: "Success", message: "Review submitted successfully!")
                        self.reviewTextView.text = "Share your thoughts about this product..."
                        self.reviewTextView.textColor = .placeholderText
                        self.fetchReviews()
                    } else {
                        self.showAlert(title: "Error", message: response.message ?? "Failed to submit review")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse response")
                }
            }
        }.resume()
    }
    
    private func addToCart() {
        guard let jwt = jwt, let secretKey = secretKey else {
            showAlert(title: "Error", message: "Please login to add items to cart")
            return
        }
        
        guard let url = URL(string: "https://cabnew.staging-rdegi.com/api/cart_insert.php") else {
            showAlert(title: "Error", message: "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let parameters = [
            "secretkey": secretKey,
            "jwt": jwt,
            "productid": productId,
            "productname": productName,
            "productprice": "\(productPrice)",
            "qty": "\(quantity)"
        ]
        
        let parameterString = parameters.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")" }
            .joined(separator: "&")
        
        request.httpBody = parameterString.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Error adding to cart: \(error.localizedDescription)")
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "No response data")
                }
                return
            }
            
            do {
                let response = try JSONDecoder().decode(APIResponse.self, from: data)
                DispatchQueue.main.async {
                    if response.status == "success" {
                        self.showAlert(title: "Success", message: "Product added to cart successfully!")
                    } else {
                        self.showAlert(title: "Error", message: response.message ?? "Failed to add product to cart")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(title: "Error", message: "Failed to parse response")
                }
            }
        }.resume()
    }
    
    // MARK: - Helper Methods
    private func loadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self, let data = data, error == nil else { return }
            
            DispatchQueue.main.async {
                self.productImageView.image = UIImage(data: data)
            }
        }.resume()
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func navigateToAddressView() {
        // You'll need to implement your AddressViewController here
         let addressViewController = AddressViewViewController()
         navigationController?.pushViewController(addressViewController, animated: true)
        
        // For now, just show an alert
        showAlert(title: "Buy Now", message: "Navigating to address selection...")
    }
}

// MARK: - UITextViewDelegate
extension CheckoutViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .placeholderText {
            textView.text = ""
            textView.textColor = .label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "Share your thoughts about this product..."
            textView.textColor = .placeholderText
        }
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension CheckoutViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return reviews.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewCell", for: indexPath) as? ReviewTableViewCell else {
            return UITableViewCell()
        }
        
        let review = reviews[indexPath.row]
        cell.configure(with: review)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}

// MARK: - ReviewTableViewCell
class ReviewTableViewCell: UITableViewCell {
    private let containerView = UIView()
    private let avatarView = UIView()
    private let avatarLabel = UILabel()
    private let usernameLabel = UILabel()
    private let dateLabel = UILabel()
    private let reviewLabel = UILabel()
    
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
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 8
        containerView.layer.borderColor = UIColor.systemGray5.cgColor
        containerView.layer.borderWidth = 1
        contentView.addSubview(containerView)
        
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.backgroundColor = UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 1.0)
        avatarView.layer.cornerRadius = 20
        containerView.addSubview(avatarView)
        
        avatarLabel.translatesAutoresizingMaskIntoConstraints = false
        avatarLabel.textColor = .white
        avatarLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        avatarLabel.textAlignment = .center
        avatarView.addSubview(avatarLabel)
        
        usernameLabel.translatesAutoresizingMaskIntoConstraints = false
        usernameLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        containerView.addSubview(usernameLabel)
        
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = UIFont.systemFont(ofSize: 12)
        dateLabel.textColor = .gray
        containerView.addSubview(dateLabel)
        
        reviewLabel.translatesAutoresizingMaskIntoConstraints = false
        reviewLabel.font = UIFont.systemFont(ofSize: 14)
        reviewLabel.numberOfLines = 0
        containerView.addSubview(reviewLabel)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            avatarView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            avatarView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            avatarView.widthAnchor.constraint(equalToConstant: 40),
            avatarView.heightAnchor.constraint(equalToConstant: 40),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            
            usernameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            usernameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 8),
            usernameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            dateLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 2),
            dateLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 8),
            dateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            reviewLabel.topAnchor.constraint(equalTo: avatarView.bottomAnchor, constant: 8),
            reviewLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            reviewLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            reviewLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with review: Review) {
        avatarLabel.text = review.username.isEmpty ? "A" : String(review.username.prefix(1).uppercased())
        usernameLabel.text = review.username
        dateLabel.text = review.date == "0000-00-00" ? "Recent" : review.date
        reviewLabel.text = review.review
    }
}


