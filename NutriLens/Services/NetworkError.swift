//
//  NetworkError.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 16.12.2026.
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noConnection
    case http(status: Int)
    case decoding(Error)
    case rateLimited(retryAfter: TimeInterval?)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Некорректный формат запроса или штрихкода."
        case .noConnection:
            return "Отсутствует подключение к интернету."
        case .http(let status):
            return "Ошибка сервера (код \(status)). Попробуйте позже."
        case .decoding:
            return "Не удалось обработать данные от сервера."
        case .rateLimited:
            return "Слишком много запросов. Подождите немного."
        }
    }
}

