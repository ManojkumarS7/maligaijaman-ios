import UIKit

class OrderVerifyViewController: UIViewController {
 
    // MARK: - Properties
    private var selectedAddress: [String: Any]
    private var productDetails: [[String: Any]] = []
    private var totalAmount: Double = 0.0
    private var discount: Double = 0.0
    private var finalAmount: Double = 0.0
    private var jwt: String?
    private var secretKey: String?
    private var userId: String?
    private var vendorId: String?
    private var isFromCart: Bool = false
    private var couponApplied: Bool = false
    private var appliedCouponCode: String = ""
    
    private var tableViewHeightConstraint: NSLayoutConstraint!
    
    // Available coupon codes with their discount percentages
    private let availableCoupons: [String: Double] = [
        "FLAT50": 20.0,
        "FIRSTORDER50": 50.0,
        "WELCOME15": 15.0,
        "FIRST25": 25.0,
        "SUPER50": 15.0
    ]
    
    // MARK: - Colors
    private let primaryGreen = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
    private let accentOrange = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // Address Section
    private let addressContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let addressTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Delivery Address"
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private let addressIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "mappin.and.ellipse")
        imageView.tintColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let addressLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .darkGray
        label.numberOfLines = 0
        return label
    }()
    
    // Products Section
    private let productsSectionView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let productsTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Order Summary"
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private let productsIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "cart.fill")
        imageView.tintColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let tableView: UITableView = {
        let table = UITableView()
        table.separatorStyle = .none
        table.backgroundColor = .clear
        table.isScrollEnabled = false
        return table
    }()
    
    // Available Coupons Section
    private let availableCouponsLabel: UILabel = {
        let label = UILabel()
        label.text = "Available Coupons"
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private lazy var couponsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 140, height: 80)
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(CouponCollectionCell.self, forCellWithReuseIdentifier: "CouponCell")
        return cv
    }()
    
    // Apply Coupon Section
    private let couponContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let couponTitleStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()
    
    private let couponIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "tag.fill")
        imageView.tintColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let couponTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Apply Coupon Code"
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.textColor = .black
        return label
    }()
    
    // Input Section (shown when no coupon applied)
    private let inputContainerView: UIView = {
        let view = UIView()
        return view
    }()
    
    private let couponTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Enter coupon code"
        textField.borderStyle = .roundedRect
        textField.backgroundColor = .white
        textField.autocapitalizationType = .allCharacters
        textField.layer.cornerRadius = 8
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor(red: 220/255, green: 220/255, blue: 220/255, alpha: 1.0).cgColor
        return textField
    }()
    
    private lazy var applyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Apply", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        button.backgroundColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(applyButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // Applied Coupon View (shown when coupon is applied)
    private let appliedCouponContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 232/255, green: 245/255, blue: 233/255, alpha: 1.0)
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(red: 129/255, green: 199/255, blue: 132/255, alpha: 1.0).cgColor
        view.isHidden = true
        return view
    }()
    
    private let checkIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        imageView.tintColor = .systemGreen
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let appliedCouponStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 2
        stack.alignment = .leading
        return stack
    }()
    
    private let appliedCouponCodeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)
        return label
    }()
    
    private let appliedSavingsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = UIColor(red: 46/255, green: 125/255, blue: 50/255, alpha: 1.0)
        return label
    }()
    
    private lazy var removeCouponButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        button.tintColor = .systemRed
        button.addTarget(self, action: #selector(removeCouponTapped), for: .touchUpInside)
        return button
    }()
    
    // Price Details Section
    private let priceContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        view.layer.shadowOpacity = 0.1
        return view
    }()
    
    private let subtotalStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        return stack
    }()
    
    private let subtotalLabel: UILabel = {
        let label = UILabel()
        label.text = "Subtotal:"
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .black
        return label
    }()
    
    private let subtotalAmountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .black
        label.textAlignment = .right
        return label
    }()
    
    private let discountStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        stack.isHidden = true
        return stack
    }()
    
    private let discountLabel: UILabel = {
        let label = UILabel()
        label.text = "Discount:"
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .systemGreen
        return label
    }()
    
    private let discountAmountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 15)
        label.textColor = .systemGreen
        label.textAlignment = .right
        return label
    }()
    
    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 220/255, green: 220/255, blue: 220/255, alpha: 1.0)
        return view
    }()
    
    private let totalStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        return stack
    }()
    
    private let totalLabel: UILabel = {
        let label = UILabel()
        label.text = "Total Amount:"
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = .black
        return label
    }()
    
    private let totalAmountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.textAlignment = .right
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private let savingsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        label.textColor = .systemGreen
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
    
    // Proceed Button
    private let proceedButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Proceed to Payment", for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.4).cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 1.0
        return button
    }()
    
    // MARK: - Initialization
    init(selectedAddress: [String: Any]) {
        self.selectedAddress = selectedAddress
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        saveFullAddress()
        fetchProductDetails()
    }
    
    // MARK: - UI Setup
    private func setupNavigationBar() {
        title = "Order Details"
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = primaryGreen
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 245/255, alpha: 1.0)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Address section
        contentView.addSubview(addressContainerView)
        addressContainerView.addSubview(addressIconView)
        addressContainerView.addSubview(addressTitleLabel)
        addressContainerView.addSubview(addressLabel)
        
        // Products section
        contentView.addSubview(productsSectionView)
        productsSectionView.addSubview(productsIconView)
        productsSectionView.addSubview(productsTitleLabel)
        productsSectionView.addSubview(tableView)
        
        // Available coupons
        contentView.addSubview(availableCouponsLabel)
        contentView.addSubview(couponsCollectionView)
        
        // Coupon section
        contentView.addSubview(couponContainerView)
        couponTitleStack.addArrangedSubview(couponIconView)
        couponTitleStack.addArrangedSubview(couponTitleLabel)
        couponContainerView.addSubview(couponTitleStack)
        
        // Input section
        inputContainerView.addSubview(couponTextField)
        inputContainerView.addSubview(applyButton)
        couponContainerView.addSubview(inputContainerView)
        
        // Applied coupon section
        appliedCouponStack.addArrangedSubview(appliedCouponCodeLabel)
        appliedCouponStack.addArrangedSubview(appliedSavingsLabel)
        appliedCouponContainer.addSubview(checkIconView)
        appliedCouponContainer.addSubview(appliedCouponStack)
        appliedCouponContainer.addSubview(removeCouponButton)
        couponContainerView.addSubview(appliedCouponContainer)
        
        // Price section
        contentView.addSubview(priceContainerView)
        subtotalStack.addArrangedSubview(subtotalLabel)
        subtotalStack.addArrangedSubview(subtotalAmountLabel)
        discountStack.addArrangedSubview(discountLabel)
        discountStack.addArrangedSubview(discountAmountLabel)
        totalStack.addArrangedSubview(totalLabel)
        totalStack.addArrangedSubview(totalAmountLabel)
        
        priceContainerView.addSubview(subtotalStack)
        priceContainerView.addSubview(discountStack)
        priceContainerView.addSubview(dividerView)
        priceContainerView.addSubview(totalStack)
        priceContainerView.addSubview(savingsLabel)
        
        contentView.addSubview(proceedButton)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(OrderCartTableViewCell.self, forCellReuseIdentifier: "OrderCartCell")
        
        proceedButton.addTarget(self, action: #selector(proceedButtonTapped), for: .touchUpInside)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        addressContainerView.translatesAutoresizingMaskIntoConstraints = false
        addressIconView.translatesAutoresizingMaskIntoConstraints = false
        addressTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        addressLabel.translatesAutoresizingMaskIntoConstraints = false
        productsSectionView.translatesAutoresizingMaskIntoConstraints = false
        productsIconView.translatesAutoresizingMaskIntoConstraints = false
        productsTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        availableCouponsLabel.translatesAutoresizingMaskIntoConstraints = false
        couponsCollectionView.translatesAutoresizingMaskIntoConstraints = false
        couponContainerView.translatesAutoresizingMaskIntoConstraints = false
        couponTitleStack.translatesAutoresizingMaskIntoConstraints = false
        couponIconView.translatesAutoresizingMaskIntoConstraints = false
        inputContainerView.translatesAutoresizingMaskIntoConstraints = false
        couponTextField.translatesAutoresizingMaskIntoConstraints = false
        applyButton.translatesAutoresizingMaskIntoConstraints = false
        appliedCouponContainer.translatesAutoresizingMaskIntoConstraints = false
        checkIconView.translatesAutoresizingMaskIntoConstraints = false
        appliedCouponStack.translatesAutoresizingMaskIntoConstraints = false
        removeCouponButton.translatesAutoresizingMaskIntoConstraints = false
        priceContainerView.translatesAutoresizingMaskIntoConstraints = false
        subtotalStack.translatesAutoresizingMaskIntoConstraints = false
        discountStack.translatesAutoresizingMaskIntoConstraints = false
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        totalStack.translatesAutoresizingMaskIntoConstraints = false
        savingsLabel.translatesAutoresizingMaskIntoConstraints = false
        proceedButton.translatesAutoresizingMaskIntoConstraints = false
        
        tableViewHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: 120)
        
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Address
            addressContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            addressContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            addressContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            addressIconView.topAnchor.constraint(equalTo: addressContainerView.topAnchor, constant: 16),
            addressIconView.leadingAnchor.constraint(equalTo: addressContainerView.leadingAnchor, constant: 16),
            addressIconView.widthAnchor.constraint(equalToConstant: 24),
            addressIconView.heightAnchor.constraint(equalToConstant: 24),
            
            addressTitleLabel.centerYAnchor.constraint(equalTo: addressIconView.centerYAnchor),
            addressTitleLabel.leadingAnchor.constraint(equalTo: addressIconView.trailingAnchor, constant: 12),
            
            addressLabel.topAnchor.constraint(equalTo: addressTitleLabel.bottomAnchor, constant: 12),
            addressLabel.leadingAnchor.constraint(equalTo: addressContainerView.leadingAnchor, constant: 16),
            addressLabel.trailingAnchor.constraint(equalTo: addressContainerView.trailingAnchor, constant: -16),
            addressLabel.bottomAnchor.constraint(equalTo: addressContainerView.bottomAnchor, constant: -16),
            
            // Products
            productsSectionView.topAnchor.constraint(equalTo: addressContainerView.bottomAnchor, constant: 16),
            productsSectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            productsSectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            productsIconView.topAnchor.constraint(equalTo: productsSectionView.topAnchor, constant: 16),
            productsIconView.leadingAnchor.constraint(equalTo: productsSectionView.leadingAnchor, constant: 16),
            productsIconView.widthAnchor.constraint(equalToConstant: 24),
            productsIconView.heightAnchor.constraint(equalToConstant: 24),
            
            productsTitleLabel.centerYAnchor.constraint(equalTo: productsIconView.centerYAnchor),
            productsTitleLabel.leadingAnchor.constraint(equalTo: productsIconView.trailingAnchor, constant: 12),
            
            tableView.topAnchor.constraint(equalTo: productsTitleLabel.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: productsSectionView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: productsSectionView.trailingAnchor),
            tableViewHeightConstraint,
            tableView.bottomAnchor.constraint(equalTo: productsSectionView.bottomAnchor, constant: -12),
            
            // Available Coupons
            availableCouponsLabel.topAnchor.constraint(equalTo: productsSectionView.bottomAnchor, constant: 20),
            availableCouponsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            couponsCollectionView.topAnchor.constraint(equalTo: availableCouponsLabel.bottomAnchor, constant: 10),
            couponsCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            couponsCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            couponsCollectionView.heightAnchor.constraint(equalToConstant: 80),
            
            // Coupon Container
            couponContainerView.topAnchor.constraint(equalTo: couponsCollectionView.bottomAnchor, constant: 16),
            couponContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            couponContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            couponTitleStack.topAnchor.constraint(equalTo: couponContainerView.topAnchor, constant: 16),
            couponTitleStack.leadingAnchor.constraint(equalTo: couponContainerView.leadingAnchor, constant: 16),
            
            couponIconView.widthAnchor.constraint(equalToConstant: 20),
            couponIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // Input Container
            inputContainerView.topAnchor.constraint(equalTo: couponTitleStack.bottomAnchor, constant: 12),
            inputContainerView.leadingAnchor.constraint(equalTo: couponContainerView.leadingAnchor, constant: 16),
            inputContainerView.trailingAnchor.constraint(equalTo: couponContainerView.trailingAnchor, constant: -16),
            inputContainerView.bottomAnchor.constraint(equalTo: couponContainerView.bottomAnchor, constant: -16),
            inputContainerView.heightAnchor.constraint(equalToConstant: 44),
            
            couponTextField.topAnchor.constraint(equalTo: inputContainerView.topAnchor),
            couponTextField.leadingAnchor.constraint(equalTo: inputContainerView.leadingAnchor),
            couponTextField.bottomAnchor.constraint(equalTo: inputContainerView.bottomAnchor),
            
            applyButton.topAnchor.constraint(equalTo: inputContainerView.topAnchor),
            applyButton.leadingAnchor.constraint(equalTo: couponTextField.trailingAnchor, constant: 8),
            applyButton.trailingAnchor.constraint(equalTo: inputContainerView.trailingAnchor),
            applyButton.bottomAnchor.constraint(equalTo: inputContainerView.bottomAnchor),
            applyButton.widthAnchor.constraint(equalToConstant: 80),
            
            // Applied Coupon Container
            appliedCouponContainer.topAnchor.constraint(equalTo: couponTitleStack.bottomAnchor, constant: 12),
            appliedCouponContainer.leadingAnchor.constraint(equalTo: couponContainerView.leadingAnchor, constant: 16),
            appliedCouponContainer.trailingAnchor.constraint(equalTo: couponContainerView.trailingAnchor, constant: -16),
            appliedCouponContainer.bottomAnchor.constraint(equalTo: couponContainerView.bottomAnchor, constant: -16),
            
            checkIconView.leadingAnchor.constraint(equalTo: appliedCouponContainer.leadingAnchor, constant: 12),
            checkIconView.centerYAnchor.constraint(equalTo: appliedCouponContainer.centerYAnchor),
            checkIconView.widthAnchor.constraint(equalToConstant: 20),
            checkIconView.heightAnchor.constraint(equalToConstant: 20),
            
            appliedCouponStack.leadingAnchor.constraint(equalTo: checkIconView.trailingAnchor, constant: 8),
            appliedCouponStack.centerYAnchor.constraint(equalTo: appliedCouponContainer.centerYAnchor),
            appliedCouponStack.topAnchor.constraint(greaterThanOrEqualTo: appliedCouponContainer.topAnchor, constant: 12),
            appliedCouponStack.bottomAnchor.constraint(lessThanOrEqualTo: appliedCouponContainer.bottomAnchor, constant: -12),
            
            removeCouponButton.leadingAnchor.constraint(equalTo: appliedCouponStack.trailingAnchor, constant: 8),
            removeCouponButton.trailingAnchor.constraint(equalTo: appliedCouponContainer.trailingAnchor, constant: -12),
            removeCouponButton.centerYAnchor.constraint(equalTo: appliedCouponContainer.centerYAnchor),
            removeCouponButton.widthAnchor.constraint(equalToConstant: 30),
            removeCouponButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Price Container
            priceContainerView.topAnchor.constraint(equalTo: couponContainerView.bottomAnchor, constant: 16),
            priceContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            priceContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            subtotalStack.topAnchor.constraint(equalTo: priceContainerView.topAnchor, constant: 16),
            subtotalStack.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor, constant: 16),
            subtotalStack.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor, constant: -16),
            
            discountStack.topAnchor.constraint(equalTo: subtotalStack.bottomAnchor, constant: 8),
            discountStack.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor, constant: 16),
            discountStack.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor, constant: -16),
            
            dividerView.topAnchor.constraint(equalTo: discountStack.bottomAnchor, constant: 12),
            dividerView.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor, constant: 16),
            dividerView.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor, constant: -16),
            dividerView.heightAnchor.constraint(equalToConstant: 1),
            
            totalStack.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 12),
            totalStack.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor, constant: 16),
            totalStack.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor, constant: -16),
            
            savingsLabel.topAnchor.constraint(equalTo: totalStack.bottomAnchor, constant: 8),
            savingsLabel.leadingAnchor.constraint(equalTo: priceContainerView.leadingAnchor, constant: 16),
            savingsLabel.trailingAnchor.constraint(equalTo: priceContainerView.trailingAnchor, constant: -16),
            savingsLabel.bottomAnchor.constraint(equalTo: priceContainerView.bottomAnchor, constant: -16),
            
            // Proceed Button
            proceedButton.topAnchor.constraint(equalTo: priceContainerView.bottomAnchor, constant: 24),
            proceedButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            proceedButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            proceedButton.heightAnchor.constraint(equalToConstant: 56),
            proceedButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
        
        // Update divider constraint when discount is hidden
        updateDividerConstraint()
    }
    
    private func updateDividerConstraint() {
        if discountStack.isHidden {
            dividerView.topAnchor.constraint(equalTo: subtotalStack.bottomAnchor, constant: 12).isActive = true
        }
    }
    
    // MARK: - Data Methods
    private func saveFullAddress() {
        let addressLine1 = selectedAddress["address_line1"] as? String ?? ""
        let addressLine2 = selectedAddress["address_line2"] as? String ?? ""
        let city = selectedAddress["city"] as? String ?? ""
        let state = selectedAddress["state"] as? String ?? ""
        let pincode = selectedAddress["pincode"] as? String ?? ""
        
        let fullAddress = "\(addressLine1), \(addressLine2), \(city), \(state), \(pincode)"
        UserDefaults.standard.set(fullAddress, forKey: "address")
        addressLabel.text = fullAddress
    }
    
    private func fetchProductDetails() {
        let buttonId = UserDefaults.standard.string(forKey: "button_id") ?? ""
        
        jwt = UserDefaults.standard.string(forKey: "jwt")
        secretKey = UserDefaults.standard.string(forKey: "key")
        userId = UserDefaults.standard.string(forKey: "user_id")
        
        if buttonId == "1" || buttonId == "01" {
            isFromCart = false
            fetchSingleProductFromStorage()
        } else if buttonId == "2" || buttonId == "02" {
            isFromCart = true
            fetchCartProductsFromAPI()
        } else {
            showAlert(message: "Unable to determine product fetch method")
        }
    }
    
    private func fetchSingleProductFromStorage() {
        let productId = UserDefaults.standard.string(forKey: "product_id")
        let productName = UserDefaults.standard.string(forKey: "product_name")
        let productPrice = UserDefaults.standard.string(forKey: "product_price")
        let productQuantity = UserDefaults.standard.string(forKey: "product_quantity")
        let productImage = UserDefaults.standard.string(forKey: "product_image")
        vendorId = UserDefaults.standard.string(forKey: "vendor_id")
        
        if let id = productId, let name = productName, let price = productPrice {
            let product: [String: Any] = [
                "id": id,
                "Product_name": name,
                "product_price": price,
                "Product_qty": productQuantity ?? "1",
                "img_path": productImage ?? "",
                "vendor_id": vendorId ?? ""
            ]
            
            productDetails = [product]
            
            let priceValue = Double(price) ?? 0.0
            let quantityValue = Double(productQuantity ?? "1") ?? 1.0
            totalAmount = priceValue * quantityValue
            finalAmount = totalAmount
            
            DispatchQueue.main.async {
                self.updateUI()
            }
        } else {
            showAlert(message: "Unable to load product details")
        }
    }
    
    private func fetchCartProductsFromAPI() {
        guard let jwt = jwt, let secretKey = secretKey else {
            showAlert(message: "Authentication tokens not found")
            return
        }
        
        let urlString = "https://cabnew.staging-rdegi.com/api/cart.php?jwt=\(jwt)&secretkey=\(secretKey)"
        guard let url = URL(string: urlString) else {
            showAlert(message: "Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.showAlert(message: "Network error: \(error.localizedDescription)")
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                DispatchQueue.main.async {
                    self.showAlert(message: "Server error")
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    self.showAlert(message: "No data received")
                }
                return
            }
            
            do {
                let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
                
                if let cartItems = jsonObject as? [[String: Any]] {
                    self.productDetails = cartItems
                    
                    self.totalAmount = cartItems.reduce(0.0) { total, item in
                        let price = Double("\(item["product_price"] ?? "0.0")") ?? 0.0
                        let quantity = Int("\(item["Product_qty"] ?? "1")") ?? 1
                        return total + (price * Double(quantity))
                    }
                    
                    self.finalAmount = self.totalAmount
                    
                    if let firstItem = cartItems.first {
                        self.vendorId = "\(firstItem["vendor_id"] ?? "")"
                    }
                    
                    DispatchQueue.main.async {
                        self.updateUI()
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.showAlert(message: "Error parsing response")
                }
            }
        }.resume()
    }
    
    private func updateUI() {
        subtotalAmountLabel.text = "₹\(String(format: "%.2f", totalAmount))"
        totalAmountLabel.text = "₹\(String(format: "%.2f", finalAmount))"
        
        if couponApplied {
            discountAmountLabel.text = "- ₹\(String(format: "%.2f", discount))"
            savingsLabel.text = "You saved ₹\(String(format: "%.2f", discount))!"
            discountStack.isHidden = false
            savingsLabel.isHidden = false
        } else {
            discountStack.isHidden = true
            savingsLabel.isHidden = true
        }
        
        tableViewHeightConstraint.constant = CGFloat(productDetails.count * 120)
        tableView.reloadData()
        contentView.layoutIfNeeded()
    }
    
    // MARK: - Coupon Methods
    @objc private func applyButtonTapped() {
        guard let couponCode = couponTextField.text?.trimmingCharacters(in: .whitespaces).uppercased(),
              !couponCode.isEmpty else {
            showToast(message: "Please enter a coupon code")
            return
        }
        
        applyCoupon(couponCode)
    }
    
    private func applyCoupon(_ code: String) {
        if let discountPercentage = availableCoupons[code] {
            discount = (totalAmount * discountPercentage) / 100
            finalAmount = totalAmount - discount
            couponApplied = true
            appliedCouponCode = code
            
            // Update UI
            inputContainerView.isHidden = true
            appliedCouponContainer.isHidden = false
            appliedCouponCodeLabel.text = "Coupon Applied: \(code)"
            appliedSavingsLabel.text = "You saved ₹\(String(format: "%.2f", discount))"
            
            updateUI()
            showToast(message: "Coupon applied! You saved ₹\(String(format: "%.2f", discount))", isSuccess: true)
        } else {
            showToast(message: "Invalid coupon code")
        }
    }
    
    @objc private func removeCouponTapped() {
        discount = 0.0
        finalAmount = totalAmount
        couponApplied = false
        appliedCouponCode = ""
        
        couponTextField.text = ""
        inputContainerView.isHidden = false
        appliedCouponContainer.isHidden = true
        
        updateUI()
        showToast(message: "Coupon removed")
    }
    
    private func showToast(message: String, isSuccess: Bool = false) {
        let toastLabel = UILabel()
        toastLabel.backgroundColor = isSuccess ? UIColor.systemGreen.withAlphaComponent(0.9) : UIColor.systemRed.withAlphaComponent(0.9)
        toastLabel.textColor = .white
        toastLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        toastLabel.textAlignment = .center
        toastLabel.text = message
        toastLabel.alpha = 0.0
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        toastLabel.numberOfLines = 0
        
        let maxWidth = view.frame.size.width - 64
        let size = toastLabel.sizeThatFits(CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude))
        toastLabel.frame = CGRect(x: (view.frame.size.width - size.width - 32) / 2,
                                  y: view.frame.size.height - 150,
                                  width: size.width + 32,
                                  height: size.height + 20)
        
        view.addSubview(toastLabel)
        
        UIView.animate(withDuration: 0.3, animations: {
            toastLabel.alpha = 1.0
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 2.0, options: .curveEaseOut, animations: {
                toastLabel.alpha = 0.0
            }) { _ in
                toastLabel.removeFromSuperview()
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    // MARK: - Actions
    @objc private func proceedButtonTapped() {
        let paymentOptionsVC = PaymentOptionsViewController()
        navigationController?.pushViewController(paymentOptionsVC, animated: true)
    }
}

// MARK: - UITableView DataSource & Delegate
extension OrderVerifyViewController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return productDetails.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderCartCell", for: indexPath) as! OrderCartTableViewCell
        let product = productDetails[indexPath.row]
        cell.configure(with: product)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
}

// MARK: - UICollectionView DataSource & Delegate
extension OrderVerifyViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return availableCoupons.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CouponCell", for: indexPath) as! CouponCollectionCell
        let coupon = Array(availableCoupons.sorted { $0.key < $1.key })[indexPath.item]
        cell.configure(code: coupon.key, discount: coupon.value)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let coupon = Array(availableCoupons.sorted { $0.key < $1.key })[indexPath.item]
        couponTextField.text = coupon.key
        
        UIPasteboard.general.string = coupon.key
        showToast(message: "Coupon code copied! Tap 'Apply' to use it.", isSuccess: true)
    }
}

