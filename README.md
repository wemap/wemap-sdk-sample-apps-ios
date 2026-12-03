# Wemap SDK Sample apps iOS

![Wemap](icon.png)

## Requirements

* iOS 15.5 or newer
* Xcode 26.0 or newer
* Swift 6.2 or newer
* The VPS and AR samples (Positioning, Positioning+AR, and the VPS source in Map+Positioning) need a physical
  device: the Simulator has no camera and no ARKit

## Installation

* download repository

* open `Examples.xcodeproj`

* modify `mapID` and `token` [here in Constants](./Examples/Sources/Constants.swift)

* build and run desired example app scheme

## Upgrading to 1.0

**1.0 is a breaking release.** Every sample here is written against the new API, so it doubles as a
worked example of the migration. The three changes you will meet first:

* **Sessions replace the singletons.** `WemapCore.shared` and `WemapMap.shared` are gone; a screen creates
  a `CoreSession` or `MapSession` with an `async throws` init and passes it to the views and location
  sources that need it. `InitialViewController` in each app shows the creation, and the sharing of one
  session across a map and an AR view.
* **`AsyncStream` replaces the delegates.** `MapViewDelegate`, `GeoARViewDelegate` and the Combine
  publishers are gone — views report loading through `LoadPhase`, and managers publish events as
  `AsyncStream` properties consumed from a `Task`.
* **Immutable configs replace the global constants.** `MapConstants`, `ARConstants` and friends are gone;
  each app's `Config.swift` builds a value-type config at session or view creation time.

The full guide, ordered so each step leaves your project compiling, ships with the SDK's API reference.
See the [Wemap SDKs for iOS documentation](https://developers.getwemap.com/docs/ios-native/getting-started)
and the [release notes](https://github.com/wemap/wemap-sdk-ios-distribution/releases).

## Examples

* Map
  * Levels - Switches indoor levels with the SDK's levels rail, and outlines a 100 m radius with a style layer
  * Points of interest - Filters POIs by tag, hides and shows them, selects them, and lists them by distance or
    travel time
  * Navigation - Creates annotations by long press, then navigates from the user's position or between them
  * Itinerary planner - Plans an itinerary with the map widgets' itinerary form, then navigates the previewed
    route; a SwiftUI version picks both ends on the map
  * Map in SwiftUI - The map, its bindings and its events in one SwiftUI screen
  * Custom credits - Overrides the credits action sheet, restyles the credits button, and sets up accessibility

* Map+Positioning. Shows how to connect different location sources to `WemapMapSDK` — VPS (ARKit), simulator,
  system default and GPS.

* Positioning. Shows how to use the VPS location source (`WemapPositioningSDKVPSARKit`) without `WemapMapSDK` —
  for example to connect it to your own map.

* Positioning+AR. Shows how to connect different location sources to `WemapGeoARSDK` — simulator, VPS (ARKit) and
  GPS — plus an **AR in SwiftUI** sample: the AR view, its bindings and its events in one SwiftUI screen, driven by
  GPS.
