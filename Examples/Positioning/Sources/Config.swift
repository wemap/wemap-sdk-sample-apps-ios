//
//  Config.swift
//  PositioningExample
//
//  Created by Evgenii Khrushchev on 24/01/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK
import WemapPositioningSDKVPSARKit

enum PreferencesKey: String {
    // Core constants
    case isUserLocationProjectionOnGraphEnabled,
         isAnalyticsEnabled
}

func makeSessionConfig() -> SessionConfig {
    .init(
        graphProjection: UserDefaults.bool(forKey: .isUserLocationProjectionOnGraphEnabled, defaultValue: false)
            ? ProjectionOptions() : .disabled,
        isAnalyticsEnabled: UserDefaults.bool(forKey: .isAnalyticsEnabled, defaultValue: true)
    )
}

func sdkVersions() -> [String: Any] {
    [:]
}
