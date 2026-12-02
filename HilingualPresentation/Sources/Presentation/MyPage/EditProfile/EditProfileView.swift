//
//  EditProfileView.swift
//  HilingualPresentation
//
//  Created by 성현주 on 8/20/25.
//

import UIKit
import SnapKit

final class EditProfileView: BaseUIView {

    // MARK: - Public Callback

    var onSelectDefaultImage: (() -> Void)?
    var onSelectGallery: (() -> Void)?
    var onNicknameTapped: (() -> Void)?

    // MARK: - UI Components

    let backButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(named: "ic_arrow_left_black_24_ios", in: .module, compatibleWith: nil), for: .normal)
        return button
    }()

    let modal: Modal = {
        let modal = Modal()
        modal.isHidden = true
        return modal
    }()

    let profileImageView = EditableProfileImageView()

    let nicknameRow = ProfileRow(title: "닉네임", value: "sereal", type: .editable)
    let socialRow = ProfileRow(title: "연결된 소셜 계정", value: "애플 로그인")

    let withdrawButton: UIButton = {
        let button = UIButton()
        let title = "회원탈퇴"
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.gray400,
            .font: UIFont.pretendard(.body_r_14),
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        let attributedTitle = NSAttributedString(string: title, attributes: attributes)
        button.setAttributedTitle(attributedTitle, for: .normal)
        return button
    }()


    // MARK: - UI Setup

    override func setUI() {
        backgroundColor = .white
        addSubviews(backButton, profileImageView, nicknameRow, socialRow, withdrawButton, modal)
        configureModal()
        configureNicknameRow()
    }

    override func setLayout() {

        modal.snp.makeConstraints { $0.edges.equalToSuperview() }


        backButton.snp.makeConstraints {
            $0.top.equalToSuperview().inset(16)
            $0.leading.equalToSuperview().inset(16)
            $0.size.equalTo(24)
        }

        profileImageView.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide).offset(40)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(120)
        }

        nicknameRow.snp.makeConstraints {
            $0.top.equalTo(profileImageView.snp.bottom).offset(48)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(58)
        }

        socialRow.snp.makeConstraints {
            $0.top.equalTo(nicknameRow.snp.bottom).offset(12)
            $0.leading.trailing.equalTo(nicknameRow)
            $0.height.equalTo(58)
        }

        withdrawButton.snp.makeConstraints {
            $0.bottom.equalToSuperview().inset(40)
            $0.centerX.equalToSuperview()
        }
    }

    private func configureModal() {
            modal.configure(
                title: "이미지 선택하기",
                items: [
                    Modal.Item(title: "기본 이미지로 변경하기", image: UIImage(resource: .icImage24Ios), handler: { [weak self] in
                        self?.onSelectDefaultImage?()
                        self?.modal.dismissModal()
                    }),
                    Modal.Item(title: "갤러리에서 선택하기", image: DSImage.icGallary24Ios, handler: { [weak self] in
                        self?.onSelectGallery?()
                        self?.modal.dismissModal()
                    })
                ]
            )
        }

    private func configureNicknameRow() {
        nicknameRow.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(nicknameRowTapped))
        nicknameRow.addGestureRecognizer(tapGesture)
    }

    @objc private func nicknameRowTapped() {
        onNicknameTapped?()
    }
}

extension EditProfileView {
    public func configure(profileImageURL: String?, nickname: String, provider: String) {
        profileImageView.setImage(urlString: profileImageURL)
        nicknameRow.setValue(value: nickname)
        socialRow.setValue(value: provider)
    }
}
