//
//  OrdersData.swift
//  Maligaijamaan
//
//  Created by mano on 20/09/24.
//

import Foundation



struct OrdersData: Decodable {
    let id: String
    let user_id: String
    let name: String
    let phone: String
    let product_id: String
    let product_price: String
    let product_name: String
    let status: String
    let date_created: String
    let img_path : String
    let product_qty : String

    enum CodingKeys: String, CodingKey {
        case id
        case user_id
        case name
        case phone
        case product_id = "product_id"
        case product_price
        case product_name = "Product_name"
        case status
        case date_created
        case product_qty = "Product_qty"
        case img_path = "img_path"
    }
}
