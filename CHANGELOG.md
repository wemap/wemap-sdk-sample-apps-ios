# Change Log

This log covers the **sample apps**, in the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format.
From 2026.10.0 a release ships with a release of the map widgets and is named by date, with
[CalVer](https://calver.org/) `YYYY.MM.MICRO`; its `Dependencies` names the [WemapSDKs][sdk-releases] and
[Map widgets][widgets-releases] releases it is built with, where each SDK's own changes are. Earlier sections
are named after the SDK release they shipped with; those older than 0.28.0 predate that repository and carry
no link.

[sdk-releases]: https://github.com/wemap/wemap-sdk-ios-distribution/releases
[widgets-releases]: https://github.com/wemap/wemap-sdk-ios-widgets-distribution/releases

---

## [2026.12.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/2026.12.1)

### Changed

* Sample(Map): the points of interest screen is a searchable list in a sheet over the map that selects, highlights, hides and
  filters POIs by one of the map's own tags, with a chip per state to reset it
* Sample(Map): the offline map's download button shows the percentage downloaded
* Sample(Map): several offline maps are kept side by side, and the one loaded offline is the map id typed in the
  field. An offline map downloaded by an earlier version has to be downloaded again, and its file is deleted at the
  next download

### Fixed

* Sample(Map): on the points of interest screen, selecting a POI from the list open in full brings the list down
  to its half so the map shows the POI, with the keyboard put away, a selection the SDK refuses is said, and
  "Fit" with no POI highlighted leaves the list where it is
* Sample(Map): checking for an offline map's updates and downloading it use the map id typed in the field, not the
  first one used since the app started
* Sample(Map): the Prod/Dev switch selects the backend of sessions and itineraries too, not only of offline map
  downloads. Dev starts with an empty map id, as the sample's own map is on Prod only
* Sample(Map): the offline map's button offers to check for updates right after a download
* Sample(Map): an offline map's update is offered only for the map id it was found for
* Sample(Map): an offline map's update that cannot be saved leaves the stored map as it was
* Sample(Map): an offline map whose file is missing or fails to load can be downloaded again
* Sample(Map): Load map stays disabled while a map loads, and offline until the map typed in the field is downloaded
* Sample(Map, Map+Positioning): a map opens with the location source selected when Load map was tapped, not one
  picked while it was loading
* Sample(Map+Positioning, Positioning, Positioning+AR): Load map asks for a valid map id when the field has none,
  instead of crashing the app, and says why a map failed to load
* Sample(All): a setting left empty or with an invalid number uses its default value instead of 0
* Sample(Map): a simulator deviation range that is negative uses the default too, instead of crashing the app when a
  map opens with the simulator
* Sample(Map, Map+Positioning): starting a navigation from the user's position to an outdoor point no longer crashes
  the app
* Sample(Map, Map+Positioning): Start navigation is enabled again after a navigation that arrives at once, and stays
  disabled while one starts, so a second start no longer disables Stop for the navigation that runs
* Sample(Map, Map+Positioning, Positioning+AR): a navigation stopped while it starts no longer leaves the simulator
  walking its route
* Sample(Map+Positioning): a navigation that fails to start from the user's position can be started again
* Sample(Map+Positioning): unselecting a POI while its itinerary is computed no longer crashes the app, and selecting
  another one no longer shows the first one's itinerary for it
* Sample(Map+Positioning): tapping the itinerary button twice no longer draws two itineraries
* Sample(Map+Positioning): on the VPS screen, an itinerary asked before the user is localized is drawn once the
  scan finds the position, instead of crashing the app after 20 seconds
* Sample(Positioning+AR): a navigation that fails to start says why
* Sample(Positioning+AR): Start navigation is enabled only with a POI selected and no navigation running or starting;
  on the VPS screen, only with a VPS position too
* Sample(Positioning+AR): Start scanning stays disabled while a scan is running

### Dependencies

* [WemapSDKs 1.1.0](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/1.1.0), from 1.0.0
* [Map widgets 0.4.0](https://github.com/wemap/wemap-sdk-ios-widgets-distribution/releases/tag/0.4.0), from 0.3.0

## [2026.12.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/2026.12.0)

### Changed

* Sample(Map+Positioning): the VPS screens show "Hold the phone straight in front of you" while the camera points too
  low, from `scanIssues`, instead of the error toast flashing once per camera frame
* Sample(Map): the SwiftUI map screen binds a camera position, follows the user with an animated button and
  reads the camera from `onCameraChange`
* Sample(Map): the offline map remembers its downloaded package by its version, file name and ETag
* Sample(All): the settings show one *Wemap SDKs* version, pre-release suffix included, instead of one per SDK, and
  the map apps add the *Wemap Widgets* version
* Examples: the recalculation and itinerary-projection switches are in the Map and Map+Positioning navigation settings
  and apply to each navigation, and the Positioning sample's projection switch, which no navigation read, is gone
* Sample(Map, Map+Positioning): the automatic level switch and stale timeout settings are applied to the map's
  `UserLocationManager` once the map has loaded, instead of to the map's config
* Sample(Positioning+AR, Map+Positioning+AR): the AR navigation settings are applied as a style on the AR view's
  navigation manager once the view has loaded, instead of to the view's config
* Sample(Map, Map+Positioning, Map+Positioning+AR): the navigation settings take the outdoor off-route distance, and
  the projection switches set the SDK's projection options

### Fixed

* Sample(Map+Positioning): the VPS camera no longer closes the moment it opens, leaving the map without a position

### Dependencies

* [WemapSDKs 1.0.0](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/1.0.0), from 1.0.0-beta.2
* [Map widgets 0.3.0](https://github.com/wemap/wemap-sdk-ios-widgets-distribution/releases/tag/0.3.0), from 0.2.0

## [2026.11.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/2026.11.0)

### Added

* Sample(All): a *Report usage analytics* switch in every app's settings, reading `SessionConfig.isAnalyticsEnabled`
  for the next map loaded

### Changed

* Sample(All): the apps that ran on iOS 15.0 need iOS 15.5, the SDKs' new minimum
* Sample(Map): the SwiftUI itinerary planner lists the map's POIs in a sheet, and picking one opens the form
  towards it
* Sample(Map): the UIKit itinerary planner lists the map's POIs by route distance from the simulated user, and
  picking one opens the form towards it

### Fixed

* Sample(Map): the SwiftUI itinerary planner and *Map in SwiftUI* opened over Montpellier whatever the map — the
  planner now opens on the map's own bounds, and *Map in SwiftUI* at the map's centre
* Sample(All): on a phone in dark mode, the title and buttons of a map screen's navigation bar were drawn white
  over the light map — the apps keep a light appearance, as the map does
* Sample(Map): VoiceOver on the *Custom credits* screen read only its two buttons — the map's annotations, labels
  and compass are now reachable too
* Sample(Map): on an iPad the UIKit itinerary planner's navigation buttons sat under the POIs sheet — they now stay
  clear of it on any device
* Sample(Map), Sample(Map+Positioning): after a navigation ended on arrival, the simulated user kept walking the
  old route
* Sample(Map): the UIKit itinerary planner offered *Start navigation* for a route not starting at the user, which
  could announce the arrival at once

### Dependencies

* [WemapSDKs 1.0.0-beta.2](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/1.0.0-beta.2), from
  1.0.0-beta.1
* [Map widgets 0.2.0](https://github.com/wemap/wemap-sdk-ios-widgets-distribution/releases/tag/0.2.0), from 0.1.0

## [2026.10.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/2026.10.0)

### Added

* Sample(Map): *Itinerary planner*, in UIKit and SwiftUI — plans a route with the map widgets' itinerary form,
  previews it, then navigates it

### Changed

* Sample(Map), Sample(Map+Positioning): every map screen shows the map widgets' levels rail, which also marks the
  level the user is on, in place of the samples' own

### Fixed

* Sample(Map+Positioning): *GPS* in the location source picker started no positioning at all
* Sample(Map+Positioning): the *Navigation* screen ignored the map and navigation options of the Settings screen

### Removed

* Sample(Positioning): an unused GeoJSON itinerary loader and its file
* Sample(Map): three unused image assets

### Dependencies

* [WemapSDKs 1.0.0-beta.1](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/1.0.0-beta.1), unchanged
* [Map widgets 0.1.0](https://github.com/wemap/wemap-sdk-ios-widgets-distribution/releases/tag/0.1.0), new

## [1.0.0-beta.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/1.0.0-beta.1)

SDK changes in this release: [WemapSDKs 1.0.0-beta.1](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/1.0.0-beta.1)

**1.0 is a breaking release.** Every sample in this repository is rewritten against the new API and is
the worked example for each change below. See [Upgrading to 1.0](README.md#upgrading-to-10).

### Breaking changes

* SDKs: static singletons replaced by per-instance sessions — `WemapCore.shared`, `WemapMap.shared` and
  `WemapMap.getMapData(mapID:token:)` are gone; every view and location source takes a `CoreSession` or
  `MapSession`, created by an `async throws` init and shared across a screen's map, AR view and location
  source
* SDKs: global mutable constants replaced by immutable configs — `CoreConstants`, `MapConstants`,
  `ARConstants` and `VPSARKitConstants` are gone; each sample builds a value-type config at creation time
* SDKs: every manager and location-source delegate replaced by an `AsyncStream` — `MapViewDelegate`,
  `GeoARViewDelegate` and `VPSARKitLocationSourceDelegate` are gone, and views report loading through
  `LoadPhase`
* SDKs: `Combine` is gone from the public API — every `AnyPublisher`-returning call is now `async` and/or
  `throws`
* SDKs: Swift 6 language mode — public types are `Sendable` and the view and manager surfaces are
  `@MainActor`, so a call from a non-isolated context no longer compiles implicitly
* SDKs: `Coordinate` is an immutable struct around `CLLocationCoordinate2D`, levels are a `Levels` value,
  and `Level` moved from the Core SDK to the Map SDK
* SDKs: map metadata is read from the session rather than from `MapData`
* GeoAR: no SceneKit type is part of the public API — `GeoARView` is a `UIView`, and `GeoARView.camera`,
  `GeoARView.geoScene`, `GeoARView.rootNode`, `GeoCamera`, `GeoEntity` and `GeoNode` are gone
* Core: a directions request the server rejects throws `DirectionsServiceError.requestFailed(code:reason:)`,
  and `noItinerariesFound` carries the reason the server reported
* Samples: minimum iOS 15.0, and Xcode 26.0 / Swift 6.2 to build

### Added

* Map/GeoAR: native SwiftUI support — the map and the AR view can be used directly from SwiftUI
* Sample(Map): new `Map in SwiftUI` sample — the map, its bindings and its events in one SwiftUI screen
* Core: `isVPSEnabled` reports whether VPS is available for a given map
* Map: `UserLocationManager.locationState` and `locationStates` report whether the position the map shows
  is still current
* Map/GeoAR: initial POI loading reports errors and times out instead of hanging
* SDKs: every public error type reports its message through `localizedDescription`
* SDKs: a string missing from one language falls back to English instead of showing its key

### Changed

* Sample(Map): the Custom credits sample customizes the size, border and position of the credits button
* Samples: every sample's description is rewritten, and the per-sample `Close` buttons are gone where the
  navigation bar already offers a way back

### Compatibility

* iOS 15.0 or newer
* Xcode 26.0 or newer
* Swift 6.2 or newer

## [0.29.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.29.3)

SDK changes in this release: [WemapSDKs 0.29.3](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.29.3)

### Fixed

* Map: after a level switch, the user location indicator now shows at once whether the user is on the displayed level, instead of up to a second later

### Compatibility

* Xcode 26.6
* Swift 6.3.3 (effective 5.10)

## [0.29.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.29.2)

SDK changes in this release: [WemapSDKs 0.29.2](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.29.2)

### Changed

* Map: CustomCredits sample customizes the size, border and position of the (i) button, and styles its own controls to match
* Samples: adopt the UIScene life cycle, required by apps built with the iOS 27 SDK

### Fixed

* Pos(VPS): crash during a VPS scan on iPhone 11 and iPhone SE (2nd generation) running iOS 27

### Compatibility

* Xcode 26.6
* Swift 6.3.3 (effective 5.10)

## [0.29.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.29.1)

SDK changes in this release: [WemapSDKs 0.29.1](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.29.1)

### Fixed

* Map: Map may center on 0,0 after multiple MapView instantiations
* Pos(VPS): occasional crash on conveyor with extrapolated positions

### Compatibility

* Xcode 26.5
* Swift 6.3.2 (effective 5.10)

## [0.29.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.29.0)

SDK changes in this release: [WemapSDKs 0.29.0](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.29.0)

### Added

* Map: allow overriding (i) button + add a new CustomCredits sample
* GeoAR: add ability to disable navigation arrows
* PosSDK(VPS): split inclination angle constant in two (background/foreground) for VPS scan

### Changed

* Map: make MapView class open to allow subclassing
* Pos(VPS): Foreground scan minimum inclination angle changed from 80 to 65 degrees by default

### Fixed

* Map(Offline): sometimes ItineraryManager.getItineraries won't emit value (no success, no failure)
* GeoAR: UI freeze on long itinerary generation
* Pos(VPS): VPS scan doesn't work when camera view was created in landscape

### Dependencies

* Map
  * MapLibre 6.25.0 -> 6.26.0

### Compatibility

* Xcode 26.5
* Swift 6.3.2 (effective 5.10)

## [0.28.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.28.2)

SDK changes in this release: [WemapSDKs 0.28.2](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.28.2)

### Fixed

* Pos(VPS): Conveyor detected multiple times in a row
* Core: map matching failed and recalculated itinerary
* Core: handle unknown Step.kind with generic instruction

### Dependencies

* Map
  * MapLibre 6.24.0 -> 6.25.0
  
### Compatibility

* Xcode 26.4.1
* Swift 6.3.1 (effective 5.10)

## [0.28.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.28.1)

SDK changes in this release: [WemapSDKs 0.28.1](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.28.1)

### Fixed

* Map(Offline): failure on packdata downloading
* Map: delegate forwarding doesn’t work for didChangeUserTrackingModeAnimated
* GeoAR: occasional data race on some phones

### Dependencies

* Map
  * MapLibre 6.23.0 -> 6.24.0

### Compatibility

* Xcode 26.4.1
* Swift 6.3.1 (effective 5.10)

## [0.28.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.28.0)

SDK changes in this release: [WemapSDKs 0.28.0](https://github.com/wemap/wemap-sdk-ios-distribution/releases/tag/0.28.0)

### Breaking changes

* SDKs: due to RxSwift -> Combine migration all the RxSwift types were replaced by Combine alternatives
* Pos(VPS)
  * Removed deprecated `VPSARKitLocationSource.checkVPSAvailability`. Use `VPSARKitLocationSource.isVPSAvailable` instead.

### Added

* SDKs: Add support for SPM
* Core: Return POI.externalData as generic data

### Changed

* All: replace RxSwift by Combine

### Fixed

* SDKs: show/hide POIs works unstable
* Core(Offline): very long execution of sortPOIs by time or distance method

### Removed

* SDKs: remove Alamofire
* Map: remove Zip dependency
* SDKs: remove PositioningSDK(Polestar)

### Dependencies

* Core
  * Removed Alamofire
  * Removed RxSwift
  * Removed RxCocoa
  * Removed RxRelay
* Map
  * Removed Zip
* Removed Pos(Polestar)
  * Removed NAOSDKFramework

### Compatibility

* Xcode 26.3
* Swift 6.2.4 (effective 5.10)

## [0.27.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.27.1)

### Fixed

* Map(Offline): failure on packdata downloading
* GeoAR: occasional data race on some phones

### Dependencies

* Core
  * Alamofire 5.11.1 -> 5.11.2

### Compatibility

* Xcode 26.2
* Swift 6.2.3 (effective 5.10)

## [0.27.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.27.0)

### Breaking changes

* Pos(VPS)
  * Added background scan to improve general system stability. For more info please check our [VPS best practices guide][vps-best-practices]
* Core
  * Removed `Step.Extras` struct.
  * Removed `LevelChange` struct. All related properties are now available in `Step` struct.
  * Removed `LevelChangeType` enum. Use `Step.Kind` instead.
  * `Direction` enum replaced by `Step.Direction`.
  * `ItinerarySearchOptions` struct replaced by `ItinerarySearchRules`. So `searchOptions` parameter replaced everywhere to `searchRules` accordingly.
* Map
  * Removed `OutOfActiveLevelStyle` struct. Now you can only specify opacity of the user indicator when user is not on the active level by `UserLocationViewStyles.outOfActiveLevelOpacity`.
  * Removed `UserLocationView` protocol.
  * Removed `UserLocationViewState` class.
  * Removed `UserLocationState` enum.
  * `UserLocationViewStyle` class replaced by `UserLocationViewStyles`.
  * `UserLocationManager`
    * `var userLocationViewStyle: UserLocationViewStyle` changed to `var userLocationViewStyles: UserLocationViewStyles`.
    * Removed `var userLocationView: UserLocationView?`. Use `UserLocationManager.userLocationViewStyles` instead.
  * `WemapMap.loadLocalMapData(fromZip zip: URL)` moved to `PackdataManaging.loadMapData(fromZip zip: URL)`.

### Added

* Core: add AND and OR logic for filter by tags
* Map: ability to download and check for available updates of offline packdata
* Core: add support for custom rules for itineraries
* Core: expose `extraMedias` of POI
* Map: add support for stale state and accuracy ring of user location indicator
* Pos(VPS): Add support for Conveying in elevators
* SampleApp(Map+Pos[VPS]): add haptic feedback on successful scan (success) and on positioning lost (error), also add it on background scan success when state is degraded
* Pos(VPS): expose raw camera tracking state from ARKit
* Pos(VPS): Force a re-scan if user moves away itinerary
* Pos(VPS): add background scan to improve general system stability. Please check our [VPS best practices guide][vps-best-practices].
  Background scan will be started based on different conditions like:
  * distance traveled
  * time passed since last successful VPS scan
  * quality of relative positioning

### Changed

* Map: allow heading indicator not only for followWithHeading mode

### Fixed

* Map: crash on access magneticHeading of CLHeading
* Map: Itinerary recalculation infinite loop
* Map: The showPOIs method is not functioning properly
* Map: changing `showsUserHeadingIndicator` and `showsUserLocation` is not taken into account by user location indicator
* Pos(VPS): blue dot don't turn gray on notPositioning

### Dependencies

* Core
  * Alamofire 5.10.2 -> 5.11.1
* Map
  * MapLibre 6.19.3 -> 6.23.0

### Compatibility

* Xcode 26.2
* Swift 6.2.3 (effective 5.10)

## [0.26.4](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.26.4)

### Added

* Map: add ability to specify direction along with edgePadding for setCenter

### Compatibility

* Xcode 26.2
* Swift 6.2.3 (effective 5.10)

## [0.26.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.26.3)

### Added

* SampleApp(Map+Pos[VPS]): add an example of slowConnectionDetected error
* Pos(VPS): allow to change slowConnectionDetected time interval

### Compatibility

* Xcode 26.1.1
* Swift 6.2.1 (effective 5.10)

## [0.26.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.26.0)

### Breaking changes

* All: this version is not backward compatibile with previous Xcode and Swift versions
* SDKs: minimum iOS deployment target increased from 12.0 to 13.0
* Pos(Polestar): pod name changed from `WemapPositioningSDKPolestar` to `WemapPositioningSDK/Polestar`

### Added

* Pos(Polestar): add arm64 simulator support

### Changed

* All: migrate to Xcode 26
* Pos(Polestar): make polestar sdk dynamic

### Fixed

* Pos(VPS): fix some ArKit orientation/position jumps after session start and in difficult conditions
* Samples(VPS): attempt to load the map without VPS will crash the app

### Removed

* support for iOS 12

### Dependencies

* Map
  * MapLibre 6.18.1 -> 6.19.3
* Pos(Polestar)
  * Removed NAOSDK 4.12.1
  * Added NAOSDKFramework 4.12.0

### Compatibility

* Xcode 26.0.1
* Swift 6.2 (effective 5.10)

## [0.25.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.25.1)

### Breaking changes

* SDKs: minimum iOS deployment target increased from 12.0 to 13.0
* Pos(Polestar): pod name changed from `WemapPositioningSDKPolestar` to `WemapPositioningSDK/Polestar`

### Added

* Pos(Polestar): add arm64 simulator support

### Changed

* Pos(Polestar): make polestar sdk dynamic

### Fixed

* Pos(VPS): fix some ArKit orientation/position jumps after session start and in difficult conditions
* Samples(VPS): attempt to load the map without VPS will crash the app

### Removed

* support for iOS 12

### Dependencies

* Map
  * MapLibre 6.18.1 -> 6.19.3
* Pos(Polestar)
  * Removed NAOSDK 4.12.1
  * Added NAOSDKFramework 4.12.0

### Compatibility

* Xcode 16.4
* Swift 6.1.2 (effective 5.10)

## [0.25.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.25.0)

### Added

* GeoAR: add functionality for dynamically adding/removing PoIs

### Compatibility

* Xcode 16.4
* Swift 6.1.2 (effective 5.10)

## [0.24.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.24.2)

### Behavioral changes

* Pos(VPS): all `LocationSourceDelegate` methods as well as `VPSARKitLocationSourceDelegate` are now executed on a dedicated queue. On main queue if `delegateQueue` is not specified.

### Added

* Pos(VPS): add ability to specify dispatch queue for location source delegate updates and vps delegate updates

### Changed

* Pos(VPS): rework VPS system threading
  * this limits random divergencies and drift of VPS relative positioning

### Compatibility

* Xcode 16.4
* Swift 6.1.2 (effective 5.10)

## [0.24.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.24.1)

### Fixed

* Pos(VPS): fix wrong orientation after VPS scan

### Dependencies

* Map
  * MapLibre 6.18.0 -> 6.18.1
* Polestar
  * NAOSDK 4.12.0 -> 4.12.1

### Compatibility

* Xcode 16.4
* Swift 6.1.2 (effective 5.10)

## [0.24.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.24.0)

### Added

* Samples(Pos+AR): add sample application to demo PosSDK + GeoAR
* Pos(GPS): add GPS Location Source library
* GeoAR: add GeoAR library

### Dependencies

* Map
  * MapLibre 6.13.0 -> 6.18.0

### Compatibility

* Xcode 16.4
* Swift 6.1.2 (effective 5.10)

## [0.23.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.23.0)

### Added

* SDKs: logging the use of public API. Enabled by default. To disable `Logger.level = .debug`
* PosSDK(VPS): Position extrapolation when conveyor is detected
* Samples(Map): Create a Level switcher view
* MapSDK: expose drawn itineraries of ItineraryManager
* Samples: new full-featured Map+Pos(VPS) sample app

### Changed

* MapSDK: various resource usage optimizations
* PosSDK(VPS): improve quality of VPS recognition and resource usage
* MapSDK: change default color of itinerary and user location (`#2F7DE1`)

### Fixed

* MapSDK: GPS permission is requested even if VPS LS is used
* MapSDK: limit infinite navigation recalculation issue

### Removed

* support for Xcode 15.x versions due to [SDK minimum requirements](https://developer.apple.com/news/upcoming-requirements/?id=02212025a)

### Compatibility

* Xcode 16.3
* Swift 6.1 (effective 5.10)

## [0.22.4](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.22.4)

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.22.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.22.3)

### Fixed

* PosSDK(VPS): fix unnecessary request for rescan on exit from conveyor

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.22.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.22.2)

### Changed

* MapExample: rework Points of Interest sample

### Fixed

* MapSDK: blue dot is blocked when .followWithHeading is used
* MapSDK: filtered or hidden POIs are still clickable
* MapSDK: showAllPOIs method is not working as expected
* MapSDK: crash on unselect many POIs at the same time

### Dependencies

* Map
  * MapLibre 6.12.3 -> 6.13.0
* Polestar
  * NAOSDK 4.11.18 -> 4.12.0

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.22.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.22.0)

### Added

* CoreSDK: Enhance offline graph calculation with more considerations
  * Added new option [`ItinerarySearchOption.isWheelchair`][4]

### Dependencies

* Map
  * MapLibre 6.12.1 -> 6.12.3

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.21.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.21.0)

### Added

* SDKs: any LocationSource can project user coordinate on the graph or itinerary
* PosSDK(VPS): Add ability to set itinerary from outside of SDK to VPSLocationSource
* MapSDK: accept already drawn itinerary as a new navigation

### Fixed

* PosSDK(VPS): level is changed few times in a row when scanned image from another level

### Deprecated

* CoreSDK
  * `SimulatorLocationSource.init(options: SimulationOptions)` is replaced by `SimulatorLocationSource.init(mapData: MapData, options: SimulationOptions)`. If you continue to use deprecated method, user location projection on the graph will not work.
* PosSDK(VPS)
  * `VPSARKitLocationSource.init(serviceURL: String)` is replaced by `VPSARKitLocationSource.init?(mapData: MapData)`. If you continue to use deprecated method, user location projection on the graph will not work.
  * `VPSARKitLocationSourceDelegate.locationSource(_ locationSource: VPSARKitLocationSource, didFailWithError error: VPSARKitLocationSourceError)` will be removed. VPS Location Source errors are now forwarded to `LocationSourceDelegate.locationSource(_:didFailWithError:)` if VPS is used on its own, or to `UserLocationManagerDelegate.locationSource(_:didFailWithError:)` when used with the MapSDK.
* PosSDK(Polestar)
  * `PolestarLocationSource.init(apiKey: String)` is replaced by `PolestarLocationSource.init(mapData: MapData, apiKey: String)`. If you continue to use deprecated method, user location projection on the graph will not work.

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.20.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.20.3)

### Fixed

* PosSDK(VPS): fix unnecessary request for rescan on exit from conveyor

### Dependencies

* Map
  * MapLibre 6.12.1 -> 6.12.3
* Polestar
  * NAOSDK 4.11.18 -> 4.12.0

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.20.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.20.2)

### Changed

* PosSDK(VPS): send images in color by default for VPS

### Fixed

* MapSDK: sometimes level switches too early
* MapSDK: crash on attempt to add the same itinerary twice (as navigation and as itinerary)

### Dependencies

* Core
  * RxSwift 6.8.0 -> 6.9.0
* Map
  * MapLibre 6.11.0 -> 6.12.1

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.20.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.20.1)

### Fixed

* CoreSDK: arrived callback is triggered even if user is on another level

### Deprecated

* CoreSDK
  * `WemapCore.setEnvironment(_ environment: Environment) -> Bool` will be changed to `WemapCore.setEnvironment(_ environment: Environment)`
  * `WemapCore.setItinerariesEnvironment(_ environment: Environment) -> Bool` will be changed to `WemapCore.setItinerariesEnvironment(_ environment: Environment)`

### Dependencies

* Map
  * MapLibre 6.10.0 -> 6.11.0

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.20.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.20.0)

