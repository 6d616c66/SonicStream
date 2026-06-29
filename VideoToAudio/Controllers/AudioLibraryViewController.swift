import UIKit
import AVFoundation
import SnapKit

class AudioLibraryViewController: UIViewController {

    private let viewModel = MainViewModel()
    private var filteredRecords: [VideoRecord] = []
    private var allRecords: [VideoRecord] = []

    // MARK: - Sort & Filter State
    enum SortOption: Int, CaseIterable {
        case dateDesc = 0
        case dateAsc = 1
        case nameAsc = 2
        case nameDesc = 3
        case sizeDesc = 4
        case sizeAsc = 5

        var title: String {
            switch self {
            case .dateDesc: return "sort.dateDesc".localized
            case .dateAsc: return "sort.dateAsc".localized
            case .nameAsc: return "sort.nameAsc".localized
            case .nameDesc: return "sort.nameDesc".localized
            case .sizeDesc: return "sort.sizeDesc".localized
            case .sizeAsc: return "sort.sizeAsc".localized
            }
        }
    }

    enum FilterOption: CaseIterable {
        case all
        case m4a
        case mp3
        case wav

        var title: String {
            switch self {
            case .all: return "filter.all".localized
            case .m4a: return "filter.m4a".localized
            case .mp3: return "filter.mp3".localized
            case .wav: return "filter.wav".localized
            }
        }
    }

    private var currentSortOption: SortOption = .dateDesc
    private var currentFilterOption: FilterOption = .all
    private var isSortMenuVisible = false
    
