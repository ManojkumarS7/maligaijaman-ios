//
//  AboutViewController.swift
//  Maligaijamaan
//
//  Created by mano on 02/07/25.
//

import UIKit
import SafariServices

class UserAboutViewController: UIViewController {
    
    // MARK: - Properties
    private let appVersion = "1.0"
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0).cgColor // #FFC530
        view.layer.cornerRadius = 65
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFit
        iv.image = UIImage(named: "logo") ?? UIImage(systemName: "shippingbox")
        iv.tintColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0) // #FFC530
        return iv
    }()
    
    private let appNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Maligaijamaan"
        label.font = UIFont.boldSystemFont(ofSize: 28)
        label.textColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)// #333333
        label.textAlignment = .center
        return label
    }()
    
    private let versionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    private let copyrightLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .gray
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "About"
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        
        setupUI()
//        setupNavigationBar()
        versionLabel.text = "Version \(appVersion)"
        
        let currentYear = Calendar.current.component(.year, from: Date())
        copyrightLabel.text = "© \(currentYear) Maligaijamaan. All rights reserved."
    }
    
    // MARK: - Setup
    private func setupNavigationBar() {
        title = "About"
        navigationController?.navigationBar.barTintColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0) // #FFC530
        navigationController?.navigationBar.titleTextAttributes = [
            .font: UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.black
        ]
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 27/255, green: 94/255, blue: 32/255, alpha: 1.0)// #F5F5F5
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        // Add logo and app info
        contentView.addSubview(logoContainer)
        logoContainer.addSubview(logoImageView)
        contentView.addSubview(appNameLabel)
        contentView.addSubview(versionLabel)
        
        // Add info cards
        let aboutUsCard = createInfoCard(
            title: "About Us",
            content: "Welcome to Maligaijamaan — Tamil Nadu's vibrant multivendor grocery hub, We're revolutionizing everyday shopping by bringing your trusted neighborhood vendors online. Imagine browsing a marketplace filled with fresh produce, everyday essentials, and household staples — all at your fingertips, with just a few clicks."
        )
        contentView.addSubview(aboutUsCard)
        
        let missionCard = createInfoCard(
            title: "Our Mission",
            content: "At Maligaijamaan, community and convenience go hand in hand. Our platform connects you directly to local sellers, offering a seamless experience to compare, select, and order groceries from the comfort of your home. Fast, reliable, and packed with quality — we deliver freshness straight to your doorstep."
        )
        contentView.addSubview(missionCard)
        
        let contactCard = createInfoCard(
            title: "Contact Us",
            content: "Email: info@rdegi.com\nPhone: +91 78452 98544\nAddress: AIC Raise Startup Incubation Centre, Coimbatore – 641 021."
        )
        contentView.addSubview(contactCard)
        
        let termsCard = createInfoCard(
            title: "Terms & Privacy Policy",
            content: "By using our app, you agree to our Terms of Service and Privacy Policy. These documents outline how we collect, use, and protect your data, as well as your rights and responsibilities as a user.",
            hasLinks: true
        )
        contentView.addSubview(termsCard)
        
        // Add copyright
        contentView.addSubview(copyrightLabel)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            logoContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
            logoContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoContainer.widthAnchor.constraint(equalToConstant: 130),
            logoContainer.heightAnchor.constraint(equalToConstant: 130),
            
            logoImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logoImageView.centerYAnchor.constraint(equalTo: logoContainer.centerYAnchor),
            logoImageView.widthAnchor.constraint(equalToConstant: 80),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),
            
            appNameLabel.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 24),
            appNameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            appNameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            versionLabel.topAnchor.constraint(equalTo: appNameLabel.bottomAnchor, constant: 8),
            versionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            versionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            aboutUsCard.topAnchor.constraint(equalTo: versionLabel.bottomAnchor, constant: 32),
            aboutUsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            aboutUsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            missionCard.topAnchor.constraint(equalTo: aboutUsCard.bottomAnchor, constant: 16),
            missionCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            missionCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            contactCard.topAnchor.constraint(equalTo: missionCard.bottomAnchor, constant: 16),
            contactCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contactCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            termsCard.topAnchor.constraint(equalTo: contactCard.bottomAnchor, constant: 16),
            termsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            termsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            copyrightLabel.topAnchor.constraint(equalTo: termsCard.bottomAnchor, constant: 16),
            copyrightLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            copyrightLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            copyrightLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])
    }
    
    private func createInfoCard(title: String, content: String, hasLinks: Bool = false) -> UIView {
        let cardView = UIView()
        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 8
        cardView.layer.shadowColor = UIColor.gray.cgColor
        cardView.layer.shadowOpacity = 0.1
        cardView.layer.shadowOffset = CGSize(width: 0, height: 1)
        cardView.layer.shadowRadius = 3
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0) // #333333
        
        let contentLabel = UILabel()
        contentLabel.translatesAutoresizingMaskIntoConstraints = false
        contentLabel.text = content
        contentLabel.font = UIFont.systemFont(ofSize: 16)
        contentLabel.textColor = UIColor(white: 0.13, alpha: 1.0) // #black87
        contentLabel.numberOfLines = 0
        contentLabel.lineBreakMode = .byWordWrapping
        
        if hasLinks {
            // For links, we'll use a text view with tappable links
            let textView = UITextView()
            textView.translatesAutoresizingMaskIntoConstraints = false
            textView.isEditable = false
            textView.isScrollEnabled = false
            textView.backgroundColor = .clear
            textView.font = UIFont.systemFont(ofSize: 16)
            textView.textColor = UIColor(white: 0.13, alpha: 1.0) // #black87
            textView.dataDetectorTypes = .link
            
            let attributedString = NSMutableAttributedString(string: content)
            
            // Find and style the links
            let termsRange = (content as NSString).range(of: "Terms of Service")
            let privacyRange = (content as NSString).range(of: "Privacy Policy")
            
            attributedString.addAttribute(.foregroundColor, value: UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0), range: termsRange)
            attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: termsRange)
            
            attributedString.addAttribute(.foregroundColor, value: UIColor(red: 1.0, green: 0.772, blue: 0.188, alpha: 1.0), range: privacyRange)
            attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: privacyRange)
            
            textView.attributedText = attributedString
            
            // Add tap gesture recognizer for custom link handling
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleLinkTap(_:)))
            textView.addGestureRecognizer(tapGesture)
            
            cardView.addSubview(titleLabel)
            cardView.addSubview(textView)
            
            NSLayoutConstraint.activate([
                titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
                titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
                titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
                
                textView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
                textView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
                textView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
                textView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
            ])
        } else {
            cardView.addSubview(titleLabel)
            cardView.addSubview(contentLabel)
            
            NSLayoutConstraint.activate([
                titleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
                titleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
                titleLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
                
                contentLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
                contentLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
                contentLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
                contentLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16)
            ])
        }
        
        return cardView
    }
    
    // MARK: - Actions
    @objc private func handleLinkTap(_ gesture: UITapGestureRecognizer) {
        guard let textView = gesture.view as? UITextView else { return }
        
        let layoutManager = textView.layoutManager
        let location = gesture.location(in: textView)
        
        // Find the character index at the tap location
        let characterIndex = layoutManager.characterIndex(
            for: location,
            in: textView.textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
        
        // Check if the tap was on a link
        if characterIndex < textView.textStorage.length {
            let content = textView.textStorage.string
            
            // Check if tap was on "Terms of Service"
            let termsRange = (content as NSString).range(of: "Terms of Service")
            if NSLocationInRange(characterIndex, termsRange) {
                openURL("https://www.maligaijamaan.com/terms")
                return
            }
            
            // Check if tap was on "Privacy Policy"
            let privacyRange = (content as NSString).range(of: "Privacy Policy")
            if NSLocationInRange(characterIndex, privacyRange) {
                openURL("https://www.maligaijamaan.com/privacy")
                return
            }
        }
    }
    
    private func openURL(_ urlString: String) {
        guard let url = URL(string: urlString) else {
            showAlert(title: "Error", message: "Invalid URL: \(urlString)")
            return
        }
        
        let safariVC = SFSafariViewController(url: url)
        present(safariVC, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
