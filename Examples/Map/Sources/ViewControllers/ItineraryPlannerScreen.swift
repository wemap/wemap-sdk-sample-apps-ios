//
//  ItineraryPlannerScreen.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 03/09/2026.
//  Copyright © 2026 Wemap SAS. All rights reserved.
//

import SwiftUI
import WemapCoreSDK
import WemapMapSDK
import WemapMapWidgetsSDK

/**
 Planning an itinerary on a map with **no location source at all** — the case the other samples cannot show,
 because they all set one on the way in.

 Nothing here asks for the user's position, so nothing starts CoreLocation and no authorization prompt
 appears. The form notices there is no position to offer and leaves *My position* out, which is why both ends
 are picked on the map. That is a supported way to use it rather than a degraded one: pick a start, pick a
 destination, and the itinerary between them is computed and drawn.

 It is also the shortest complete SwiftUI map screen in the app — a session, a `Map`, the levels rail, the list
 of the map's points of interest and the planner. Picking a point of interest in the list opens the form towards
 it, or, with the form up, makes it the destination; typing in either field finds the same points of interest.

 - Note: Enter an **indoor** map id on the first screen to see the interesting case, where a point picked
   inside a building routes on the level it was picked on rather than over the ground floor.
 */
struct ItineraryPlannerScreen: View {

    /** Roughly the collapsed points-of-interest sheet's height above the safe area; the system sizes it. */
    private static let collapsedSheetHeight: CGFloat = 64

    let session: MapSession

    @State private var isPlanning = true
    @State private var destination: ItineraryEndpoint?
    @State private var isWheelchairAccessible = false
    @State private var itineraries: [Itinerary] = []
    @State private var toast: String?
    @State private var failure: SampleFailure?
    @State private var sheetDetent = SampleSheetDetent.collapsed

    /**
     The map runs edge to edge, under the navigation bar, the way a `MapView` does on the UIKit samples — a
     SwiftUI screen is laid out inside the safe area unless it says otherwise, which leaves a blank strip
     where the other samples show map through the bar.

     The consequence is the `GeometryReader`: everything placed *over* the map gives up the safe area with
     it, so the insets have to be read outside the view that ignores them and handed back to the widgets.
     That is what the form's and the levels rail's `placement` closures are for.
     */
    var body: some View {
        GeometryReader { geometry in
            Map(session: session)
                .onFailed { toast = "Failed to load the map — \($0.localizedDescription)" }
                // The sheet is presented over the map and would cover the attribution button, which has to stay
                // reachable. The UIKit planner gets this from its bottom safe-area inset; a SwiftUI one does not
                // reach MapLibre's ornaments.
                .onLoaded { mapView in
                    mapView.attributionButtonMargins.y += Self.collapsedSheetHeight
                }
                // The hosts in the order they stack, since a later one draws over an earlier one: the levels
                // rail, then the form over it. The points-of-interest sheet is presented, so it covers both
                // whatever its place. Each returns the map, so they chain with each other and with the map's own
                // modifiers.
                // The closure form, so the rail gets back the side inset the map gave up: in landscape, the edge
                // it aligns to is where the notch can be.
                .levelsSwitcher { rail in
                    rail
                        .padding(UIConstants.Inset.overlay)
                        .padding(.trailing, geometry.safeAreaInsets.trailing)
                }
                .samplePointOfInterestList(detent: $sheetDetent) { poi in
                    // Opens the form towards it, or, with the form up, replaces its destination and keeps the origin.
                    destination = ItineraryEndpoint(poi)
                    isPlanning = true
                    // The sheet is presented over every widget, the form included.
                    sheetDetent = .collapsed
                }
                .itineraryForm(
                    isPresented: $isPlanning,
                    destination: destination,
                    // Bound so this screen can read what the user asked for — a navigation started from the
                    // result would have to pass the matching `ItinerarySearchRules` on.
                    isWheelchairAccessible: $isWheelchairAccessible,
                    onItineraries: { itineraries = $0 },
                    // Every failure the form has — the route that could not be computed, the position it could
                    // not resolve — arrives here and nowhere else: the widget draws none of them. A sample that
                    // printed it left the user looking at a form that had silently given up.
                    //
                    // Where it goes depends on whether there is anything to decide. A failure carrying a
                    // `retry` is a question, and a question goes in an alert: it cannot be missed, and it is
                    // answered before the form can be touched, so the retry cannot go stale in the user's
                    // hands. One with nothing to re-ask is only news, and news goes on the toast.
                    onFailure: { formFailure in
                        // The form erases the line it had drawn, so the readout describing it goes too.
                        itineraries = []

                        guard let retry = formFailure.retry else {
                            // Unreachable on this screen, which has no location source and so never offers
                            // *My position* — but it is the shape every app needs, because a failure with no
                            // way back must still be said out loud.
                            toast = "Failed to resolve your position — \(formFailure.error.localizedDescription)"
                            return
                        }
                        failure = SampleFailure(
                            message: "Failed to compute an itinerary — \(formFailure.error.localizedDescription)",
                            retry: retry
                        )
                    },
                    // The closure form applies no inset of its own, so this screen owns the card's
                    // placement outright — the spacing included.
                    placement: { card in
                        card
                            .padding(UIConstants.Inset.overlay)
                            .padding(.top, geometry.safeAreaInsets.top)
                    }
                )
                .overlay(alignment: .bottom) {
                    if let itinerary = itineraries.first {
                        Text("\(Int(itinerary.distance)) m, \(Int(itinerary.duration / 60)) min")
                            .font(.caption)
                            .padding(8)
                            .background(.thinMaterial, in: Capsule())
                            .padding(.bottom, UIConstants.Inset.overlay)
                            .padding(.bottom, geometry.safeAreaInsets.bottom)
                            // Clear of the collapsed points-of-interest sheet, which is presented over the map.
                            .padding(.bottom, Self.collapsedSheetHeight)
                    }
                }
                .ignoresSafeArea()
                // A toast for news, an alert for a question — see `SampleFailureAlert`.
                .sampleToast($toast)
                .sampleFailureAlert($failure)
        }
    }
}

/**
 The sheet's detent, held where this screen's iOS 15 floor can spell it: `PointOfInterestSheet.Detent` is iOS 16.4.
 */
private enum SampleSheetDetent {
    case collapsed, half, expanded
}

private extension Map {

    /** The points-of-interest sheet where the OS has it: it needs iOS 16.4, and this sample runs on 15. */
    func samplePointOfInterestList(
        detent: Binding<SampleSheetDetent>,
        onSelect: @escaping (PointOfInterest) -> Void
    ) -> Map {
        guard #available(iOS 16.4, *) else {
            return self
        }
        let sheetDetent = Binding<PointOfInterestSheet.Detent>(
            get: {
                switch detent.wrappedValue {
                case .collapsed: .collapsed
                case .half: .half
                case .expanded: .expanded
                }
            },
            set: { newDetent in
                switch newDetent {
                case .collapsed: detent.wrappedValue = .collapsed
                case .half: detent.wrappedValue = .half
                case .expanded: detent.wrappedValue = .expanded
                @unknown default: break
                }
            }
        )
        return pointOfInterestList(detent: sheetDetent, sorting: .name, onSelect: onSelect)
    }
}
