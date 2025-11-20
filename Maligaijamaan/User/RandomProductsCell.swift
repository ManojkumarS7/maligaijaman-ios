//
//  RandomProductsCell.swift
//  Maligaijamaan
//
//  Created by mano on 01/06/25.
//

import UIKit

class RandomProductCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var productNameLabel: UILabel!
    @IBOutlet weak var productPriceLabel: UILabel!
    
    func configure(with product: Product) {
        productNameLabel.text = product.name
//        productPriceLabel.text = "₹\(product.price)"
        
        // Load product image
        if let url = URL(string: product.image_path!) {
            loadProductImage(from: url)
        } else {
            productImageView.image = UIImage(systemName: "photo")
        }

        self.layer.cornerRadius = 8
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowOffset = CGSize(width: 0, height: 2)
        self.layer.shadowRadius = 4
        self.layer.shadowOpacity = 0.1
        
        productImageView.layer.cornerRadius = 4
        productImageView.clipsToBounds = true
        productImageView.contentMode = .scaleAspectFill
        

    }
    
    private func loadProductImage(from url: URL) {
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.productImageView.image = image
                }
            }
        }
    }
}
