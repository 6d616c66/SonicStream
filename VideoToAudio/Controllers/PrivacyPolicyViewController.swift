//
//  PrivacyPolicyViewController.swift
//  VideoToAudio
//
//  隐私政策页面
//

import UIKit
import SnapKit

class PrivacyPolicyViewController: UIViewController {

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsVerticalScrollIndicator = true
        sv.alwaysBounceVertical = true
        return sv
    }()

    private let contentView = UIView()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "privacy.title".localized
        l.font = .systemFont(ofSize: 28, weight: .bold)
        l.textColor = AppColors.textPrimary
        l.numberOfLines = 0
        return l
    }()

    private let lastUpdatedLabel: UILabel = {
        let l = UILabel()
        l.text = "privacy.lastUpdated".localized
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = AppColors.textSecondary
        return l
    }()

    private let contentTextView: UITextView = {
        let tv = UITextView()
        tv.isEditable = false
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textColor = AppColors.textPrimary
        tv.font = .systemFont(ofSize: 15, weight: .regular)
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        loadContent()
    }

    private func setupNavigationBar() {
        title = "privacy.navTitle".localized
        navigationItem.largeTitleDisplayMode = .never

        let backButton = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(backTapped))
        backButton.tintColor = AppColors.primary
        navigationItem.leftBarButtonItem = backButton
    }

    private func setupUI() {
        view.backgroundColor = AppColors.surface

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalToSuperview()
        }

        contentView.addSubview(titleLabel)
        contentView.addSubview(lastUpdatedLabel)
        contentView.addSubview(contentTextView)

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        lastUpdatedLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview().inset(20)
        }

        contentTextView.snp.makeConstraints {
            $0.top.equalTo(lastUpdatedLabel.snp.bottom).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().offset(-40)
        }
    }

    private func loadContent() {
        contentTextView.text = """
        privacy.content1

        privacy.content2

        privacy.content3

        privacy.content4

        privacy.content5

        privacy.content6

        privacy.content7

        privacy.content8

        privacy.content9

        privacy.content10
        """
    }

    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
}
