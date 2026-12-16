//
//  Config.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 24/01/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation
import MapLibre
import WemapCoreSDK
import WemapMapSDK
import WemapMapWidgetsSDK

enum PreferencesKey: String {
    /** versions */
    case mapLibreVersion,
         widgetsVersion,
         // App constants
         simulatorDeviationRange,
         // Core constants
         isUserLocationProjectionOnGraphEnabled,
         pointsOfInterestLoadingTimeoutSeconds,
         isAnalyticsEnabled,
         // Map constants
         switchesLevelsAutomaticallyOnUserMovements,
         staleStateTimeout,
         // Global navigation options
         arrivedDistanceThreshold,
         isUserLocationProjectionOnItineraryEnabled,
         isItineraryRecalculationEnabled,
         userPositionThreshold,
         outdoorOffRouteDistance,
         navigationRecalculationTimeInterval
}

/**
 The session config from this app's Settings.

 - Parameter environment: The backend of the map data and of the itineraries alike.
 */
func makeSessionConfig(environment: Environment) -> SessionConfig {
    .init(
        graphProjection: UserDefaults.bool(forKey: .isUserLocationProjectionOnGraphEnabled, defaultValue: false)
            ? ProjectionOptions() : .disabled,
        pointsOfInterestLoadingTimeout: .seconds(UserDefaults.int(
            forKey: .pointsOfInterestLoadingTimeoutSeconds, defaultValue: 10
        )),
        environment: environment,
        directionsEnvironment: environment,
        isAnalyticsEnabled: UserDefaults.bool(forKey: .isAnalyticsEnabled, defaultValue: true)
    )
}

/** Configures `mapView` for `session`. */
@MainActor
func configureMapView(_ mapView: MapView, with session: MapSession) {
    mapView.configure(with: session)
}

/** Applies this app's user location Settings to a loaded map's `UserLocationManager`. */
@MainActor
func applyUserLocationSettings(to manager: UserLocationManager) {
    manager.switchesLevelsAutomatically = UserDefaults.bool(
        forKey: .switchesLevelsAutomaticallyOnUserMovements, defaultValue: true
    )
    manager.staleStateTimeout = .seconds(UserDefaults.int(forKey: .staleStateTimeout, defaultValue: 5))
}

func sdkVersions() -> [String: Any] {

    let defaultRange = CommonAppConstants.defaultSimulatorDeviationRange
    let range = UserDefaults.double(forKey: .simulatorDeviationRange, defaultValue: defaultRange)
    // The simulator draws from -range/2...range/2, which a negative range would reverse
    CommonAppConstants.simulatorDeviationRange = range < 0 ? defaultRange : range

    let specificKeysAndValues: [PreferencesKey: Any] = [
        .mapLibreVersion: Bundle(for: MLNMapView.self).shortVersionString,
        .widgetsVersion: WemapMapWidgets.version
    ]

    return Dictionary(uniqueKeysWithValues: specificKeysAndValues.map { ($0.rawValue, $1) })
}