### Added

* PosSDK(VPS): ability to check distance to VPS coverage
  * [`VPSARKitLocationSource.distanceToVPSCoverage(from coordinate: Coordinate) -> Single<CLLocationDistance>`][0]
* CoreSDK: ability to project user position on the graph
  * Disabled by default. To enable use [`CoreConstants.userLocationProjectionOnGraphEnabled = true`][1], before `MapView` instance creation.

### Deprecated

* PosSDK(VPS)
  * [`VPSARKitLocationSource.checkVPSAvailability(at coordinate2D: CLLocationCoordinate2D)`][2] changed to [`VPSARKitLocationSource.isVPSAvailable(at coordinate: Coordinate)`][3]

### Dependencies

* Core
  * Turf 3.1.0 -> 4.0.0
* Map
  * MapLibre 6.9.0 -> 6.10.0

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.19.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.19.2)

### Added

* Examples: add new sample app to demonstrate VPS LS without Map

### Fixed

* PosSDK(VPS): crash on destroying VPS LS during tracking degradation
* CoreSDK: crash on BE response with no itineraries

### Removed

* CoreSDK: unused `ItineraryError` class

### Dependencies

* Polestar
  * NAOSDK 4.11.17.2 -> 4.11.18

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.19.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.19.1)

### Added

