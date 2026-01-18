//
//  VideoServiceProtocol.swift
//  LiveStreamerrr
//
//  Created by Roderick Presswood on 7/24/25.
//

import Foundation

/// Protocol defining the video fetching service interface.
/// Enables dependency injection for testability.
protocol VideoServiceProtocol {
    func fetchVideos(completion: @escaping (Result<[Video], Error>) -> Void)
}

/// Errors that can occur during video fetching
enum VideoServiceError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        }
    }
}
