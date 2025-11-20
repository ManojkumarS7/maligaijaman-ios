//
//  FeedbackViewController.swift
//  Maligaijamaan
//
//  Created by mano on 02/07/25.
//

import UIKit
import Foundation

class FeedbackViewController: UIViewController {
    
    // MARK: - Properties
    private var selectedTabIndex = 3 // Profile tab selected by default
    private var selectedRating = 0
    private var isSubmitting = false
    private var isUserLoggedIn = false
    private var username: String?
    private var userId: String?
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let feedbackContainerView = UIView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let dividerView = UIView()
    
    private let messageTextView = UITextView()
    private let messageLabel = UILabel()
    private let submitButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    
    private let contactContainerView = UIView()
    private let contactTitleLabel = UILabel()
    private var emailStackView = UIStackView()
    private var phoneStackView = UIStackView()
    private var hoursStackView = UIStackView()
    
    private let tabBar = UITabBar()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        checkLoginStatus()
    }
    
    // MARK: - Setup Methods
    private func setupUI() {
        view.backgroundColor = UIColor.white
        
        setupNavigationBar()
        setupScrollView()
        setupFeedbackContainer()
        setupContactContainer()
//        setupTabBar()
    }
    
    private func setupNavigationBar() {
        title = "Feedback"
        
        // Create custom navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0) // #FFC530
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.black,
            .font: UIFont.boldSystemFont(ofSize: 24)
        ]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        
        // Back button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.left"),
            style: .plain,
            target: self,
            action: #selector(backButtonTapped)
        )
        navigationItem.leftBarButtonItem?.tintColor = .black
    }
    
    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }
    
    private func setupFeedbackContainer() {
        feedbackContainerView.backgroundColor = .white
        feedbackContainerView.layer.cornerRadius = 10
        feedbackContainerView.layer.shadowColor = UIColor.gray.cgColor
        feedbackContainerView.layer.shadowOpacity = 0.2
        feedbackContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        feedbackContainerView.layer.shadowRadius = 5
        feedbackContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Title
        titleLabel.text = "We Value Your Feedback"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .black
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Description
        descriptionLabel.text = "Your feedback helps us improve our services and provide you with a better shopping experience."
        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionLabel.textColor = UIColor.black.withAlphaComponent(0.87)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Divider
        dividerView.backgroundColor = UIColor.separator
        dividerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Message label
        messageLabel.text = "Your Feedback"
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.textColor = UIColor.systemGray
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Message text view
        messageTextView.font = UIFont.systemFont(ofSize: 16)
        messageTextView.layer.borderColor = UIColor.systemGray4.cgColor
        messageTextView.layer.borderWidth = 1
        messageTextView.layer.cornerRadius = 8
        messageTextView.delegate = self
        messageTextView.text = "Tell us your experience, suggestions or concerns..."
        messageTextView.textColor = UIColor.placeholderText
        messageTextView.translatesAutoresizingMaskIntoConstraints = false
        
        // Submit button
        submitButton.setTitle("Submit Feedback", for: .normal)
        submitButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        submitButton.setTitleColor(.black, for: .normal)
        submitButton.backgroundColor = UIColor(red: 255/255, green: 116/255, blue: 0/255, alpha: 1.0)
        submitButton.layer.cornerRadius = 30
        submitButton.addTarget(self, action: #selector(submitFeedbackTapped), for: .touchUpInside)
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        
        // Loading indicator
        loadingIndicator.color = .black
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(feedbackContainerView)
        feedbackContainerView.addSubview(titleLabel)
        feedbackContainerView.addSubview(descriptionLabel)
        feedbackContainerView.addSubview(dividerView)
        feedbackContainerView.addSubview(messageLabel)
        feedbackContainerView.addSubview(messageTextView)
        feedbackContainerView.addSubview(submitButton)
        feedbackContainerView.addSubview(loadingIndicator)
    }
    
    private func setupContactContainer() {
        contactContainerView.backgroundColor = .white
        contactContainerView.layer.cornerRadius = 10
        contactContainerView.layer.shadowColor = UIColor.gray.cgColor
        contactContainerView.layer.shadowOpacity = 0.2
        contactContainerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        contactContainerView.layer.shadowRadius = 5
        contactContainerView.translatesAutoresizingMaskIntoConstraints = false
        
        contactTitleLabel.text = "Contact Support"
        contactTitleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        contactTitleLabel.textColor = .black
        contactTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // Email stack view
        emailStackView = createContactStackView(
            icon: "envelope",
            title: "Email",
            value: "info@rdegi.com"
        )
        
        // Phone stack view
        phoneStackView = createContactStackView(
            icon: "phone",
            title: "Phone",
            value: "+91 78452 98544"
        )
        
        // Hours stack view
        hoursStackView = createContactStackView(
            icon: "clock",
            title: "Working Hours",
            value: "Mon-Sat: 9:00 AM - 6:00 PM"
        )
        
        contentView.addSubview(contactContainerView)
        contactContainerView.addSubview(contactTitleLabel)
        contactContainerView.addSubview(emailStackView)
        contactContainerView.addSubview(phoneStackView)
        contactContainerView.addSubview(hoursStackView)
    }
    
    private func createContactStackView(icon: String, title: String, value: String) -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 15
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Icon container
        let iconContainer = UIView()
        iconContainer.backgroundColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        iconContainer.layer.cornerRadius = 8
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iconImageView = UIImageView()
        iconImageView.image = UIImage(systemName: icon)
        iconImageView.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        iconContainer.addSubview(iconImageView)
        
        // Text container
        let textContainer = UIStackView()
        textContainer.axis = .vertical
        textContainer.spacing = 2
        textContainer.alignment = .leading
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 14)
        titleLabel.textColor = .systemGray
        
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        valueLabel.textColor = .black
        
        textContainer.addArrangedSubview(titleLabel)
        textContainer.addArrangedSubview(valueLabel)
        
        stackView.addArrangedSubview(iconContainer)
        stackView.addArrangedSubview(textContainer)
        
        // Icon container constraints
        NSLayoutConstraint.activate([
            iconContainer.widthAnchor.constraint(equalToConstant: 40),
            iconContainer.heightAnchor.constraint(equalToConstant: 40),
            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 22),
            iconImageView.heightAnchor.constraint(equalToConstant: 22)
        ])
        
        return stackView
    }
    
