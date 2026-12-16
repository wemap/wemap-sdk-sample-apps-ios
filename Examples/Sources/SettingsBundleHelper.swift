//
//  SettingsBundleHelper.swift
//  Examples
//
//  Created by Evgenii Khrushchev on 24/01/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK

private enum GlobalPreferencesKey: String {
    case appVersion,
         buildNumber,
         sdkVersion
}

enum SettingsBundleHelper {
    
    static func applySettings(customKeysAndValues: [String: Any] = [:]) {
        
        let defaults = UserDefaults.standard
        
        defaults.setValuesForKeys(customKeysAndValues)

        let commonKeysAndValues: [GlobalPreferencesKey: Any] = [
            .appVersion: Bundle.main.shortVersionString,
            .buildNumber: Bundle.main.bundleVersion,
            .sdkVersion: WemapSDKs.version
        ]

        let dict = Dictionary(uniqueKeysWithValues: commonKeysAndValues.map { ($0.rawValue, $1) })
        defaults.setValuesForKeys(dict)
    }
}

extension Bundle {

    /** The bundle's `CFBundleShortVersionString`, or `"Unknown"` when it has none. */
    var shortVersionString: String {
        object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"
    }

    /** The bundle's `CFBundleVersion`, or `"Unknown"` when it has none. */
    var bundleVersion: String {
        object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown"
    }
}

enum CommonAppConstants {
    static let defaultSimulatorDeviationRange: Double = 20

    nonisolated(unsafe) static var simulatorDeviationRange = defaultSimulatorDeviationRange
}
