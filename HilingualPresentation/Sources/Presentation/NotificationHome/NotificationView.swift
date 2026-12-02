//
//  NotificationView.swift
//  HilingualPresentation
//
//  Created by 성현주 on 8/26/25.
//

import UIKit

final class NotificationView: BaseUIView {

    // MARK: - Properties

    var notificationListModel: NotificationListModel = NotificationListModel(type: .feed(""), items: []) {
        didSet { updateView() }
    }

    // MARK: - UI Components

    let tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.separatorStyle = .none
        table.backgroundColor = .white
        table.register(NotificationCell.self, forCellReuseIdentifier: NotificationCell.identifier)
        return table
    }()

    let refreshControl = UIRefreshControl()

    private let emptyView = EmptyView()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
        setLayout()
        updateView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    override func setUI() {
        addSubviews(tableView, emptyView)
        tableView.refreshControl = refreshControl
    }

    override func setLayout() {
        tableView.snp.makeConstraints { $0.edges.equalToSuperview() }
        emptyView.snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.equalToSuperview().offset(160)
        }
    }

    // MARK: - Private

    private func updateView() {
        let items = notificationListModel.items
        let message = "아직 알림이 없어요."
        
        emptyView.configure(message: message, image: UIImage(named: "img_diary_empty_ios", in: .module, compatibleWith: nil))
        
        tableView.isHidden = items.isEmpty
        emptyView.isHidden = !items.isEmpty
        tableView.reloadData()
    }
}
