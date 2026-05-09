import UIKit
import UniformTypeIdentifiers
import PhotosUI
import AVKit
import SnapKit

class AudioConverterViewController: UIViewController, UIDocumentPickerDelegate {

    private let viewModel = MainViewModel()
    
    private let heroButton = VideoHeroButton()
    private let statsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        stack.distribution = .fillEqually
        return stack
    }()
    
    private let todayStats = StatsContainer(title: "converter.todayStats".localized, value: "0", unit: "converter.files".localized, color: UIColor(red: 0.29, green: 0.56, blue: 1.0, alpha: 1.0))
    private let storageStats = StatsContainer(title: "converter.storageStats".localized, value: "0.0", unit: "GB", color: UIColor(red: 0.26, green: 0.89, blue: 0.33, alpha: 1.0))

    private let recentImportsLabel: UILabel = {
        let label = UILabel()
        label.text = "converter.recentImports".localized
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = .white
        return label
    }()

    private let viewAllButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("converter.viewAll".localized, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .semibold)
        btn.setTitleColor(AppColors.primary, for: .normal)
        return btn
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.surface
        setupUI()
        setupNotifications()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateStats()
        tableView.reloadData()
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleLanguageChange), name: .languageChanged, object: nil)
    }

    @objc private func handleLanguageChange() {
        // Refresh UI with new language
        todayStats.title = "converter.todayStats".localized
        storageStats.title = "converter.storageStats".localized
        recentImportsLabel.text = "converter.recentImports".localized
        viewAllButton.setTitle("converter.viewAll".localized, for: .normal)
        tableView.reloadData()
    }

    private func updateStats() {
        todayStats.valueLabel.text = viewModel.getTodayStats()
        storageStats.valueLabel.text = viewModel.getTotalStorageStats()
    }

    private func setupUI() {
        view.addSubview(heroButton)
        view.addSubview(statsStack)
        statsStack.addArrangedSubview(todayStats)
        statsStack.addArrangedSubview(storageStats)
        
        let headerStack = UIStackView(arrangedSubviews: [recentImportsLabel, viewAllButton])
        headerStack.axis = .horizontal
        headerStack.alignment = .center
        headerStack.distribution = .equalSpacing
        view.addSubview(headerStack)
        view.addSubview(tableView)
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(RecentImportCell.self, forCellReuseIdentifier: "RecentImportCell")
        
        heroButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(heroButton.snp.width).multipliedBy(9.0/16.0)
        }
        
        statsStack.snp.makeConstraints { make in
            make.top.equalTo(heroButton.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        headerStack.snp.makeConstraints { make in
            make.top.equalTo(statsStack.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(headerStack.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        heroButton.addTarget(self, action: #selector(showPickerOptions), for: .touchUpInside)
        viewAllButton.addTarget(self, action: #selector(viewAllTapped), for: .touchUpInside)
    }

    @objc private func showPickerOptions() {
        let alert = UIAlertController(title: "converter.selectVideo".localized, message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "converter.fromPhotos".localized, style: .default, handler: { _ in self.openPhotoLibrary() }))
        alert.addAction(UIAlertAction(title: "converter.fromFiles".localized, style: .default, handler: { _ in self.openDocumentPicker() }))
        alert.addAction(UIAlertAction(title: "converter.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    private func openPhotoLibrary() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .videos
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func openDocumentPicker() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.movie, .video])
        picker.delegate = self
        present(picker, animated: true)
    }
    
    @objc private func viewAllTapped() {
        // Switch to library tab
        tabBarController?.selectedIndex = 1
    }
    
    // MARK: - Navigation to Progress Page
    
    private func navigateToProgressPage(inputURL: URL) {
        let progressVC = ConversionProgressViewController(inputURL: inputURL)
        progressVC.onConversionComplete = { [weak self] _, _, _, _ in
            self?.updateStats()
            self?.tableView.reloadData()
        }
        progressVC.onConversionCancelled = { [weak self] in
            self?.updateStats()
            self?.tableView.reloadData()
        }
        navigationController?.pushViewController(progressVC, animated: true)
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "converter.failed".localized, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.ok".localized, style: .default))
        present(alert, animated: true)
    }
}

extension AudioConverterViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.getRecentRecords().count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "RecentImportCell", for: indexPath) as! RecentImportCell
        let record = viewModel.getRecentRecords()[indexPath.row]
        cell.configure(
            title: record.fileName ?? "file.unknown".localized,
            meta: "\(record.resolution ?? "N/A") • \(Int(record.fileSize / 1024 / 1024)) MB",
            status: .done,
            duration: formatDuration(record.duration)
        )
        return cell
    }
    
    private func formatDuration(_ d: Double) -> String {
        return String(format: "%02d:%02d", Int(d)/60, Int(d)%60)
    }
}

extension AudioConverterViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let record = viewModel.getRecentRecords()[indexPath.row]
        let targetURLString = record.videoURL ?? record.fileURL
        
        guard let urlString = targetURLString else {
            showErrorAlert(message: "converter.fileNotFound".localized)
            return
        }

        let fileURL = URL(fileURLWithPath: urlString)

        print("📍 Attempting to access video at: \(fileURL.path)")
        print("📍 File exists: \(FileManager.default.fileExists(atPath: fileURL.path))")

        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            showErrorAlert(message: "converter.fileDeleted".localized)
            return
        }

        if record.videoURL != nil {
            let videoPlayerVC = VideoPlayerViewController(
                videoURL: fileURL,
                fileName: record.fileName ?? "file.unknown".localized,
                resolution: record.resolution ?? "1080P",
                frameRate: "24fps"
            )
            present(videoPlayerVC, animated: true)
        } else {
            let conversionVC = ConversionViewController(
                audioURL: fileURL,
                fileName: record.fileName ?? "file.unknown".localized,
                fileSize: record.fileSize,
                duration: record.duration
            )
            navigationController?.pushViewController(conversionVC, animated: true)
        }
    }
}

extension AudioConverterViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let itemProvider = results.first?.itemProvider else { return }

        if itemProvider.hasItemConformingToTypeIdentifier(UTType.movie.identifier) {
            itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.movie.identifier) { [weak self] url, error in
                guard let url = url else { return }
                let sandboxURL = self?.saveVideoToSandbox(url: url)
                guard let sandboxURL = sandboxURL else { return }
                DispatchQueue.main.async {
                    self?.navigateToProgressPage(inputURL: sandboxURL)
                }
            }
        }
    }
}

// UIDocumentPickerDelegate
extension AudioConverterViewController {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }

        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        let sandboxURL = saveVideoToSandbox(url: url)
        guard let sandboxURL = sandboxURL else { return }

        navigateToProgressPage(inputURL: sandboxURL)
    }

    // MARK: - Sandbox Video Management

    private func saveVideoToSandbox(url: URL) -> URL? {
        let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let videosFolder = documentsURL.appendingPathComponent("Videos", isDirectory: true)

        // Create Videos folder if it doesn't exist
        try? FileManager.default.createDirectory(at: videosFolder, withIntermediateDirectories: true)

        // Generate unique filename to avoid conflicts
        let uniqueName = "\(UUID().uuidString)_\(url.lastPathComponent)"
        let destinationURL = videosFolder.appendingPathComponent(uniqueName)

        // Copy file to sandbox
        do {
            try FileManager.default.copyItem(at: url, to: destinationURL)
            print("✅ Video copied to sandbox: \(destinationURL.path)")
            return destinationURL
        } catch {
            print("❌ Failed to copy video to sandbox: \(error)")
            return nil
        }
    }
}
