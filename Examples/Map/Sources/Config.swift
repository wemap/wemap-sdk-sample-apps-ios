//
//  Config.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 24/01/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK
import WemapMapSDK

enum PreferencesKey: String {
    /** versions */
    case mapVersion,
         mapLibreVersion,
         // App constants
         simulatorDeviationRange,
         // Core constants
         isItineraryRecalculationEnabled,
         isUserLocationProjectionOnItineraryEnabled,
         isUserLocationProjectionOnGraphEnabled,
         pointsOfInterestLoadingTimeoutSeconds,
         isAnalyticsEnabled,
         // Map constants
         switchesLevelsAutomaticallyOnUserMovements,
         staleStateTimeout,
         // Global navigation options
         arrivedDistanceThreshold,
         userPositionThreshold,
         navigationRecalculationTimeInterval
}

func makeSessionConfig() -> SessionConfig {
    .init(
        isItineraryRecalculationEnabled: UserDefaults.bool(
            forKey: .isItineraryRecalculationEnabled, defaultValue: true
        ),
        isUserLocationProjectionOnItineraryEnabled: UserDefaults.bool(
            forKey: .isUserLocationProjectionOnItineraryEnabled, defaultValue: true
        ),
        isUserLocationProjectionOnGraphEnabled: UserDefaults.bool(
            forKey: .isUserLocationProjectionOnGraphEnabled, defaultValue: false
        ),
        pointsOfInterestLoadingTimeout: .seconds(UserDefaults.int(
            forKey: .pointsOfInterestLoadingTimeoutSeconds, defaultValue: 10
        )),
        isAnalyticsEnabled: UserDefaults.bool(forKey: .isAnalyticsEnabled, defaultValue: true)
    )
}

func makeMapViewConfig() -> MapViewConfig {
    .init(
        switchesLevelsAutomaticallyOnUserMovements: UserDefaults.bool(
            forKey: .switchesLevelsAutomaticallyOnUserMovements, defaultValue: true
        ),
        staleStateTimeout: .seconds(UserDefaults.int(forKey: .staleStateTimeout, defaultValue: 5))
    )
}

func sdkVersions() -> [String: Any] {

    CommonAppConstants.simulatorDeviationRange = UserDefaults
        .double(forKey: .simulatorDeviationRange, defaultValue: CommonAppConstants.simulatorDeviationRange)

    let specificKeysAndValues: [PreferencesKey: Any] = [
        .mapVersion: Bundle.map.version,
        .mapLibreVersion: Bundle.mapLibre.version
    ]

    return Dictionary(uniqueKeysWithValues: specificKeysAndValues.map { ($0.rawValue, $1) })
}