// MARK: - Coupon Collection Cell
class CouponCollectionCell: UICollectionViewCell {
    
    private let gradientLayer = CAGradientLayer()
    
    private let codeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.textColor = .white
        label.textAlignment = .left
        return label
    }()
    
    private let copyIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "doc.on.doc")
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let discountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .left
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
        contentView.layer.cornerRadius = 8
        contentView.layer.borderWidth = 2
        contentView.layer.borderColor = UIColor.white.cgColor
        contentView.clipsToBounds = true
        
        gradientLayer.colors = [
            UIColor(red: 46/255, green: 125/255, blue: 50/255, alpha: 1.0).cgColor,
            UIColor(red: 76/255, green: 175/255, blue: 80/255, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        contentView.layer.insertSublayer(gradientLayer, at: 0)
        
        contentView.addSubview(codeLabel)
        contentView.addSubview(copyIcon)
        contentView.addSubview(discountLabel)
        
        codeLabel.translatesAutoresizingMaskIntoConstraints = false
        copyIcon.translatesAutoresizingMaskIntoConstraints = false
        discountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            codeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            codeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            
            copyIcon.centerYAnchor.constraint(equalTo: codeLabel.centerYAnchor),
            copyIcon.leadingAnchor.constraint(equalTo: codeLabel.trailingAnchor, constant: 6),
            copyIcon.widthAnchor.constraint(equalToConstant: 14),
            copyIcon.heightAnchor.constraint(equalToConstant: 14),
            
            discountLabel.topAnchor.constraint(equalTo: codeLabel.bottomAnchor, constant: 4),
            discountLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            discountLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12)
        ])
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = contentView.bounds
    }
    
    func configure(code: String, discount: Double) {
        codeLabel.text = code
        discountLabel.text = "Save \(Int(discount))%"
    }
}

