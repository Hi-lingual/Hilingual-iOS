//
//  BaseUIView.swift
//  Hilingual
//
//  Created by 성현주 on 7/2/25.
//

import UIKit

open class BaseUIView: UIView {

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
        setLayout()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func setUI() {}

    open func setLayout() {}
}