* CoreSDK: add availability to specify the language for navigation instructions
* CoreSDK: add navigation instruction translations to Dutch, German, Portuguese and Russian

### Changed

* SDKs: improve logger and add category, subsystem and type

### Dependencies

* Map
  * MapLibre 6.8.1 -> 6.9.0

### Compatibility

* Xcode 16.2
* Swift 6 (effective 5.10)

## [0.19.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.19.0)

### Breaking changes

* CoreSDK
  * Removed `NavigationOptions.StopOptions` struct
    * `NavigationOptions.StopOptions.stopWhenArrivedAtDestination: Bool` moved to `NavigationOptions.stopWhenArrivedAtDestination: Bool`
    * `NavigationOptions.StopOptions.stopDistanceThreshold: CLLocationDistance` moved to `NavigationOptions.arrivedDistanceThreshold: CLLocationDistance`
  * `NavigationOptions.init(stopNavigationOptions: StopOptions, userPositionThreshold: CLLocationDistance, navigationRecalculationTimeInterval: TimeInterval)` changed to `NavigationOptions.init(stopWhenArrivedAtDestination: Bool, arrivedDistanceThreshold: CLLocationDistance, userPositionThreshold: CLLocationDistance, navigationRecalculationTimeInterval: TimeInterval)`

### Added

