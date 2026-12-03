//
//  GlobalNavigationOptions.swift
//  Examples
//
//  Created by Evgenii Khrushchev on 03/07/2024.
//  Copyright © 2024 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK

var globalNavigationOptions: NavigationOptions {
    let defaults = RecalculationOptions()
    return .init(
        arrivedDistanceThreshold: UserDefaults.double(forKey: .arrivedDistanceThreshold, defaultValue: 15),
        projection: UserDefaults.bool(forKey: .isUserLocationProjectionOnItineraryEnabled, defaultValue: true)
            ? ProjectionOptions() : .disabled,
        recalculation: .init(
            isEnabled: UserDefaults.bool(forKey: .isItineraryRecalculationEnabled, defaultValue: true),
            indoorOffRouteDistance: UserDefaults.double(
                forKey: .userPositionThreshold, defaultValue: defaults.indoorOffRouteDistance
            ),
            minimumInterval: UserDefaults.double(
                forKey: .navigationRecalculationTimeInterval, defaultValue: defaults.minimumInterval
            ),
            outdoorOffRouteDistance: UserDefaults.double(
                forKey: .outdoorOffRouteDistance, defaultValue: defaults.outdoorOffRouteDistance
            )
        )
    )
}
