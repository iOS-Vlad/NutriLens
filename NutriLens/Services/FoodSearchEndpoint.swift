//
//  FoodSearchEndpoint.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import Foundation

enum FoodSearchEndpoint: Endpoint {
    case searchOpenFoodFacts(query: String, page: Int)
    case barcodeOpenFoodFacts(barcode: String)
    case searchUSDA(query: String, page: Int, apiKey: String)
    
    var baseURL: URL {
        switch self {
        case .searchOpenFoodFacts, .barcodeOpenFoodFacts:
            return URL(string: "https://openfoodfacts.org")!
        case .searchUSDA:
            return URL(string: "https://usda.gov")!
        }
    }
    
    var path: String {
        switch self {
        case .searchOpenFoodFacts:
            return "cgi/search.pl"
        case .barcodeOpenFoodFacts(let barcode):
            let digitsOnly = barcode.filter(\.isNumber)
            return "api/v2/product/\(digitsOnly).json"
        case .searchUSDA:
            return "fdc/v1/foods/search"
        }
    }
    
    var method: HTTPMethod {
        .get
    }
    
    var queryItems: [URLQueryItem] {
        switch self {
        case .searchOpenFoodFacts(let query, let page):
            return [
                URLQueryItem(name: "search_terms", value: query),
                URLQueryItem(name: "search_simple", value: "1"),
                URLQueryItem(name: "action", value: "process"),
                URLQueryItem(name: "json", value: "1"),
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "page_size", value: "15"),
                URLQueryItem(name: "fields", value: "code,product_name,product_name_ru,brands,image_front_small_url,nutriments,nutriscore_grade,nova_group,allergens_tags")
            ]
        case .barcodeOpenFoodFacts:
            return [
                URLQueryItem(name: "fields", value: "code,product_name,product_name_ru,brands,image_front_url,nutriments,nutriscore_grade,nova_group,allergens_tags")
            ]
        case .searchUSDA(let query, let page, let apiKey):
            return [
                URLQueryItem(name: "query", value: query),
                URLQueryItem(name: "dataType", value: "Foundation,SR Legacy"),
                URLQueryItem(name: "pageNumber", value: "\(page)"),
                URLQueryItem(name: "pageSize", value: "10"),
                URLQueryItem(name: "api_key", value: apiKey)
            ]
        }
    }
    
    var headers: [String: String] {
        [
            "User-Agent": "NutriLens/1.0 (student-diploma; app@nutrilens.local)"
        ]
    }
}