* CoreSDK: remaining/traveled distance is calculated according to the user's projection constant

### Changed

* PosSDK(VPS): Use jpg images for VPS by default
* PosSDK(VPS): minInclinationAngle default is 65 degrees

### Dependencies

* Core
  * Alamofire 5.10.1 -> 5.10.2

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.18.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.18.2)

### Fixed

* MapSDK: some styles don't load (caused by MapLibre 6.8.0)
* PosSDK(VPS): crash on start VPS on simulator

### Dependencies

* Map
  * MapLibre 6.8.0 -> 6.8.1
* Polestar
  * NAOSDK 4.11.17 -> 4.11.17.2

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.18.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.18.1)

### Fixed

* CoreSDK: handle level change type - incline plane

### Dependencies

* Map
  * MapLibre 6.7.1 -> 6.8.0

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.18.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.18.0)

### Breaking changes

* MapSDK
  * Now by default it is possible to select only one POI at a time. To enable multiple POIs selection, you have to change `selectionMode` to `.multiple` in `PointOfInterestManager`.
  * `WemapMapViewDelegate` renamed to `MapViewDelegate`:
    * `func map(_ map: MapView, didTouchAtPoint point: CGPoint)` renamed to `func mapView(_ mapView: MapView, didTouchAtPoint point: CGPoint)`
  * `BuildingManagerDelegate` changed:
    * `func map(_ map: MapView, didChangeLevel level: Level, ofBuilding building: Building)` changed to `func buildingManager(_ manager: BuildingManager, didChangeLevel level: Level, ofBuilding building: Building)`
    * `func map(_ map: MapView, didFocusBuilding building: Building?)` changed to `func buildingManager(_ manager: BuildingManager, didFocusBuilding building: Building?)`
  * `MapConstants` properties moved to `CoreConstants`:
    * `itineraryRecalculationEnabled`
    * `userLocationProjectionOnItineraryEnabled`
  * `MapView` changed:
    * `let pointOfInterestManager` changed type from `PointOfInterestManager` to `MapPointOfInterestManaging`
    * `let navigationManager` changed type from `NavigationManager` to `MapNavigationManaging`
      * `isSelectionEnabled` changed to `isUserSelectionEnabled`. Also changed its logic. Previously this property was used to disable all ways to selecting POIs - programmatically and by user clicking on POI on the map.
        Now this property applies only to user actions - if `isUserSelectionEnabled = false` - user will not be able to select POI, but POI can still be selected programmatically.
      * `func startNavigation(origin: Coordinate?, destination: Coordinate, travelMode: TravelMode, options: NavigationOptions, searchOptions: ItinerarySearchOptions, timeout: DispatchTimeInterval) -> Single<Itinerary>` changed to `func startNavigation(origin: Coordinate?, destination: Coordinate, travelMode: TravelMode, options: NavigationOptions, searchOptions: ItinerarySearchOptions, timeout: DispatchTimeInterval) -> Single<Navigation>`
      * `func startNavigation(_ itinerary: Itinerary, options: NavigationOptions, searchOptions: ItinerarySearchOptions) -> Single<Itinerary>` changed to `func startNavigation(_ itinerary: Itinerary, options: NavigationOptions, searchOptions: ItinerarySearchOptions) -> Single<Navigation>`
      * `func stopNavigation() -> Result<Itinerary, NavigationError>` changed to `func stopNavigation() -> Result<Navigation, Error>`
  * Removed `BuildingData`
  * Moved from `WemapMapSDK` to `WemapCoreSDK`:
    * `Category`
    * `Tag`
    * `UseTags`
    * `SimulatorLocationSource`
    * `SimulationOptions`
    * `Extras` moved to `MapData.Extras`
    * `PointOfInterestManager` class changed to protocol `PointOfInterestManaging`
    * `PointOfInterestManagerDelegate`
    * `PointOfInterestWithInfo.info: ItineraryInfo` changed to `PointOfInterestWithInfo.info: ItineraryInfo?`
    * `MapData`
      * `let bounds: MLNCoordinateBounds` changed to `let bounds: BoundingBox`
      * `let maxBounds: MLNCoordinateBounds?` changed to `let maxBounds: BoundingBox?`
    * `NavigationManager` class changed to protocol `NavigationManaging`
      * `var updateTimeInterval: DispatchTimeInterval` renamed to `var infoUpdatesTimeInterval: DispatchTimeInterval`
    * `NavigationManagerDelegate`
      * `func navigationManager(_ manager: NavigationManager, didStartNavigation itinerary: Itinerary)` changed to `func navigationManager(_ manager: NavigationManager, didStartNavigation navigation: Navigation)`
      * `func navigationManager(_ manager: NavigationManager, didStopNavigation itinerary: Itinerary)` changed to `func navigationManager(_ manager: NavigationManager, didStopNavigation navigation: Navigation)`
      * `func navigationManager(_ manager: NavigationManager, didArriveAtDestination itinerary: Itinerary)` changed to `func navigationManager(_ manager: NavigationManager, didArriveAtDestination navigation: Navigation)`
      * `func navigationManager(_ manager: NavigationManager, didFailWithError error: NavigationError)` changed to `func navigationManager(_ manager: NavigationManager, didFailWithError error: Error)`
      * `func navigationManager(_ manager: NavigationManager, didRecalculateItinerary itinerary: Itinerary)` changed to `func navigationManager(_ manager: NavigationManager, didRecalculateNavigation navigation: Navigation)`
    * `NavigationError`
      * Removed `failedToAddItineraryToMap`
      * `failedToRemoveItineraryFromMap` renamed to `failedToRemoveNavigation`
    * `NavigationOptions`
      * `let userTrackingMode: MLNUserTrackingMode?` removed. You can use `map.userTrackingMode` instead
      * `let itineraryOptions: ItineraryOptions` removed. Now it should be provided as independent parameter to `MapNavigationManaging.startNavigation()`