// MARK: - Order Cart Cell
class OrderCartTableViewCell: UITableViewCell {
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(red: 230/255, green: 230/255, blue: 230/255, alpha: 1.0).cgColor
        return view
    }()
    
    private let productImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        iv.backgroundColor = UIColor(red: 245/255, green: 245/255, blue: 245/255, alpha: 1.0)
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .black
        label.numberOfLines = 2
        return label
    }()
    
    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = UIColor(red: 60/255, green: 118/255, blue: 40/255, alpha: 1.0)
        return label
    }()
    
    private let qtyBadge: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 0.2)
        view.layer.cornerRadius = 4
        return view
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor(red: 255/255, green: 167/255, blue: 38/255, alpha: 1.0)
        return label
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
        containerView.addSubview(productImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(priceLabel)
        containerView.addSubview(qtyBadge)
        qtyBadge.addSubview(quantityLabel)
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        productImageView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        qtyBadge.translatesAutoresizingMaskIntoConstraints = false
        quantityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            productImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            productImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            productImageView.widthAnchor.constraint(equalToConstant: 80),
            productImageView.heightAnchor.constraint(equalToConstant: 80),
            
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            priceLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            priceLabel.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            
            qtyBadge.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 6),
            qtyBadge.leadingAnchor.constraint(equalTo: productImageView.trailingAnchor, constant: 12),
            qtyBadge.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -12),
            
            quantityLabel.topAnchor.constraint(equalTo: qtyBadge.topAnchor, constant: 4),
            quantityLabel.leadingAnchor.constraint(equalTo: qtyBadge.leadingAnchor, constant: 8),
            quantityLabel.trailingAnchor.constraint(equalTo: qtyBadge.trailingAnchor, constant: -8),
            quantityLabel.bottomAnchor.constraint(equalTo: qtyBadge.bottomAnchor, constant: -4)
        ])
    }

    func configure(with product: [String: Any]) {
        nameLabel.text = product["Product_name"] as? String ?? "N/A"
        priceLabel.text = "₹\(product["product_price"] as? String ?? "0.0")"
        quantityLabel.text = "Qty: \(product["Product_qty"] as? String ?? "1")"
        
        if let imagePath = product["img_path"] as? String, !imagePath.isEmpty,
           let url = URL(string: imagePath) {
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data {
                    DispatchQueue.main.async {
                        self.productImageView.image = UIImage(data: data)
                    }
                }
            }.resume()
        } else {
            productImageView.image = UIImage(systemName: "photo")
            productImageView.tintColor = .systemGray3
        }
    }
}
