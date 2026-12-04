//
//  AdsBootstrap.swift
//  HilingualAds
//
//  Created by 성현주 on 12/1/26.
//

import Foundation
import GoogleMobileAds

@MainActor
public enum AdsBootstrap {

    private static var isStarted = false
    private static var isReady = false
    private static var pending: [() -> Void] = []

    public static func start() {
        guard !isStarted else { return }
        isStarted = true

        muteAds()
        MobileAds.shared.start { _ in
            DispatchQueue.main.async {
                isReady = true
                pending.forEach { $0() }
                pending = []
            }
        }
    }

    static func whenReady(_ block: @escaping () -> Void) {
        isReady ? block() : pending.append(block)
    }

    private static func muteAds() {
        MobileAds.shared.isApplicationMuted = true
        MobileAds.shared.applicationVolume = 0
        MobileAds.shared.audioVideoManager.isAudioSessionApplicationManaged = true
    }
}
