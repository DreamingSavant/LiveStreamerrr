//
//  VideoListViewModelTests.swift
//  LiveStreamerrrTests
//
//  Created by Roderick Presswood on 7/24/25.
//

import XCTest
@testable import LiveStreamerrr

// MARK: - Mock Video Service

final class MockVideoService: VideoServiceProtocol {
    var fetchVideosResult: Result<[Video], Error> = .success([])
    var fetchVideosCallCount = 0
    var shouldCallCompletionImmediately = true
    var storedCompletion: ((Result<[Video], Error>) -> Void)?
    
    func fetchVideos(completion: @escaping (Result<[Video], Error>) -> Void) {
        fetchVideosCallCount += 1
        if shouldCallCompletionImmediately {
            completion(fetchVideosResult)
        } else {
            storedCompletion = completion
        }
    }
    
    func completeWithResult(_ result: Result<[Video], Error>) {
        storedCompletion?(result)
    }
}

// MARK: - Mock ViewModel Delegate

final class MockVideoListViewModelDelegate: VideoListViewModelDelegate {
    var didUpdateVideosCallCount = 0
    var didReceiveErrorCallCount = 0
    var didStartLoadingCallCount = 0
    var didFinishLoadingCallCount = 0
    var lastError: Error?
    
    var expectation: XCTestExpectation?
    
    func viewModelDidUpdateVideos() {
        didUpdateVideosCallCount += 1
        expectation?.fulfill()
    }
    
    func viewModelDidReceiveError(_ error: Error) {
        didReceiveErrorCallCount += 1
        lastError = error
        expectation?.fulfill()
    }
    
    func viewModelDidStartLoading() {
        didStartLoadingCallCount += 1
    }
    
    func viewModelDidFinishLoading() {
        didFinishLoadingCallCount += 1
    }
}

// MARK: - Test Helpers

extension Video {
    static func mock(
        id: Int = 1,
        url: String = "https://example.com/video",
        image: String = "https://example.com/image.jpg",
        videoFiles: [VideoFile] = [VideoFile.mock()]
    ) -> Video {
        return Video(id: id, url: url, image: image, videoFiles: videoFiles)
    }
}

extension VideoFile {
    static func mock(
        id: Int = 1,
        link: String = "https://example.com/video.mp4",
        quality: String = "hd"
    ) -> VideoFile {
        return VideoFile(id: id, link: link, quality: quality)
    }
}

// MARK: - Tests

final class VideoListViewModelTests: XCTestCase {
    
    var sut: VideoListViewModel!
    var mockService: MockVideoService!
    var mockDelegate: MockVideoListViewModelDelegate!
    
    override func setUp() {
        super.setUp()
        mockService = MockVideoService()
        mockDelegate = MockVideoListViewModelDelegate()
        sut = VideoListViewModel(videoService: mockService)
        sut.delegate = mockDelegate
    }
    
