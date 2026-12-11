//
//  CalendarView.swift
//  HilingualPresentation
//
//  Created by 조영서 on 7/7/25.
//

import UIKit
import SnapKit

final class CalendarView: UIView {

    var onDateSelected: ((Date) -> Void)?
    var onMonthChanged: ((Date) -> Void)?

    // TODO: 연말결산 이벤트 종료 후 제거
    var onWrapUpTapped: (() -> Void)?

    private var currentDate = Date()

    var filledDates: [Date] = [] {
        didSet {
            calendarViews.forEach { $0.filledDates = filledDates }
            updateScrollViewHeight()
        }
    }

    var recoveredDates: [Date] = [] {
        didSet {
            calendarViews.forEach { $0.recoveredDates = recoveredDates }
            updateScrollViewHeight()
        }
    }

    // MARK: - UI Components

    // TODO: 연말결산 이벤트 종료 후 배너 및 관련 레이아웃 제거
    private let bannerView = WrapUpBanner()

    private let headerView = CalendarHeaderView()

    private let weekStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        return stack
    }()

    private let scrollView = UIScrollView()
    private var calendarViews: [CalendarContentView] = []

    private var scrollViewHeightConstraint: Constraint?

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupLayout()
        setupCalendarViews()
        bindHeaderActions()
        configureCalendars(for: currentDate)
        updateWrapUpBanner()
        NotificationCenter.default.addObserver(
            self, selector: #selector(updateWrapUpBanner),
            name: WrapUpAvailability.didChange, object: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        backgroundColor = .white

        layer.cornerRadius = 12
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer.masksToBounds = true

        // TODO: 연말결산 이벤트 종료 후 bannerView 제거
        addSubviews(bannerView, headerView, weekStackView, scrollView)

        // TODO: 연말결산 이벤트 종료 후 제거
        bannerView.addTarget(
            self,
            action: #selector(wrapUpBannerTapped),
            for: .touchUpInside
        )

        ["일", "월", "화", "수", "목", "금", "토"].forEach { symbol in
            let label = UILabel()
            label.text = symbol
            label.font = .pretendard(.body_m_12)
            label.textAlignment = .center
            label.textColor = symbol == "일" ? .alertRed : (symbol == "토" ? .infoBlue : .gray500)
            weekStackView.addArrangedSubview(label)
        }

        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        scrollView.bounces = false
        scrollView.isDirectionalLockEnabled = true
        scrollView.delegate = self
    }

    private func setupLayout() {
        // TODO: 연말결산 이벤트 종료 후 제거
        bannerView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.horizontalEdges.equalToSuperview().inset(16)
        }

        headerView.snp.makeConstraints {
            // TODO: 연말결산 이벤트 종료 후 기존 상단 제약조건으로 복구
            $0.top.equalTo(bannerView.snp.bottom).offset(12)
            $0.horizontalEdges.equalToSuperview()
        }

        weekStackView.snp.makeConstraints {
            $0.top.equalTo(headerView.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview()
        }

        scrollView.snp.makeConstraints {
            $0.top.equalTo(weekStackView.snp.bottom).offset(8)
            $0.leading.trailing.equalToSuperview()
            scrollViewHeightConstraint = $0.height.equalTo(0).constraint
        }
    }

    private func setupCalendarViews() {
        for _ in 0..<3 {
            let calendarView = CalendarContentView()
            calendarView.onDateSelected = { [weak self] date in
                self?.onDateSelected?(date)
            }
            scrollView.addSubview(calendarView)
            calendarViews.append(calendarView)
        }

        calendarViews[0].snp.makeConstraints {
            $0.leading.equalToSuperview()
            $0.top.bottom.equalToSuperview()
            $0.width.equalToSuperview()
        }

        calendarViews[1].snp.makeConstraints {
            $0.leading.equalTo(calendarViews[0].snp.trailing)
            $0.top.bottom.equalToSuperview()
            $0.width.equalToSuperview()
        }

        calendarViews[2].snp.makeConstraints {
            $0.leading.equalTo(calendarViews[1].snp.trailing)
            $0.top.bottom.equalToSuperview()
            $0.width.equalToSuperview()
            $0.trailing.equalToSuperview()
        }
    }

    private func bindHeaderActions() {
        headerView.onMonthChanged = { [weak self] date in
            self?.reload(for: date)
            self?.onMonthChanged?(date)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.contentOffset = CGPoint(x: scrollView.bounds.width, y: 0)
    }

    // MARK: - Actions

    // TODO: 연말결산 이벤트 종료 후 제거
    @objc private func wrapUpBannerTapped() {
        guard WrapUpAvailability.shared.isAvailable else { return }
        onWrapUpTapped?()
    }

    @objc private func updateWrapUpBanner() {
        let isAvailable = WrapUpAvailability.shared.isAvailable
        bannerView.isHidden = !isAvailable
        headerView.snp.remakeConstraints {
            if isAvailable {
                $0.top.equalTo(bannerView.snp.bottom).offset(12)
            } else {
                $0.top.equalToSuperview().offset(16)
            }
            $0.horizontalEdges.equalToSuperview()
        }
        invalidateIntrinsicContentSize()
    }

    // MARK: - Calendar Config

    private func configureCalendars(for date: Date) {
        let prevMonth = Calendar.current.date(byAdding: .month, value: -1, to: date)!
        let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: date)!

        calendarViews[0].reload(for: prevMonth)
        calendarViews[1].reload(for: date)
        calendarViews[2].reload(for: nextMonth)

        calendarViews.forEach {
            $0.filledDates = filledDates
            $0.recoveredDates = recoveredDates
        }

        updateScrollViewHeight()
    }

    // MARK: - Public Methods

    var selectedDate: Date? {
        get { return calendarViews[1].selectedDate }
        set {
            guard let newDate = newValue else { return }
            select(date: newDate)
        }
    }

    func reload(for date: Date) {
        currentDate = date
        configureCalendars(for: currentDate)

        headerView.setCurrentDate(currentDate)
        calendarViews[1].setSelectedDate(date)

        scrollView.setContentOffset(
            CGPoint(x: scrollView.bounds.width, y: 0),
            animated: false
        )
        updateScrollViewHeight()
    }

    func select(date: Date) {
        currentDate = date
        configureCalendars(for: currentDate)

        calendarViews[1].setSelectedDate(date)

        onDateSelected?(date)
        updateScrollViewHeight()
    }

    // MARK: - Height Update

    private func updateScrollViewHeight() {
        layoutIfNeeded()
        let contentHeight = calendarViews[1].intrinsicContentSize.height
        scrollViewHeightConstraint?.update(offset: contentHeight)
        invalidateIntrinsicContentSize()
    }

    override var intrinsicContentSize: CGSize {
        // TODO: 연말결산 이벤트 종료 후 bannerHeight 및 배너 관련 간격 제거
        let bannerHeight: CGFloat = bannerView.isHidden ? 0 : 72
        let headerHeight: CGFloat = 28
        let weekHeight: CGFloat = 20
        let spacing: CGFloat = 16 + (bannerView.isHidden ? 0 : 12) + 12 + 8
        let contentHeight = calendarViews[1].intrinsicContentSize.height

        return CGSize(
            width: UIView.noIntrinsicMetric,
            height: bannerHeight + headerHeight + weekHeight + spacing + contentHeight
        )
    }
}

// MARK: - UIScrollViewDelegate

extension CalendarView: UIScrollViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == self.scrollView, scrollView.contentOffset.y != 0 {
            scrollView.contentOffset.y = 0
        }
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let pageWidth = scrollView.frame.width
        let page = Int(scrollView.contentOffset.x / pageWidth)

        if page == 0 {
            currentDate = Calendar.current.date(byAdding: .month, value: -1, to: currentDate)!
        } else if page == 2 {
            currentDate = Calendar.current.date(byAdding: .month, value: 1, to: currentDate)!
        } else {
            return
        }

        configureCalendars(for: currentDate)
        headerView.setCurrentDate(currentDate)

        let firstDayOfMonth = Calendar.current.date(
            from: Calendar.current.dateComponents([.year, .month], from: currentDate)
        )!
        calendarViews[1].setSelectedDate(firstDayOfMonth)
        onDateSelected?(firstDayOfMonth)

        scrollView.setContentOffset(
            CGPoint(x: pageWidth, y: 0),
            animated: false
        )
        updateScrollViewHeight()

        onMonthChanged?(currentDate)
    }
}