    // MARK: - UI
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = true
        sv.alwaysBounceVertical = true
        return sv
    }()
    private let contentView = UIView()
    
    private let headerTitle: UILabel = {
        let l = UILabel()
        l.text = "library.title".localized
        l.font = .systemFont(ofSize: 34, weight: .bold)
        l.textColor = AppColors.textPrimary
        return l
    }()
    private let headerSubtitle: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()
    private let filterButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "line.3.horizontal.decrease"), for: .normal)
        btn.tintColor = AppColors.textPrimary
        return btn
    }()
    
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "library.search".localized
        sb.searchBarStyle = .minimal
        sb.barTintColor = .clear
        sb.searchTextField.backgroundColor = AppColors.surfaceContainer
        sb.searchTextField.textColor = AppColors.textPrimary
        return sb
    }()
    
    // Stats
    private let storageCard = StatsContainer(title: "library.storage".localized, value: "0.0", unit: "GB", color: AppColors.textPrimary)
    private let convertedCard = StatsContainer(title: "library.converted".localized, value: "0", unit: "library.items".localized, color: AppColors.success)

    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.isScrollEnabled = false
        return tv
    }()

    private let tipCard = TipCardView(tip: "library.tip".localized)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.surface
        navigationController?.setNavigationBarHidden(true, animated: false)
        setupUI()
        setupNotifications()
        searchBar.delegate = self
        filterButton.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        reloadData()
    }

    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleLanguageChange), name: .languageChanged, object: nil)
    }

    @objc private func handleLanguageChange() {
        // Refresh UI with new language
        headerTitle.text = "library.title".localized
        searchBar.placeholder = "library.search".localized
        storageCard.title = "library.storage".localized
        convertedCard.title = "library.converted".localized
        reloadData()
    }

    private func reloadData() {
        allRecords = viewModel.getRecentRecords()
        applyFilterAndSort()
        storageCard.valueLabel.text = viewModel.getTotalStorageStats()
        convertedCard.valueLabel.text = "\(allRecords.count)"
        updateFilteredListUI()
    }

    private func updateFilteredListUI() {
        headerSubtitle.text = "\(filteredRecords.count) \(filteredRecords.count == 1 ? "library.items".localized : "library.items".localized)"
        tableView.reloadData()

        // Update tableView height based on content
        let rowHeight: CGFloat = 80
        tableView.snp.updateConstraints {
            $0.height.equalTo(CGFloat(max(filteredRecords.count, 1)) * rowHeight)
        }
        view.layoutIfNeeded()
    }

    private func applyFilterAndSort() {
        var records = allRecords

        // 1. Apply search query first
        if let searchText = searchBar.text, !searchText.isEmpty {
            records = records.filter {
                ($0.fileName ?? "").localizedCaseInsensitiveContains(searchText)
            }
        }

        // 2. Apply filter
        switch currentFilterOption {
        case .all:
            break
        case .m4a:
            records = records.filter { ($0.fileURL ?? "").lowercased().contains(".m4a") }
        case .mp3:
            records = records.filter { ($0.fileURL ?? "").lowercased().contains(".mp3") }
        case .wav:
            records = filterRecordsByExtension(records, ext: "wav")
        }

        // 3. Apply sort
        switch currentSortOption {
        case .dateDesc:
            records.sort { ($0.importDate ?? Date.distantPast) > ($1.importDate ?? Date.distantPast) }
        case .dateAsc:
            records.sort { ($0.importDate ?? Date.distantPast) < ($1.importDate ?? Date.distantPast) }
        case .nameAsc:
            records.sort { ($0.fileName ?? "") < ($1.fileName ?? "") }
        case .nameDesc:
            records.sort { ($0.fileName ?? "") > ($1.fileName ?? "") }
        case .sizeDesc:
            records.sort { $0.fileSize > $1.fileSize }
        case .sizeAsc:
            records.sort { $0.fileSize < $1.fileSize }
        }

        filteredRecords = records
    }

    private func filterRecordsByExtension(_ records: [VideoRecord], ext: String) -> [VideoRecord] {
        return records.filter { ($0.fileURL ?? "").lowercased().contains(".\(ext)") }
    }

    // MARK: - Filter/Sort Actions

    @objc private func filterButtonTapped() {
        let alert = UIAlertController(title: "sortFilter.title".localized, message: nil, preferredStyle: .actionSheet)

        // Option 1: Sort
        alert.addAction(UIAlertAction(title: "sortFilter.sort".localized, style: .default) { [weak self] _ in
            self?.showSortOptions()
        })

        // Option 2: Filter
        alert.addAction(UIAlertAction(title: "sortFilter.filter".localized, style: .default) { [weak self] _ in
            self?.showFilterOptions()
        })

        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = filterButton
            popover.sourceRect = filterButton.bounds
        }

        present(alert, animated: true)
    }

    private func showSortOptions() {
        let alert = UIAlertController(title: "sortFilter.sortBy".localized, message: nil, preferredStyle: .actionSheet)

        for option in SortOption.allCases {
            let action = UIAlertAction(title: option.title + (option == currentSortOption ? " ✓" : ""), style: .default) { [weak self] _ in
                self?.currentSortOption = option
                self?.reloadData()
            }
            alert.addAction(action)
        }

        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = filterButton
            popover.sourceRect = filterButton.bounds
        }

        present(alert, animated: true)
    }

    private func showFilterOptions() {
        let alert = UIAlertController(title: "sortFilter.filterBy".localized, message: nil, preferredStyle: .actionSheet)

        for option in FilterOption.allCases {
            let action = UIAlertAction(title: option.title + (option == currentFilterOption ? " ✓" : ""), style: .default) { [weak self] _ in
                self?.currentFilterOption = option
                self?.reloadData()
            }
            alert.addAction(action)
        }

        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = filterButton
            popover.sourceRect = filterButton.bounds
        }

        present(alert, animated: true)
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { $0.edges.equalToSuperview() }
        contentView.snp.makeConstraints { $0.edges.width.equalToSuperview() }

        // Add safe area insets to scroll content so it doesn't hide under tab bar
        scrollView.contentInsetAdjustmentBehavior = .always
        
        // Brand nav
        let brandIcon = UIImageView(image: UIImage(systemName: "waveform"))
        brandIcon.tintColor = AppColors.primary
        let brandLabel = UILabel()
        brandLabel.text = "converter.title".localized
        brandLabel.font = .systemFont(ofSize: 20, weight: .bold)
        brandLabel.textColor = AppColors.primary
        let brandStack = UIStackView(arrangedSubviews: [brandIcon, brandLabel])
        brandStack.spacing = 8
        brandStack.alignment = .center
        contentView.addSubview(brandStack)
        brandStack.snp.makeConstraints {
            $0.top.equalToSuperview().offset(12)
            $0.leading.equalToSuperview().offset(20)
        }
        
        // Header
        let headerRow = UIView()
        contentView.addSubview(headerRow)
        headerRow.addSubview(headerTitle)
        headerRow.addSubview(headerSubtitle)
        headerRow.addSubview(filterButton)
        
        headerRow.snp.makeConstraints {
            $0.top.equalTo(brandStack.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        headerTitle.snp.makeConstraints {
            $0.top.leading.equalToSuperview()
        }
        headerSubtitle.snp.makeConstraints {
            $0.top.equalTo(headerTitle.snp.bottom).offset(4)
            $0.leading.bottom.equalToSuperview()
        }
        filterButton.snp.makeConstraints {
            $0.trailing.equalToSuperview()
            $0.top.equalToSuperview()
            $0.size.equalTo(32)
        }
        
        // Search
        contentView.addSubview(searchBar)
        searchBar.snp.makeConstraints {
            $0.top.equalTo(headerRow.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(12)
        }
        
        // Stats
        let statsStack = UIStackView(arrangedSubviews: [storageCard, convertedCard])
        statsStack.axis = .horizontal
        statsStack.spacing = 12
        statsStack.distribution = .fillEqually
        contentView.addSubview(statsStack)
        statsStack.snp.makeConstraints {
            $0.top.equalTo(searchBar.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
        
        // Table
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(AudioLibraryCell.self, forCellReuseIdentifier: "AudioLibraryCell")
        tableView.isScrollEnabled = false // Let parent scrollView handle scrolling
        tableView.separatorStyle = .none
        contentView.addSubview(tableView)

        // Give tableView estimated height based on rows - it will expand to fit content
        let estimatedRows = max(filteredRecords.count, 5)
        let rowHeight: CGFloat = 80
        tableView.snp.makeConstraints {
            $0.top.equalTo(statsStack.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview()
            $0.height.equalTo(CGFloat(estimatedRows) * rowHeight)
        }

        // Tip card
        contentView.addSubview(tipCard)
        tipCard.snp.makeConstraints {
            $0.top.equalTo(tableView.snp.bottom).offset(16)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().offset(-24)
            $0.height.equalTo(80) // Fixed height for tip card
        }
    }

    private func formatDuration(_ d: Double) -> String {
        String(format: "%02d:%02d", Int(d)/60, Int(d)%60)
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let f = DateFormatter()
        f.dateFormat = "MMM dd"
        return f.string(from: date)
    }
}

// MARK: - TableView
extension AudioLibraryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRecords.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AudioLibraryCell", for: indexPath) as! AudioLibraryCell
        let record = filteredRecords[indexPath.row]
        cell.configure(
            title: record.fileName ?? "file.unknown".localized,
            duration: formatDuration(record.duration),
            date: formatDate(record.importDate),
            size: String(format: "%.1f MB", record.fileSize / (1024*1024))
        )

        cell.playButton.tag = indexPath.row
        cell.playButton.addTarget(self, action: #selector(playTapped(_:)), for: .touchUpInside)
        cell.shareButton.tag = indexPath.row
        cell.shareButton.addTarget(self, action: #selector(shareTapped(_:)), for: .touchUpInside)

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let record = filteredRecords[indexPath.row]
        guard let urlString = record.fileURL else { return }
        let audioURL = URL(fileURLWithPath: urlString)
        guard FileManager.default.fileExists(atPath: audioURL.path) else {
            showAlert("converter.fileDeleted".localized)
            return
        }
        let vc = ConversionViewController(
            audioURL: audioURL,
            fileName: record.fileName ?? "file.unknown".localized,
            fileSize: record.fileSize,
            duration: record.duration
        )
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Swipe Actions
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "common.delete".localized) { [weak self] _, _, completion in
            self?.deleteRecord(at: indexPath)
            completion(true)
        }
        deleteAction.backgroundColor = AppColors.error

        let shareAction = UIContextualAction(style: .normal, title: "common.share".localized) { [weak self] _, _, completion in
            self?.shareRecord(at: indexPath)
            completion(true)
        }
        shareAction.backgroundColor = AppColors.primary

        return UISwipeActionsConfiguration(actions: [deleteAction, shareAction])
    }

    // MARK: - Context Menu
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let record = filteredRecords[indexPath.row]

        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let playAction = UIAction(title: "common.play".localized, image: UIImage(systemName: "play.circle")) { _ in
                self?.playRecord(at: indexPath)
            }

            let shareAction = UIAction(title: "common.share".localized, image: UIImage(systemName: "square.and.arrow.up")) { _ in
                self?.shareRecord(at: indexPath)
            }

            let deleteAction = UIAction(title: "common.delete".localized, image: UIImage(systemName: "trash"), attributes: .destructive) { _ in
                self?.deleteRecord(at: indexPath)
            }

            return UIMenu(title: record.fileName ?? "file.unknown".localized, children: [playAction, shareAction, deleteAction])
        }
    }

    @objc private func playTapped(_ sender: UIButton) {
        playRecord(at: IndexPath(row: sender.tag, section: 0))
    }

    private func playRecord(at indexPath: IndexPath) {
        let record = filteredRecords[indexPath.row]
        guard let urlString = record.fileURL else { return }
        let url = URL(fileURLWithPath: urlString)
        guard FileManager.default.fileExists(atPath: url.path) else {
            showAlert("converter.fileNotFound".localized)
            return
        }
        let vc = ConversionViewController(
            audioURL: url,
            fileName: record.fileName ?? "file.unknown".localized,
            fileSize: record.fileSize,
            duration: record.duration
        )
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func shareTapped(_ sender: UIButton) {
        shareRecord(at: IndexPath(row: sender.tag, section: 0))
    }

    private func shareRecord(at indexPath: IndexPath) {
        let record = filteredRecords[indexPath.row]
        guard let urlString = record.fileURL else { return }
        let url = URL(fileURLWithPath: urlString)
        let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        present(vc, animated: true)
    }

    private func deleteRecord(at indexPath: IndexPath) {
        let record = filteredRecords[indexPath.row]

        let alert = UIAlertController(title: "common.delete".localized, message: "common.deleteConfirm".localized, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.delete".localized, style: .destructive) { [weak self] _ in
            // Delete audio file
            if let fileURL = record.fileURL {
                try? FileManager.default.removeItem(atPath: fileURL)
            }
            // Delete from CoreData
            CoreDataManager.shared.deleteRecord(record)
            // Update local arrays
            self?.filteredRecords.remove(at: indexPath.row)
            self?.allRecords.removeAll { $0.id == record.id }
            // Update UI
            self?.tableView.deleteRows(at: [indexPath], with: .automatic)
            self?.updateStats()
            // Update tableView height
            let rowHeight: CGFloat = 80
            self?.tableView.snp.updateConstraints {
                $0.height.equalTo(CGFloat(max(self?.filteredRecords.count ?? 1, 1)) * rowHeight)
            }
            self?.view.layoutIfNeeded()
        })
        alert.addAction(UIAlertAction(title: "common.cancel".localized, style: .cancel))
        present(alert, animated: true)
    }

    private func updateStats() {
        headerSubtitle.text = "\(allRecords.count) \(allRecords.count == 1 ? "library.items".localized : "library.items".localized)"
        storageCard.valueLabel.text = viewModel.getTotalStorageStats()
        convertedCard.valueLabel.text = "\(allRecords.count)"
    }

    private func showAlert(_ msg: String) {
        let a = UIAlertController(title: "common.error".localized, message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "common.ok".localized, style: .default))
        present(a, animated: true)
    }
}

// MARK: - Search
extension AudioLibraryViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applyFilterAndSort()
        updateFilteredListUI()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
