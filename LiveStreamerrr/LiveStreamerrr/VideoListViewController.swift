//
//  ViewController.swift
//  LiveStreamerrr
//
//  Created by Roderick Presswood on 7/24/25.
//

import UIKit
import AVKit

class VideoListViewController: UIViewController {
    
    // MARK: - Properties
    
    private let viewModel: VideoListViewModel
    private let tableView = UITableView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    // MARK: - Initialization
    
    init(viewModel: VideoListViewModel = VideoListViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.viewModel = VideoListViewModel()
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .all
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "VideoStreamerrr"
        view.backgroundColor = .systemBackground
        setupTableView()
        setupActivityIndicator()
        setupViewModel()
        viewModel.fetchVideos()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        tableView.frame = view.bounds
        activityIndicator.center = view.center
    }
    
    // MARK: - Setup
    
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.frame = view.bounds
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.delegate = self
        tableView.dataSource = self
    }
    
    private func setupActivityIndicator() {
        view.addSubview(activityIndicator)
        activityIndicator.hidesWhenStopped = true
    }
    
    private func setupViewModel() {
        viewModel.delegate = self
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension VideoListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfVideos
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = viewModel.displayTitle(at: indexPath.row)
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let url = viewModel.videoURL(at: indexPath.row) else { return }
        
        let player = AVPlayer(url: url)
        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        present(playerViewController, animated: true)
        player.play()
    }
}

// MARK: - VideoListViewModelDelegate

extension VideoListViewController: VideoListViewModelDelegate {
    func viewModelDidUpdateVideos() {
        tableView.reloadData()
    }
    
    func viewModelDidReceiveError(_ error: Error) {
        let alert = UIAlertController(
            title: "Error",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    func viewModelDidStartLoading() {
        activityIndicator.startAnimating()
    }
    
    func viewModelDidFinishLoading() {
        activityIndicator.stopAnimating()
    }
}
