//
//  UserDefaults+Additions.swift
//  Examples
//
//  Created by Evgenii Khrushchev on 15/11/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import Foundation

extension UserDefaults {
    
    static func bool(forKey key: PreferencesKey, defaultValue: Bool) -> Bool {
        UserDefaults.value(forKey: key) != nil ? standard.bool(forKey: key.rawValue) : defaultValue
    }
    
    static func value(forKey key: PreferencesKey) -> Any? {
        standard.value(forKey: key.rawValue)
    }
    
    /**
     The number in the Settings screen's field for `key`, or `defaultValue` when the field was never edited, is empty
     or holds no valid number.
     */
    static func double(forKey key: PreferencesKey, defaultValue: Double) -> Double {
        // Not `double(forKey:)`, which reads an empty or invalid text as 0
        guard let value = standard.string(forKey: key.rawValue).flatMap(Double.init), value.isFinite else {
            return defaultValue
        }
        return value
    }
    
    /** The same as `double(forKey:defaultValue:)`, for a whole number. */
    static func int(forKey key: PreferencesKey, defaultValue: Int) -> Int {
        standard.string(forKey: key.rawValue).flatMap { Int($0) } ?? defaultValue
    }
}