//    private func setupTabBar() {
//        tabBar.backgroundColor = .white
//        tabBar.tintColor = UIColor(red: 85/255, green: 139/255, blue: 47/255, alpha: 1.0)// #FFC107
//        tabBar.unselectedItemTintColor = .systemGray
//        tabBar.delegate = self
//        tabBar.translatesAutoresizingMaskIntoConstraints = false
//        
//        let homeItem = UITabBarItem(title: "Home", image: UIImage(systemName: "house"), tag: 0)
//        let cartItem = UITabBarItem(title: "Cart", image: UIImage(systemName: "cart"), tag: 1)
//        let wishlistItem = UITabBarItem(title: "Wishlist", image: UIImage(systemName: "heart"), tag: 2)
//        let profileItem = UITabBarItem(title: "Profile", image: UIImage(systemName: "person"), tag: 3)
//        
//        tabBar.items = [homeItem, cartItem, wishlistItem, profileItem]
//        tabBar.selectedItem = profileItem
//        
//        view.addSubview(tabBar)
//    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: tabBar.topAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Feedback container
            feedbackContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            feedbackContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            feedbackContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: feedbackContainerView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: feedbackContainerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: feedbackContainerView.trailingAnchor, constant: -20),
            
            // Description
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            descriptionLabel.leadingAnchor.constraint(equalTo: feedbackContainerView.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: feedbackContainerView.trailingAnchor, constant: -20),
            
            // Divider
            dividerView.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 20),
            dividerView.leadingAnchor.constraint(equalTo: feedbackContainerView.leadingAnchor, constant: 20),
            dividerView.trailingAnchor.constraint(equalTo: feedbackContainerView.trailingAnchor, constant: -20),
            dividerView.heightAnchor.constraint(equalToConstant: 1),
            
            // Message label
            messageLabel.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 20),
            messageLabel.leadingAnchor.constraint(equalTo: feedbackContainerView.leadingAnchor, constant: 20),
            messageLabel.trailingAnchor.constraint(equalTo: feedbackContainerView.trailingAnchor, constant: -20),
            
            // Message text view
            messageTextView.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 8),
            messageTextView.leadingAnchor.constraint(equalTo: feedbackContainerView.leadingAnchor, constant: 20),
            messageTextView.trailingAnchor.constraint(equalTo: feedbackContainerView.trailingAnchor, constant: -20),
            messageTextView.heightAnchor.constraint(equalToConstant: 120),
            
            // Submit button
            submitButton.topAnchor.constraint(equalTo: messageTextView.bottomAnchor, constant: 30),
            submitButton.centerXAnchor.constraint(equalTo: feedbackContainerView.centerXAnchor),
            submitButton.widthAnchor.constraint(equalToConstant: 200),
            submitButton.heightAnchor.constraint(equalToConstant: 50),
            submitButton.bottomAnchor.constraint(equalTo: feedbackContainerView.bottomAnchor, constant: -20),
            
            // Loading indicator
            loadingIndicator.centerXAnchor.constraint(equalTo: submitButton.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: submitButton.centerYAnchor),
            
            // Contact container
            contactContainerView.topAnchor.constraint(equalTo: feedbackContainerView.bottomAnchor, constant: 20),
            contactContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            contactContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            contactContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            // Contact title
            contactTitleLabel.topAnchor.constraint(equalTo: contactContainerView.topAnchor, constant: 20),
            contactTitleLabel.leadingAnchor.constraint(equalTo: contactContainerView.leadingAnchor, constant: 20),
            contactTitleLabel.trailingAnchor.constraint(equalTo: contactContainerView.trailingAnchor, constant: -20),
            
            // Email stack view
            emailStackView.topAnchor.constraint(equalTo: contactTitleLabel.bottomAnchor, constant: 15),
            emailStackView.leadingAnchor.constraint(equalTo: contactContainerView.leadingAnchor, constant: 20),
            emailStackView.trailingAnchor.constraint(equalTo: contactContainerView.trailingAnchor, constant: -20),
            
            // Phone stack view
            phoneStackView.topAnchor.constraint(equalTo: emailStackView.bottomAnchor, constant: 15),
            phoneStackView.leadingAnchor.constraint(equalTo: contactContainerView.leadingAnchor, constant: 20),
            phoneStackView.trailingAnchor.constraint(equalTo: contactContainerView.trailingAnchor, constant: -20),
            
            // Hours stack view
            hoursStackView.topAnchor.constraint(equalTo: phoneStackView.bottomAnchor, constant: 15),
            hoursStackView.leadingAnchor.constraint(equalTo: contactContainerView.leadingAnchor, constant: 20),
            hoursStackView.trailingAnchor.constraint(equalTo: contactContainerView.trailingAnchor, constant: -20),
            hoursStackView.bottomAnchor.constraint(equalTo: contactContainerView.bottomAnchor, constant: -20),
            
            // Tab bar
            tabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func backButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func submitFeedbackTapped() {
        guard validateForm() else { return }
        submitFeedback()
    }
    
    // MARK: - Helper Methods
    private func checkLoginStatus() {
        // Simulate checking login status from secure storage
        // In a real app, you would use Keychain Services
        DispatchQueue.main.async {
            self.isUserLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
            self.username = UserDefaults.standard.string(forKey: "username") ?? "Guest User"
            self.userId = UserDefaults.standard.string(forKey: "userId")
        }
    }
    
    private func validateForm() -> Bool {
        let message = messageTextView.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        if message.isEmpty || message == "Tell us your experience, suggestions or concerns..." {
            showAlert(message: "Please enter your feedback")
            return false
        }
        
        if message.count < 10 {
            showAlert(message: "Feedback must be at least 10 characters")
            return false
        }
        
        return true
    }
    
    private func submitFeedback() {
        isSubmitting = true
        updateSubmitButton()
        
        let feedbackData: [String: Any] = [
            "username": username ?? "Guest User",
            "message": messageTextView.text ?? "",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
        
        // Simulate API call
        DispatchQueue.global().async {
            // Create URL request
            guard let url = URL(string: "\(AppConfig.baseURL)api/feedback.php") else {
                DispatchQueue.main.async {
                    self.handleSubmissionError("Invalid URL")
                }
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: feedbackData)
            } catch {
                DispatchQueue.main.async {
                    self.handleSubmissionError("Failed to encode data: \(error.localizedDescription)")
                }
                return
            }
            
            // Simulate delay
            Thread.sleep(forTimeInterval: 1.0)
            
            URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async {
                    self?.handleSubmissionResponse(data: data, response: response, error: error)
                }
            }.resume()
        }
    }
    
    private func handleSubmissionResponse(data: Data?, response: URLResponse?, error: Error?) {
        isSubmitting = false
        updateSubmitButton()
        
        if let error = error {
            handleSubmissionError("Error submitting feedback: \(error.localizedDescription)")
            return
        }
        
        // Show success message
        showSuccessAlert()
        clearForm()
    }
    
    private func handleSubmissionError(_ message: String) {
        isSubmitting = false
        updateSubmitButton()
        showAlert(message: message, isError: true)
    }
    
    private func updateSubmitButton() {
        if isSubmitting {
            submitButton.setTitle("", for: .normal)
            submitButton.isEnabled = false
            submitButton.backgroundColor = .systemGray
            loadingIndicator.startAnimating()
        } else {
            submitButton.setTitle("Submit Feedback", for: .normal)
            submitButton.isEnabled = true
            submitButton.backgroundColor = UIColor(red: 1.0, green: 0.77, blue: 0.19, alpha: 1.0)
            loadingIndicator.stopAnimating()
        }
    }
    
    private func clearForm() {
        messageTextView.text = "Tell us your experience, suggestions or concerns..."
        messageTextView.textColor = UIColor.placeholderText
        selectedRating = 0
    }
    
    private func showAlert(message: String, isError: Bool = false) {
        let alert = UIAlertController(title: isError ? "Error" : "Info", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func showSuccessAlert() {
        let alert = UIAlertController(title: "Success", message: "Thank you for your feedback!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextViewDelegate
extension FeedbackViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.placeholderText {
            textView.text = ""
            textView.textColor = .black
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "Tell us your experience, suggestions or concerns..."
            textView.textColor = UIColor.placeholderText
        }
    }
}

// MARK: - UITabBarDelegate
extension FeedbackViewController: UITabBarDelegate {
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        guard item.tag != selectedTabIndex else { return }
        
        selectedTabIndex = item.tag
        
        // Handle navigation based on selected tab
        switch item.tag {
        case 0: // Home
            navigateToMainScreen(initialIndex: 0, removeFromStack: true)
        case 1: // Cart
            navigateToMainScreen(initialIndex: 1, removeFromStack: false)
        case 2: // Wishlist
            navigateToMainScreen(initialIndex: 2, removeFromStack: false)
        case 3: // Profile
            navigationController?.popViewController(animated: true)
        default:
            break
        }
    }
    
    private func navigateToMainScreen(initialIndex: Int, removeFromStack: Bool) {
        // This would navigate to your main screen controller
        // Implementation depends on your app's navigation structure
        if removeFromStack {
            navigationController?.popToRootViewController(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}