* CoreSDK
  * `ItineraryService` class changed to protocol `ItineraryServicing`. Now you can't create it yourself, but you can request it through `ServiceFactory.getItineraryService()`
  * `PointOfInterestService` class changed to protocol `PointOfInterestServicing`. Now you can't create it yourself, but you can request it through `ServiceFactory.getPointOfInterestService()`
  * `PointOfInterest`
    * `let imageUrl: String` renamed to `let imageURL: String`
  * `LocationSourceDelegate`
    * `func locationSource(_ locationSource: any LocationSource, didUpdateLocation coordinate: Coordinate)` renamed to `func locationSource(_ locationSource: any LocationSource, didUpdateCoordinate coordinate: Coordinate)`
* PosSDK(VPS)
  * `VPSARKitLocationSource` changed:
    * `ScanReason` renamed to `NotPositioningReason`
    * `State` cases changed accordingly:
      * `scanRequired(reason: ScanReason)` renamed to `notPositioning(reason: NotPositioningReason)`
      * `limited(reason: ARCamera.TrackingState.Reason)` changed to `degradedPositioning(reason: DegradedPositioningReason)`
        * `limited(reason: ARCamera.TrackingState.Reason)` moved to `DegradedPositioningReason.session(reason: ARCamera.TrackingState.Reason)`
      * `normal` renamed to `accuratePositioning`
      * Removed `noTracking`
  * Removed `VPSServiceError`
  
