//
//  OfferBannerCollectionCell.swift
//  Maligaijamaan
//
//  Created by mano on 30/05/25.
//

import Foundation
import UIKit

class OfferBannerCollectionCell: UICollectionViewCell {
    
    
    @IBOutlet weak var offerItem: UILabel!
    
    
    @IBOutlet weak var offerRate: UILabel!
    
    
    func configure(with offer: Offer) {
        offerItem.text = offer.name
        offerRate.text = "\(offer.percentage)% OFF"
//           offerDescriptionLabel.text = offer.description.isEmpty ? "Special Offer" : offer.description
           
           // You can set a default offer image or load from a URL if available
//           offerImageView.image = UIImage(named: "default_offer") ?? UIImage(systemName: "percent")
           
           // Style the cell
           self.layer.cornerRadius = 8
           self.layer.borderWidth = 1
           self.layer.borderColor = UIColor.systemBlue.cgColor
           
        offerRate.textColor = .systemRed
        offerRate.font = UIFont.boldSystemFont(ofSize: 16)
       }
    
    
    
    
}
