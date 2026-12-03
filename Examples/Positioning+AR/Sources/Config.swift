//
//  Config.swift
//  Positioning+ARExample
//
//  Created by Evgenii Khrushchev on 24/01/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK
import WemapGeoARSDK
import WemapPositioningSDKVPSARKit

enum PreferencesKey: String {
    case navigationVisibilityDistance,
         // Core constants
         pointsOfInterestLoadingTimeoutSeconds,
         isAnalyticsEnabled
}

func makeSessionConfig() -> SessionConfig {
    .init(
        pointsOfInterestLoadingTimeout: .seconds(UserDefaults.int(
            forKey: .pointsOfInterestLoadingTimeoutSeconds, defaultValue: 10
        )),
        isAnalyticsEnabled: UserDefaults.bool(forKey: .isAnalyticsEnabled, defaultValue: true)
    )
}

/** Applies the Settings screen's AR navigation values to `navigationManager`, once the AR view has loaded. */
@MainActor
func applyARNavigationSettings(to navigationManager: ARNavigationManaging) {
    // Use nil when the value equals the default, so the map configuration can provide it instead.
    let rawDistance = UserDefaults.double(forKey: .navigationVisibilityDistance, defaultValue: 10)
    navigationManager.style = .init(visibilityDistance: rawDistance == 10 ? nil : rawDistance)
}

func sdkVersions() -> [String: Any] {
    [:]
}
