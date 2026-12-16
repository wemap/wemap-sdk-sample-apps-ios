//
//  PackdataStore.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 15/12/2026.
//  Copyright © 2026 Wemap SAS. All rights reserved.
//

import Foundation
import WemapCoreSDK
import WemapMapSDK

/**
 The offline maps (packdata) on this device: tiles, style, fonts, sprites, buildings, POIs and routing graph of a
 venue bundled into one zip, so the map renders with no network at all.

 Each is keyed by map id and backend, so several venues stay side by side and downloading one never touches
 another.
 */
@MainActor
enum PackdataStore {

    /** Starts the name of every default and file here. */
    private static let prefix = "packdata-"
    /** Where an earlier version of the app described the only packdata it kept, without its map id. */
    private static let legacyKey = "packdata"

    private static let fileManager: FileManager = .default
    private static let userDefaults: UserDefaults = .standard

    private static var documentsURL: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /** The packdata stored for `mapID`, or `nil` when this device has not downloaded one. */
    static func stored(mapID: Int, environment: Environment) -> StoredPackdata? {
        stored(forKey: key(mapID: mapID, environment: environment))
    }

    /**
     Downloads the current packdata of `mapID` and stores it, in place of an earlier one of the same map. On a
     failure the earlier one stays as it was.

     - Parameters:
        - mapID: The map to download.
        - environment: The backend to download it from.
        - onProgress: Called with each progress of the download, never once this has returned.
     - Throws: An error when the download fails or its file cannot be stored.
     */
    static func download(
        mapID: Int, environment: Environment, onProgress: (OperationProgress) -> Void
    ) async throws {
        let download = MapSession.createPackdataService(mapID: mapID, environment: environment)
            .startPackdataDownload()
        for await progress in download.progress {
            onProgress(progress)
        }
        try await save(download.value, key: key(mapID: mapID, environment: environment))
    }

    /**
     Whether a packdata newer than the stored one is available for `mapID`. `false` when nothing is stored yet —
     there is no version to compare against, so there is no update to report.
     */
    static func isUpdateAvailable(mapID: Int, environment: Environment) async throws -> Bool {
        guard let eTag = stored(mapID: mapID, environment: environment)?.eTag else {
            return false
        }
        return try await MapSession.createPackdataService(mapID: mapID, environment: environment)
            .isNewPackdataAvailable(eTag: eTag)
    }

    /**
     Creates a session from the packdata stored for `mapID` on the backend of `config` — the offline counterpart of
     `MapSession(mapID:token:config:)`, and the reason a screen can show a venue with no network.

     - Throws: An error when no packdata is stored for `mapID`, or the stored one cannot be read.
     */
    static func makeSession(mapID: Int, config: SessionConfig) async throws -> MapSession {
        try await MapSession(
            offlineZip: fileURL(forKey: key(mapID: mapID, environment: config.environment)), config: config
        )
    }

    private static func save(_ packdata: Packdata, key: String) throws {
        deleteLegacyPackdata()

        let description = try JSONEncoder().encode(StoredPackdata(eTag: packdata.eTag, version: packdata.version))
        // `rename(2)` puts the file in place of the stored one in a single step, so a move that fails leaves that one
        // as it was. `FileManager.moveItem` would need it removed first
        guard rename(packdata.fileURL.path, fileURL(forKey: key).path) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        userDefaults.set(description, forKey: key)
    }

    /** Deletes the packdata an earlier version of the app stored: which map it is of was not kept. */
    private static func deleteLegacyPackdata() {
        guard let data = userDefaults.data(forKey: legacyKey) else {
            return
        }
        if let legacy = try? JSONDecoder().decode(LegacyPackdata.self, from: data) {
            try? fileManager.removeItem(at: documentsURL.appendingPathComponent(legacy.fileName))
        }
        userDefaults.removeObject(forKey: legacyKey)
    }

    private static func stored(forKey key: String) -> StoredPackdata? {
        guard fileManager.fileExists(atPath: fileURL(forKey: key).path),
              let data = userDefaults.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(StoredPackdata.self, from: data)
    }

    /** Not the downloaded file's own name, which is the same for one map id on both backends. */
    private static func fileURL(forKey key: String) -> URL {
        documentsURL.appendingPathComponent("\(key).zip")
    }

    /** Names the default and the file alike. A map id can exist on both backends, as two different maps. */
    private static func key(mapID: Int, environment: Environment) -> String {
        environment == .prod ? "\(prefix)\(mapID)" : "\(prefix)\(environment)-\(mapID)"
    }
}

/** What the app keeps of a downloaded `Packdata` between launches: the file itself lives in Documents. */
struct StoredPackdata: Codable {
    let eTag: String
    let version: String
}

/** What an earlier version of the app kept of its only packdata, as far as deleting it needs. */
private struct LegacyPackdata: Decodable {
    let fileName: String
}
