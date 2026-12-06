//
//  WrapUpViewController.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//

import UIKit
import Combine
import SnapKit

final class WrapUpViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: WrapUpViewModel
    private var cancellables = Set<AnyCancellable>()

    // MARK: - UI Components

    private let introView = WrapUpView()
    private let chapterProgressView = WrapUpChapterProgressView(currentChapter: 1)
    private var levelCardView: WrapUpLevelCardView?
    private let snowView = WrapUpSnowView()
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .imgLogoIos)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(
            UIImage(resource: .icClose44WIos),
            for: .normal
        )
        return button
    }()

    private let saveButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(
            UIImage(resource: .icDownloadDiary58Ios),
            for: .normal
        )
        button.layer.cornerRadius = 8
        button.clipsToBounds = true
        return button
    }()
    
    private let shareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("공유하기", for: .normal)
        button.setTitleColor(.hilingualBlack, for: .normal)
        button.titleLabel?.font = .pretendard(.body_m_16)
        button.backgroundColor = .white
        button.layer.cornerRadius = 8
        return button
    }()

    private let bottomButtonStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .fill
        return stackView
    }()

    // MARK: - Life Cycle

    init(viewModel: WrapUpViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
        setLayout()
        setDelegate()
        bind(viewModel: viewModel)
    }

    // MARK: - Setup Methods

    private func setUI() {
        view.backgroundColor = .nightBase
        view.addSubviews(introView)

        introView.onStart = { [weak self] in
            self?.viewModel.startChapter()
        }

        introView.onClose = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }

        closeButton.addTarget(
            self,
            action: #selector(closeDidTap),
            for: .touchUpInside
        )

        saveButton.addTarget(
            self,
            action: #selector(saveDidTap),
            for: .touchUpInside
        )

        shareButton.addTarget(
            self,
            action: #selector(shareDidTap),
            for: .touchUpInside
        )

        bottomButtonStackView.addArrangedSubviews(
            saveButton,
            shareButton
        )
    }

    private func setLayout() {
        introView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    private func setDelegate() {}

    private func bind(viewModel: WrapUpViewModel) {
        viewModel.$currentChapter
            .receive(on: RunLoop.main)
            .sink { [weak self] chapter in
                switch chapter {
                case .intro:
                    break
                case .level:
                    self?.showLevelChapter()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Chapter

    private func showLevelChapter() {
        introView.removeFromSuperview()

        view.addSubviews(
            chapterProgressView,
            logoImageView,
            closeButton,
            bottomButtonStackView
        )

        chapterProgressView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(4)
        }

        logoImageView.snp.makeConstraints {
            $0.top.equalTo(chapterProgressView.snp.bottom).offset(20)
            $0.leading.equalToSuperview().inset(16)
            $0.size.equalTo(CGSize(width: 100, height: 25))
        }

        closeButton.snp.makeConstraints {
            $0.centerY.equalTo(logoImageView)
            $0.trailing.equalToSuperview().inset(16)
            $0.size.equalTo(44)
        }

        let cardView = WrapUpLevelCardView(
            content: viewModel.levelContent,
            cardTopInset: 142
        )

        levelCardView = cardView
        view.addSubviews(snowView, cardView)

        snowView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        cardView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        bottomButtonStackView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(50)
            $0.height.equalTo(58)
        }

        saveButton.snp.makeConstraints {
            $0.width.equalTo(56)
        }

        view.bringSubviewToFront(chapterProgressView)
        view.bringSubviewToFront(logoImageView)
        view.bringSubviewToFront(closeButton)
        view.bringSubviewToFront(bottomButtonStackView)

        cardView.play()
    }

    // MARK: - Actions

    @objc private func closeDidTap() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func saveDidTap() {
        let image = WrapUpLevelCardView.makeShareImage(
            content: viewModel.levelContent
        )

        Task { @MainActor in
            do {
                try await WrapUpImageExporter.saveToPhotos(image)
                showSaveToast()
            } catch {
                return
            }
        }
    }

    @objc private func shareDidTap() {
        let image = WrapUpLevelCardView.makeShareImage(
            content: viewModel.levelContent
        )

        WrapUpImageExporter.share(
            image,
            from: self,
            sourceView: shareButton,
            onSavedToPhotos: { [weak self] in
                self?.showSaveToast()
            }
        )
    }
    
    private func showSaveToast() {
        let toast = ToastMessage()
        toast.configure(
            type: .basic,
            message: "연말결산이 이미지로 저장되었어요."
        )
        view.addSubview(toast)
    }
}