### Added

* PosSDK(VPS): Enhancement of lifecycle
* MapSDK: Make PoIs loaded before returning Map
* CoreSDK: add single PoI selection mode and it is used by default (instead of multiple PoIs selection)
* MapSDK: throw an error if BuildingData is corrupted
* MapSDK: Make the camera zoom when user tracking mode is changed to follow/tracking
* MapSDK: Set userTrackingMode to None when BuildingManager.setLevel is called
* PosSDK(VPS): Trigger the reason of rescan necessary. Ex.: because of conveying detected
* MapSDK: add map view callback mapViewLoaded

### Changed

* PosSDK(VPS): rename VPS states

### Fixed

* CoreSDK: handle sorting by graph distance/duration error in BE response
* CoreSDK: memory issue on resource deallocation
* MapSDK: initial coordinate bounds are too small
* Sample Map+Positioning(VPS): user position is not updated after closing scanning view
    > Starting iOS 18, there is a bug where ARSession is automatically stopped by ARView when the view is dismissed/hidden.
     Because of this, the positioning process stops after a few seconds.
     If you are using ARView, we suggest a [workaround in our sample application](./Examples/Map+Positioning/Sources/ViewControllers/CameraViewController.swift)

### Dependencies

* Core
  * Turf 2.8.0 -> 3.1.0
  * RxSwift 6.7.1 -> 6.8.0
  * Alamofire 5.9.1 -> 5.10.1
* Map
  * MapLibre 6.5.2 -> 6.7.1
* Polestar
  * NAOSDK 4.11.16 -> 4.11.17

### Compatibility

* Xcode 16.0
* Swift 6 (effective 5.10)

## [0.17.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.17.0)

### Breaking changes

* `LocationSource`
  * `var isAvailable: Bool` changed to `static var isAvailable: Bool`

### Added

* PosSDK: Add static "isAvailable" method to LocationSource

### Fixed

* MapSDK: Some navigation instructions have a "null" suffix
* MapSDK: Multi-level itinerary segments are shown for all levels
* PosSDK(VPS): VPS session is not reset when the application returns from background
* PosSDK(VPS): Switch to SCAN_REQUIRED state when user is static in an elevator or escalator in navigation mode

### Dependencies

* Map
  * MapLibre 6.4.2 -> 6.5.2
* Polestar
  * NAOSDK 4.11.15.2 -> 4.11.16

### Compatibility

* Xcode 15.4
* Swift 5.10

## [0.16.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.16.1)

### Fixed

* MapSDK: buildings that are not related to the current map have been loaded

### Compatibility

* Xcode 15.4
* Swift 5.10

## [0.16.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.16.0)

### Breaking changes

* `NavigationInstructions` struct has been moved from `WemapMapSDK` to `WemapCoreSDK`
* `Direction` enum has been moved from `WemapMapSDK` to `WemapCoreSDK`
* `Step.getNavigationInstructions` has been moved from `WemapMapSDK` to `WemapCoreSDK`

### Added

* CoreSDK: expose mediaUrl, mediaType of POI

### Changed

* CoreSDK: move Step.getNavigationInstructions to CoreSDK

### Compatibility

* Xcode 15.4
* Swift 5.10

## [0.15.9](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.9)

### Fixed

* CoreSDK: sortPOIsByGraphDistance/Duration doesn't work in some cases

### Dependencies

* Polestar
  * NAOSDK 4.11.17.2 -> 4.11.18

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.15.8](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.8)

### Added

* CoreSDK: navigation instruction translations to Dutch, German, Portuguese and Russian

### Dependencies

* Polestar
  * NAOSDK 4.11.17 -> 4.11.17.2

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.15.7](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.7)

### Fixed

* CoreSDK: handle level change type - incline plane

### Compatibility

* Xcode 16.1
* Swift 6 (effective 5.10)

## [0.15.6](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.6)

### Fixed

* MapSDK: occasional crash on start navigation on iOS 15 with languages other than English
* MapSDK: Some navigation instructions have a "null" suffix

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.5](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.5)

### Fixed

* PosSDK(VPS): VPS session is not reset when the application returns from background

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.4](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.4)

### Fixed

* PosSDK(VPS): Switch to SCAN_REQUIRED state when user is static in an elevator or escalator in navigation mode
* PosSDK(VPS): Change VPS request timeout to 20s

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.3)

### Fixed

* MapSDK: buildings that are not related to the current map have been loaded

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.2)

### Fixed

* MapSDK: POI markers are hidden below a certain zoom level
* PosSDK(VPS): accept VPS endpoint with and without '/' at the end

### Dependencies

* MapLibre 6.4.1 -> 6.4.2

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.1)

### Fixed

* PosSDK: PS: enable the use for simulator

### Dependencies

* MapLibre 6.4.0 -> 6.4.1
* RxBlocking 6.7.0 -> 6.7.1
* RxCocoa 6.7.0 -> 6.7.1
* RxRelay 6.7.0 -> 6.7.1
* RxSwift 6.7.0 -> 6.7.1

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.15.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.15.0)

### Breaking changes

* `LevelChange.direction: String` has been changed to `LevelChange.direction: Incline`
* `Step` has been changed:
  * `let isGate: Bool` has been moved to `extras.isGate`
  * `let subwayEntranceName: String?` has been moved to `extras.subwayEntranceName`
* `Leg` has been changed:
  * `let start: Coordinate` has been changed to `let start: Destination`
  * `let end: Coordinate` has been changed to `let end: Destination`
* `ItinerariesParametersMultipleDestinations` has been renamed to `ItinerariesParametersMultiDestinations`
* `ItinerarySearchOptions` has been replaced everywhere from nullable parameter to parameter with a default value

### Added

* PosSDK(VPS): add checkVpsAvailability() method
* MapSDK: offline maps support

### Fixed

* PosSDK(VPS): wrong level detection if altitude < 0

### Dependencies

* MapLibre 6.2.0 -> 6.4.0
* RxSwift 6.6.0 -> 6.7.0

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.14.4](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.14.4)

### Fixed

* CoreSDK: handle sorting by graph distance/duration error

## [0.14.3](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.14.3)

### Fixed

* PosSDK: Polestar LocationSource does not work

### Dependencies

* NAOSDK 4.11.14 -> 4.11.15

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.14.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.14.2)

