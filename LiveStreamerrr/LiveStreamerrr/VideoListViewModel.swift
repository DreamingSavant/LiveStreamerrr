//
//  VideoListViewModel.swift
//  LiveStreamerrr
//
//  Created by Roderick Presswood on 7/24/25.
//

import Foundation

/// Delegate protocol for ViewModel to communicate with the View
protocol VideoListViewModelDelegate: AnyObject {
    func viewModelDidUpdateVideos()
    func viewModelDidReceiveError(_ error: Error)
    func viewModelDidStartLoading()
    func viewModelDidFinishLoading()
}

/// ViewModel for the Video List screen
final class VideoListViewModel {
    
    // MARK: - Properties
    
    weak var delegate: VideoListViewModelDelegate?
    
    private let videoService: VideoServiceProtocol
    private(set) var videos: [Video] = []
    private(set) var isLoading: Bool = false
    
    // MARK: - Computed Properties
    
    var numberOfVideos: Int {
        return videos.count
    }
    
    var hasVideos: Bool {
        return !videos.isEmpty
    }
    
    // MARK: - Initialization
    
    init(videoService: VideoServiceProtocol = VideoService.shared) {
        self.videoService = videoService
    }
    
    // MARK: - Public Methods
    
    /// Fetches videos from the service
    func fetchVideos() {
        isLoading = true
        delegate?.viewModelDidStartLoading()
        
        videoService.fetchVideos { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                self.isLoading = false
                self.delegate?.viewModelDidFinishLoading()
                
                switch result {
                case .success(let videos):
                    self.videos = videos
                    self.delegate?.viewModelDidUpdateVideos()
                case .failure(let error):
                    self.delegate?.viewModelDidReceiveError(error)
                }
            }
        }
    }
    
    /// Returns the video at the specified index
    /// - Parameter index: The index of the video
    /// - Returns: The video at the given index, or nil if out of bounds
    func video(at index: Int) -> Video? {
        guard index >= 0 && index < videos.count else { return nil }
        return videos[index]
    }
    
    /// Returns the display title for the video at the specified index
    /// - Parameter index: The index of the video
    /// - Returns: A formatted display title
    func displayTitle(at index: Int) -> String? {
        guard let video = video(at: index) else { return nil }
        return "Video ID: \(video.id)"
    }
    
    /// Returns the video URL for the video at the specified index
    /// - Parameter index: The index of the video
    /// - Returns: The URL of the first video file, or nil if unavailable
    func videoURL(at index: Int) -> URL? {
        guard let video = video(at: index),
              let file = video.videoFiles.first,
              let url = URL(string: file.link) else {
            return nil
        }
        return url
    }
}
