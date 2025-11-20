//
//  AddressTableViewCell.swift
//  Maligaijamaan
//
//  Created by mano on 09/06/25.
//


import UIKit

// MARK: - AddressTableViewCell Protocol
protocol AddressTableViewCellDelegate: AnyObject {
    func addressCellDidTapEdit(_ cell: AddressTableViewCell)
    func addressCellDidTapDelete(_ cell: AddressTableViewCell)
}

class AddressTableViewCell: UITableViewCell {
    
    static let identifier = "AddressTableViewCell"
    
    weak var delegate: AddressTableViewCellDelegate?
    
    // MARK: - UI Components
    private let containerView = UIView()
    private let nameLabel = UILabel()
    private let phoneLabel = UILabel()
    private let addressLabel = UILabel()
    private let cityStateLabel = UILabel()
    private let pincodeLabel = UILabel()
    private let defaultBadge = UILabel()
    
    private let editButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let buttonStackView = UIStackView()
    
    // MARK: - Initialization
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        
        setupContainerView()
        setupLabels()
        setupButtons()
        setupConstraints()
    }
    
    private func setupContainerView() {
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowOpacity = 0.1
        containerView.layer.shadowRadius = 4
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.systemGray5.cgColor
        
        contentView.addSubview(containerView)
    }
    
    private func setupLabels() {
        // Name Label
        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 1
        
        // Phone Label
        phoneLabel.font = UIFont.systemFont(ofSize: 14)
        phoneLabel.textColor = .secondaryLabel
        phoneLabel.numberOfLines = 1
        
        // Address Label
        addressLabel.font = UIFont.systemFont(ofSize: 14)
        addressLabel.textColor = .label
        addressLabel.numberOfLines = 2
        
        // City State Label
        cityStateLabel.font = UIFont.systemFont(ofSize: 14)
        cityStateLabel.textColor = .label
        cityStateLabel.numberOfLines = 1
        
        // Pincode Label
        pincodeLabel.font = UIFont.systemFont(ofSize: 14)
        pincodeLabel.textColor = .secondaryLabel
        pincodeLabel.numberOfLines = 1
        
        // Default Badge
        defaultBadge.text = "DEFAULT"
        defaultBadge.font = UIFont.boldSystemFont(ofSize: 10)
        defaultBadge.textColor = .white
        defaultBadge.backgroundColor = UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 1.0)
        defaultBadge.textAlignment = .center
        defaultBadge.layer.cornerRadius = 8
        defaultBadge.clipsToBounds = true
        defaultBadge.isHidden = true
        
        [nameLabel, phoneLabel, addressLabel, cityStateLabel, pincodeLabel, defaultBadge].forEach {
            containerView.addSubview($0)
        }
    }
    
    private func setupButtons() {
        // Edit Button
        editButton.setImage(UIImage(systemName: "pencil"), for: .normal)
        editButton.tintColor = UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 1.0)
        editButton.backgroundColor = UIColor(red: 1.0, green: 0.757, blue: 0.027, alpha: 0.1)
        editButton.layer.cornerRadius = 20
        editButton.addTarget(self, action: #selector(editButtonTapped), for: .touchUpInside)
        
        // Delete Button
        deleteButton.setImage(UIImage(systemName: "trash"), for: .normal)
        deleteButton.tintColor = .systemRed
        deleteButton.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
        deleteButton.layer.cornerRadius = 20
        deleteButton.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        
        // Stack View
        buttonStackView.axis = .horizontal
        buttonStackView.distribution = .fillEqually
        buttonStackView.spacing = 8
        buttonStackView.addArrangedSubview(editButton)
        buttonStackView.addArrangedSubview(deleteButton)
        
        containerView.addSubview(buttonStackView)
    }
    
    private func setupConstraints() {
        [containerView, nameLabel, phoneLabel, addressLabel, cityStateLabel,
         pincodeLabel, defaultBadge, buttonStackView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            // Name Label
            nameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: defaultBadge.leadingAnchor, constant: -8),
            
            // Default Badge
            defaultBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            defaultBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            defaultBadge.widthAnchor.constraint(equalToConstant: 60),
            defaultBadge.heightAnchor.constraint(equalToConstant: 16),
            
            // Phone Label
            phoneLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            phoneLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            phoneLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // Address Label
            addressLabel.topAnchor.constraint(equalTo: phoneLabel.bottomAnchor, constant: 8),
            addressLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            addressLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // City State Label
            cityStateLabel.topAnchor.constraint(equalTo: addressLabel.bottomAnchor, constant: 4),
            cityStateLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            cityStateLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // Pincode Label
            pincodeLabel.topAnchor.constraint(equalTo: cityStateLabel.bottomAnchor, constant: 4),
            pincodeLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            pincodeLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            
            // Button Stack View
            buttonStackView.topAnchor.constraint(equalTo: pincodeLabel.bottomAnchor, constant: 16),
            buttonStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            buttonStackView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            buttonStackView.heightAnchor.constraint(equalToConstant: 40),
            
            // Button Constraints
            editButton.widthAnchor.constraint(equalToConstant: 40),
            editButton.heightAnchor.constraint(equalToConstant: 40),
            deleteButton.widthAnchor.constraint(equalToConstant: 40),
            deleteButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    // MARK: - Configuration
    func configure(with address: Address) {
        nameLabel.text = address.name ?? "Unknown"
        phoneLabel.text = address.phonenumber ?? "No phone number"
        
        // Construct address string
        var addressComponents: [String] = []
        
        if let doorNo = address.doorNo, !doorNo.isEmpty {
            addressComponents.append(doorNo)
        }
        
        if let street = address.streetVillage, !street.isEmpty {
            addressComponents.append(street)
        }
        
        if let addressLine1 = address.addressLine1, !addressLine1.isEmpty {
            addressComponents.append(addressLine1)
        }
        
        if let addressLine2 = address.addressLine2, !addressLine2.isEmpty {
            addressComponents.append(addressLine2)
        }
        
        addressLabel.text = addressComponents.joined(separator: ", ")
        
        // City and State
        var cityStateComponents: [String] = []
        if let city = address.city, !city.isEmpty {
            cityStateComponents.append(city)
        }
        if let state = address.state, !state.isEmpty {
            cityStateComponents.append(state)
        }
        cityStateLabel.text = cityStateComponents.joined(separator: ", ")
        
        // Pincode
        if let pincode = address.pincode, !pincode.isEmpty {
            pincodeLabel.text = "PIN: \(pincode)"
        } else {
            pincodeLabel.text = "PIN: Not specified"
        }
        
        // Default badge
        if let isDefault = address.isDefault, isDefault == "1" || isDefault.lowercased() == "true" {
            defaultBadge.isHidden = false
        } else {
            defaultBadge.isHidden = true
        }
    }
    
    // MARK: - Actions
    @objc private func editButtonTapped() {
        delegate?.addressCellDidTapEdit(self)
    }
    
    @objc private func deleteButtonTapped() {
        delegate?.addressCellDidTapDelete(self)
    }
    
    // MARK: - Reuse
    override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        phoneLabel.text = nil
        addressLabel.text = nil
        cityStateLabel.text = nil
        pincodeLabel.text = nil
        defaultBadge.isHidden = true
    }
}
