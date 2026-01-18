//
//  VideoService.swift
//  LiveStreamerrr
//
//  Created by Roderick Presswood on 7/24/25.
//

import Foundation

// api key u9FLyIWLVXIHAzkaZOLKe5AVM1BUMWsv1Tbam1P2EqJUeFhVDzjhgvoG

final class VideoService: VideoServiceProtocol {
    static let shared = VideoService()
    
    private let apiKey: String
    private let urlString: String
    private let urlSession: URLSession
    
    init(
        apiKey: String = "u9FLyIWLVXIHAzkaZOLKe5AVM1BUMWsv1Tbam1P2EqJUeFhVDzjhgvoG",
        urlString: String = "https://api.pexels.com/videos/search?query=nature",
        urlSession: URLSession = .shared
    ) {
        self.apiKey = apiKey
        self.urlString = urlString
        self.urlSession = urlSession
    }
    
    func fetchVideos(completion: @escaping (Result<[Video], Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(VideoServiceError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        
        urlSession.dataTask(with: request) { data, _, error in
            if let error = error {
                completion(.failure(VideoServiceError.networkError(error)))
                return
            }
            
            guard let data = data else {
                completion(.failure(VideoServiceError.noData))
                return
            }
            
            do {
                let response = try JSONDecoder().decode(VideoResponse.self, from: data)
                completion(.success(response.videos))
            } catch {
                completion(.failure(VideoServiceError.decodingError(error)))
            }
        }.resume()
    }
}