    override func tearDown() {
        sut = nil
        mockService = nil
        mockDelegate = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func test_initialState_hasEmptyVideos() {
        XCTAssertTrue(sut.videos.isEmpty)
        XCTAssertEqual(sut.numberOfVideos, 0)
        XCTAssertFalse(sut.hasVideos)
    }
    
    func test_initialState_isNotLoading() {
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - Fetch Videos Tests
    
    func test_fetchVideos_callsService() {
        // Given
        mockService.shouldCallCompletionImmediately = false
        
        // When
        sut.fetchVideos()
        
        // Then
        XCTAssertEqual(mockService.fetchVideosCallCount, 1)
    }
    
    func test_fetchVideos_setsIsLoadingToTrue() {
        // Given
        mockService.shouldCallCompletionImmediately = false
        
        // When
        sut.fetchVideos()
        
        // Then
        XCTAssertTrue(sut.isLoading)
    }
    
    func test_fetchVideos_notifiesDelegateStartLoading() {
        // Given
        mockService.shouldCallCompletionImmediately = false
        
        // When
        sut.fetchVideos()
        
        // Then
        XCTAssertEqual(mockDelegate.didStartLoadingCallCount, 1)
    }
    
    func test_fetchVideos_onSuccess_updatesVideos() {
        // Given
        let expectedVideos = [
            Video.mock(id: 1),
            Video.mock(id: 2),
            Video.mock(id: 3)
        ]
        mockService.fetchVideosResult = .success(expectedVideos)
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        
        // When
        sut.fetchVideos()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(sut.videos.count, 3)
        XCTAssertEqual(sut.numberOfVideos, 3)
        XCTAssertTrue(sut.hasVideos)
    }
    
    func test_fetchVideos_onSuccess_notifiesDelegate() {
        // Given
        mockService.fetchVideosResult = .success([Video.mock()])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        
        // When
        sut.fetchVideos()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(mockDelegate.didUpdateVideosCallCount, 1)
        XCTAssertEqual(mockDelegate.didFinishLoadingCallCount, 1)
    }
    
    func test_fetchVideos_onSuccess_setsIsLoadingToFalse() {
        // Given
        mockService.fetchVideosResult = .success([Video.mock()])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        
        // When
        sut.fetchVideos()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertFalse(sut.isLoading)
    }
    
    func test_fetchVideos_onFailure_notifiesDelegateWithError() {
        // Given
        let expectedError = VideoServiceError.networkError(NSError(domain: "test", code: -1))
        mockService.fetchVideosResult = .failure(expectedError)
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        
        // When
        sut.fetchVideos()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(mockDelegate.didReceiveErrorCallCount, 1)
        XCTAssertNotNil(mockDelegate.lastError)
    }
    
    func test_fetchVideos_onFailure_keepsVideosEmpty() {
        // Given
        let expectedError = VideoServiceError.networkError(NSError(domain: "test", code: -1))
        mockService.fetchVideosResult = .failure(expectedError)
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        
        // When
        sut.fetchVideos()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertTrue(sut.videos.isEmpty)
    }
    
    // MARK: - Video Access Tests
    
    func test_videoAtIndex_returnsCorrectVideo() {
        // Given
        let videos = [
            Video.mock(id: 1),
            Video.mock(id: 2),
            Video.mock(id: 3)
        ]
        mockService.fetchVideosResult = .success(videos)
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When / Then
        XCTAssertEqual(sut.video(at: 0)?.id, 1)
        XCTAssertEqual(sut.video(at: 1)?.id, 2)
        XCTAssertEqual(sut.video(at: 2)?.id, 3)
    }
    
    func test_videoAtIndex_returnsNilForInvalidIndex() {
        // Given
        mockService.fetchVideosResult = .success([Video.mock(id: 1)])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When / Then
        XCTAssertNil(sut.video(at: -1))
        XCTAssertNil(sut.video(at: 5))
        XCTAssertNil(sut.video(at: 100))
    }
    
    // MARK: - Display Title Tests
    
    func test_displayTitleAtIndex_returnsFormattedTitle() {
        // Given
        mockService.fetchVideosResult = .success([Video.mock(id: 42)])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When
        let title = sut.displayTitle(at: 0)
        
        // Then
        XCTAssertEqual(title, "Video ID: 42")
    }
    
    func test_displayTitleAtIndex_returnsNilForInvalidIndex() {
        // Given
        mockService.fetchVideosResult = .success([])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When / Then
        XCTAssertNil(sut.displayTitle(at: 0))
    }
    
    // MARK: - Video URL Tests
    
    func test_videoURLAtIndex_returnsCorrectURL() {
        // Given
        let videoFile = VideoFile.mock(link: "https://example.com/video.mp4")
        let video = Video.mock(id: 1, videoFiles: [videoFile])
        mockService.fetchVideosResult = .success([video])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When
        let url = sut.videoURL(at: 0)
        
        // Then
        XCTAssertEqual(url?.absoluteString, "https://example.com/video.mp4")
    }
    
    func test_videoURLAtIndex_returnsNilForInvalidIndex() {
        // Given
        mockService.fetchVideosResult = .success([])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When / Then
        XCTAssertNil(sut.videoURL(at: 0))
    }
    
    func test_videoURLAtIndex_returnsNilForEmptyVideoFiles() {
        // Given
        let video = Video.mock(id: 1, videoFiles: [])
        mockService.fetchVideosResult = .success([video])
        let expectation = expectation(description: "Delegate called")
        mockDelegate.expectation = expectation
        sut.fetchVideos()
        wait(for: [expectation], timeout: 1.0)
        
        // When / Then
        XCTAssertNil(sut.videoURL(at: 0))
    }
}
