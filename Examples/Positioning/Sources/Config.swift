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
    case positioningVersion,
         // Core constants
         isUserLocationProjectionOnItineraryEnabled,
         isUserLocationProjectionOnGraphEnabled,
         isAnalyticsEnabled
}

func makeSessionConfig() -> SessionConfig {
    .init(
        isUserLocationProjectionOnItineraryEnabled: UserDefaults.bool(
            forKey: .isUserLocationProjectionOnItineraryEnabled, defaultValue: true
        ),
        isUserLocationProjectionOnGraphEnabled: UserDefaults.bool(
            forKey: .isUserLocationProjectionOnGraphEnabled, defaultValue: false
        ),
        isAnalyticsEnabled: UserDefaults.bool(forKey: .isAnalyticsEnabled, defaultValue: true)
    )
}

func sdkVersions() -> [String: Any] {
    let specificKeysAndValues: [PreferencesKey: Any] = [
        .positioningVersion: Bundle.positioningVPSARKit.version
    ]

    return Dictionary(uniqueKeysWithValues: specificKeysAndValues.map { ($0.rawValue, $1) })
}
