//
//  HilingualWidgetBundle.swift
//  HilingualWidget
//
//  Created by youngseo on 8/22/26.
//

import WidgetKit
import UIKit
import HilingualDesignSystem
import SwiftUI

@main
struct HilingualWidgetBundle: WidgetBundle {
    init() {
        UIFont.registerPretendardFonts()
    }

    var body: some Widget {
        StreakWidget()
        RecommendedTopicWidget()
    }
}