### Fixed

* MapSDK: centerToPOI fails if POI doesn't have level or there is no building in focus

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.14.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.14.1)

### Fixed

* MapSDK: allow POIs that are not attached to the building to be shown on the map

### Compatibility

* Xcode 15.3
* Swift 5.10

## [0.14.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.14.0)

### Breaking changes

* `NavigationInfo` and `NavigationInfoHandler` have been moved from `WemapMapSDK` to `WemapCoreSDK`

### Added

* CoreSDK: add optional mapId parameter to ItineraryParameters

### Changed

* CoreSDK: Make NavigationInfoHandler usable without MapSDK

### Dependencies

* MapLibre 6.1.1 -> 6.2.0
* Alamofire 5.8.1 -> 5.9.0

### Compatibility

* Xcode 15.2
* Swift 5.9

## [0.13.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.13.0)

### Breaking changes

* Due to migration from MapLibre 5.13.0 to [6.1.1](https://github.com/maplibre/maplibre-native/releases/tag/ios-v6.0.0) additional changes needed:
  * Changed the prefix of files, classes, methods, variables and everything from `MGL` to `MLN`. If you are using NSKeyedArchiver or similar mechanishm to save the state, the app may crash after this change when trying to unarchive the state using old names of the classes. You need to clean the saved state of the app and save it using new classes.
  * The Swift package needs to be imported with `import MapLibre` instead of `import Mapbox`.
* removed support for iOS 11
* `VPSARKitLocationSource.State.limited(reason: VPSARKitLocationSource.State.Reason)` has been changed to `VPSARKitLocationSource.State.limited(reason: ARCamera.TrackingState.Reason)`:
  * `VPSARKitLocationSource.State.Reason.correction` has been removed
* `WemapMapViewDelegate.map(_: MapView, didTouchFeature feature: MGLFeature)` and `WemapMapViewDelegate.map(_ map: MapView, didTouchPointOfInterest poi: PointOfInterest)` delegate methods have been removed.
Use `PointOfInterestManagerDelegate.pointOfInterestManager(_: PointOfInterestManager, didTouchPointOfInterest poi: PointOfInterest)` or `PointOfInterestManagerDelegate.pointOfInterestManager(_: PointOfInterestManager, didSelectPointOfInterest poi: PointOfInterest)` instead.
* `WemapMap.setEnvironment(_: Environment)` has been moved to `WemapCore.setEnvironment(_: Environment)`
* `Itinerary` has been changed:
  * `let from: Coordinate` has been renamed to `let origin: Coordinate`
  * `let to: Coordinate` has been renamed to `let destination: Coordinate`
  * `let mode: TravelMode` has been renamed to `let transitMode: TravelMode`
* `Leg` has been changed:
  * `let from: Coordinate` has been renamed to `let start: Coordinate`
  * `let to: Coordinate` has been renamed to `let end: Coordinate`
  * `let mode: TravelMode` has been renamed to `let transitMode: TravelMode`
* `TravelMode.bike` has been changed to `TravelMode.bike(preference: TravelMode.Preference)`
* `ItineraryParameters.init(from: Coordinate, to: Coordinate, mode: TravelMode, options: ItinerarySearchOptions)` has been changed to `ItineraryParameters.init(origin: Coordinate, destination: Coordinate, travelMode: TravelMode, searchOptions: ItinerarySearchOptions?)`
* `ItineraryParametersMultipleDestinations` has been renamed to `ItinerariesParametersMultipleDestinations`:
  * `init(origin: Coordinate, pointsOfInterest: [PointOfInterest], mapId: Int, mode: TravelMode, options: ItinerarySearchOptions)` has been changed to `init(origin: Coordinate, pointsOfInterest: [PointOfInterest], mapId: Int, travelMode: TravelMode, searchOptions: ItinerarySearchOptions?)`
  * `init(origin: Coordinate, coordinates: [Coordinate], mapId: Int?, mode: TravelMode, options: ItinerarySearchOptions)` has been changed to `init(origin: Coordinate, coordinates: [Coordinate], mapId: Int?, travelMode: TravelMode, searchOptions: ItinerarySearchOptions?)`
* `ItinerarySearchOptions` has been changed:
  * `let useStairs: Bool` has been replaced by `let avoidStairs: Bool`
  * `let useEscalators: Bool` has been replaced by `let avoidEscalators: Bool`
  * `let useElevators: Bool` has been replaced by `let avoidElevators: Bool`
* `ItinerariesResponse` has been changed:
  * `let from: Coordinate` has been removed
  * `let to: Coordinate` has been removed
  * `let error: String?` has been replaced by `let status: Status`
* `ItineraryManager` has been changed:
  * `getItineraries(from: Coordinate, to: Coordinate, searchOptions: ItinerarySearchOptions)` has been changed to `getItineraries(origin: Coordinate, destination: Coordinate, travelMode: TravelMode, searchOptions: ItinerarySearchOptions?)`
* `NavigationManager` has been changed:
  * `startNavigation(from: Coordinate, to: Coordinate, timeout: DispatchTimeInterval, options: NavigationOptions, itinerarySearchOptions: ItinerarySearchOptions)` has been changed to `startNavigation(origin: Coordinate?, destination: Coordinate, travelMode: TravelMode, options: NavigationOptions, searchOptions: ItinerarySearchOptions?, timeout: DispatchTimeInterval)`
  * `startNavigation(_: Itinerary, options: NavigationOptions, itinerarySearchOptions: ItinerarySearchOptions)` has been changed to  `startNavigation(_: Itinerary, options: NavigationOptions, searchOptions: ItinerarySearchOptions?)`

### Added

* CoreSDK: Add fastest, safest, tourism preferences for bike travel mode
* MapSDK: expose pitch from MapData, take into account the initial value
* MapSDK: expose bearing from MapData, take into account the initial value

### Changed

* CoreSDK: migrate to Itineraries API v2
* MapSDK: migrate to MapLibre 6.0.0
* MapSDK: replace didTouchFeature by didTouchPointOfInterest

### Fixed

* MapSDK: some POIs are selected and immediately unselected
* MapSDK: MapView is not deallocated on view dismissal

### Dependencies

* Itineraries API v1 -> v2
* MapLibre 5.13.0 -> 6.1.1
* NAOSwiftProvider 1.2.2 -> 1.3.0

## [0.12.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.12.0)

### Breaking changes

* `WemapMap.userLocationManager.userLocationAnnotationViewStyle` has been renamed to `WemapMap.userLocationManager.userLocationViewStyle`
* `UserLocationAnnotationViewStyle` has been renamed to `UserLocationViewStyle`. Also its properties have been renamed accordingly:
  * `puckFillColor` has been renamed to `foregroundTintColor`
  * `puckBorderColor` has been renamed to `backgroundTintColor`
  * `puckArrowFillColor` has been renamed to `headingTintColor`
* `OutOfActiveLevelStyle` properties have been renamed accordingly:
  * `puckFillColor` has been renamed to `foregroundTintColor`
  * `puckArrowFillColor` has been renamed to `headingTintColor`
* `PointOfInterest` has been changed:
  * `coordinate2D` has been moved to `coordinate.coordinate2D`
  * `levelID` has been moved to `coordinate.levels`

### Added

* MapSDK/CoreSDK: Let the possibility to sort PoIs by travel time/distance from UserPosition in a "batch" version
* MapSDK: Add remaining distance to the step to NavigationInfo
* MapSDK: PointOfInterest should have a field "Coordinate" to avoid manual transformation later (i.e. nav to a POI)
* MapSDK: Let the possibility to the developer to disable/enable PoI selection
* MapSDK: Add the possibility to change the user location icon dynamically
* MapSDK: ability to change color of outdoor part of itinerary

### Changed

* MapSDK: make NavigationInstructions attributes public

### Fixed

* MapSDK: navigation details steps order is wrong
* MapSDK: filterByTag method do the opposite of the desired effect
* MapSDK: building's active level is reset when viewport has significantly changed even if the building is still in focus
* MapSDK: outdoor part of itinerary is visible only when selected level 0
* MapSDK: blue dot greyed outdoor when camera is following the user

### Dependencies

* Turf 2.7.0 -> 2.8.0
* NAOSDK 4.11.13.1 -> 4.11.14

## [0.11.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.11.0)

### Breaking changes

* `LocationSourceSimulator` has been renamed to `SimulatorLocationSource`
* `NavigationDelegate` has been renamed to `NavigationManagerDelegate`
* `WemapMap.getStyleURL(withMapID:token:)` has been renamed to `WemapMap.getMapData(mapID:token:)`
* `PolestarLocationSource` has been moved to `WemapPositioningSDKPolestar` framework
* `VPSARKit*` classes have been moved from `WemapPositioningSDK` to `WemapPositioningSDKVPSARKit` framework

### Added

* MapSDK: Add NavigationManager.hasActiveNavigation
* MapSDK: have a method to startNavigation with itineraries as parameter
* PosSDK: Add "isAvailable" method to LocationSource
* MapSDK: add possibility to center a POI with optional padding

### Changed

* MapSDK: Refactor (i) button popup

### Fixed

* PosSDK: "Scan Required" state of VPSARKit location source is never reached
* PosSDK: VPS orientation is wrong

## [0.10.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.10.0)

### Added

* Map+PositioningExample: add an example app to demonstrate VPS functionality
* MapSDK: Create filter by tags
* MapSDK: Extend MapData with Extras

### Fixed

* MapSDK: fix automatic level change when CameraMode is not tracking
* MapSDK: automatic level switch on user movements freezes/lags the app

### Dependencies

* Alamofire 5.8.0 -> 5.8.1

## [0.9.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.9.0)

### Added

* MapSDK: add helper method to translate step data into textual instructions
* CoreSDK: add itinerary search options for backend
* MapSDK: add onMapClick event
* MapSDK: create a default GPS (fused) LocationSource

### Changed

* MapSDK: revert back didTouchFeature delegate method

### Fixed

* CoreSDK: fix Coordinate decoding/encoding
* MapSDK: onMapClick called twice
* MapSDK: outdoors, the user's location annotation is displayed in gray
* MapSDK: user position is not projected on stairs

### Deprecated

* MapSDK: `map(_: MapView, didTouchFeature feature: MGLFeature)` delegate method has been deprecated and will be removed soon. Use `PointOfInterestManagerDelegate.pointOfInterestManager(_: PointOfInterestManager, didSelectPointOfInterest poi: PointOfInterest)` instead.

### Dependencies

* Turf 2.6.1 -> 2.7.0
* Alamofire 5.7.1 -> 5.8.0
* RxSwift 6.5.0 -> 6.6.0

## [0.8.0](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.8.0)

### Breaking changes

* `IndoorLocationProvider` has been renamed to `LocationSource` and moved from `WemapMapSDK` to `WemapCoreSDK`
* `IndoorLocationProviderDelegate` has been renamed to `LocationSourceDelegate` and moved from `WemapMapSDK` to `WemapCoreSDK`
* `Polestar` `didLocationChange` should take into account `verticalAccuracy` for proper calculation as shown below

    ``` swift
    func didLocationChange(_ location: CLLocation!) {
        
        let coordinate: Coordinate
        if location.verticalAccuracy < 0 { // outdoor location
            coordinate = Coordinate(location: location)
        } else {
            coordinate = Coordinate(location: location, levels: [Float(location.altitude / 5)])
        }
        
        lastCoordinate = coordinate
        delegate?.locationSource(self, didUpdateLocation: coordinate)
    }
    ```

* `map(_: MapView, didTouchFeature feature: MGLFeature)` is removed in favor of `pointOfInterestManager(_: PointOfInterestManager, didSelectPointOfInterest poi: PointOfInterest)`.
  To receive events from `PointOfInterestManager` you have to implement protocol `PointOfInterestManagerDelegate` and assign it to `map.pointOfInterestManager.delegate = self`

### Added

* MapSDK: switch level automatically on selectPOI if shouldCenter is true
* MapSDK: add new events when a POI is selected/unselected

### Fixed

* MapSDK: Stop event did not reach even if remaining distance is less than threshold
* MapSDK: Navigation info is wrong when itinerary contains indoor and outdoor parts
* MapSDK: click on the PoI symbol (shape) does not select the PoI

## [0.7.2](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.7.2)

### Fixed

* CoreSDK: fix pointOfInterestManager.getPOIs()

## [0.7.1](https://github.com/wemap/wemap-sdk-sample-apps-ios/releases/tag/0.7.1)

### Fixed

* MapSDK: outdoors, the user's location annotation is displayed in gray
* MapSDK: user position is not projected on stairs
* MapSDK: Stop event did not reach even if remaining distance is less than threshold
* MapSDK: Navigation info is wrong when itinerary contains indoor and outdoor parts
* MapSDK: it's possible to remove navigation itinerary using itinerary manager (it should not)

[0]: https://developers.getwemap.com/ios-native-sdk/Classes/VPSARKitLocationSource#/s:27WemapPositioningSDKVPSARKit22VPSARKitLocationSourceC21distanceToVPSCoverage4from7RxSwift17PrimitiveSequenceVyAF11SingleTraitOSdG0A7CoreSDK10CoordinateC_tF
[1]: https://developers.getwemap.com/ios-native-sdk/Enums/CoreConstants#/s:12WemapCoreSDK0B9ConstantsO36userLocationProjectionOnGraphEnabledSbvpZ
[2]: https://developers.getwemap.com/ios-native-sdk/Classes/VPSARKitLocationSource#/s:27WemapPositioningSDKVPSARKit22VPSARKitLocationSourceC20checkVPSAvailability2at7RxSwift17PrimitiveSequenceVyAF11SingleTraitOSbGSo22CLLocationCoordinate2DV_tF
[3]: https://developers.getwemap.com/ios-native-sdk/Classes/VPSARKitLocationSource#/s:27WemapPositioningSDKVPSARKit22VPSARKitLocationSourceC14isVPSAvailable2at7RxSwift17PrimitiveSequenceVyAF11SingleTraitOSbG0A7CoreSDK10CoordinateC_tF
[4]: https://developers.getwemap.com/ios-native-sdk/Structs/ItinerarySearchOptions#/s:12WemapCoreSDK22ItinerarySearchOptionsV12isWheelchairSbvp
[vps-best-practices]: https://developers.getwemap.com/docs/guides/vps-best-practices
