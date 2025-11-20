//
//  ProductData.swift
//  Maligaijamaan
//
//  Created by manoj on 03/08/24.
//

import Foundation


struct Product: Codable {
    let id: String
    let vendor_id: String?
    let store_name: String?
    let category_id: String?
    let product_variation_name: String
    let subcategory_id: String?
    let barcode: String
    var quantity: String
    let quantity_type: String
    let stock: String
    let tax_price: String
    let product_price: String
    var price: String
    let image_path: String?
    let tax_type: String
    let name: String
    let status: String
    let description: String
    let delete_flag: String
    let date_created: String
    let date_updated: String?
    var wishlisted : Bool? = false
    
    private enum CodingKeys: String, CodingKey {
        case id, vendor_id, store_name, subcategory_id, barcode, quantity, quantity_type, stock, tax_price, product_price, price, image_path, tax_type, name, status, description, delete_flag, date_created, date_updated, product_variation_name
        case category_id = "category_id "  // Note the space in the API key
    }
}
