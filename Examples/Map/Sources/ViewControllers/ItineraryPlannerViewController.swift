//
//  ItineraryPlannerViewController.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 22/03/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import CoreLocation
import UIKit
import WemapCoreSDK
import WemapMapSDK
import WemapMapWidgetsSDK

/**
 Planning an itinerary and then navigating it, which is the flow a maps app has:
 **plan → preview → start → stop**.

 The planning half is entirely the SDK's `ItineraryFormController` — picking the two ends, resolving the
 user's position, resolving the level of a point picked on the map, computing, drawing and framing. What is
 left for a screen is the three buttons below, and handing the previewed itinerary to the navigation manager.

 It is the one UIKit sample of the itinerary form and of the points-of-interest sheet, sorted by the route
 from the simulated user — the one sample where that sorting has a user to follow. The levels rail it shows is
 the one every map sample gets from `MapViewController`.
 */
final class ItineraryPlannerViewController: MapViewController {

    typealias Delay = UIConstants.Delay

    /**
     Roughly the collapsed points-of-interest sheet's height above the safe area, until the sheet is up and
     `liftAboveCollapsedSheet()` measures it.
     */
    private static let collapsedSheetHeight: CGFloat = 64

    /** How far from the user's position a previewed itinerary may start and still be navigated. */
    private static let navigableOriginDistance: CLLocationDistance = 10

    @IBOutlet var planItineraryButton: UIButton!
    @IBOutlet var startNavigationButton: UIButton!
    @IBOutlet var stopNavigationButton: UIButton!
    @IBOutlet var navigationInfo: UILabel!

    private var simulator: SimulatorLocationSource? {
        map.userLocationManager.locationSource as? SimulatorLocationSource
    }

    private var navigationManager: MapNavigationManaging {
        map.navigationManager
    }

    private var itineraryForm: ItineraryFormController?

    /** The POI sheet, untyped because it is iOS 16.4 and this sample runs on 15 — `pointOfInterestList` is typed. */
    private var pointOfInterestListStorage: AnyObject?

    @available(iOS 16.4, *)
    private var pointOfInterestList: PointOfInterestListController? {
        pointOfInterestListStorage as? PointOfInterestListController
    }

    /**
     The itinerary the form last drew — what `Start navigation` navigates along, so that the navigation
     follows exactly the line the user was shown instead of a fresh search that may answer differently.
     */
    private var previewedItinerary: Itinerary?

    private var observationTasks: [Task<Void, Never>] = []

    /**
     `updateUI()` is here rather than in `viewDidLoad()`: it asks the navigation manager whether a navigation
     is running, and the managers do not exist until the map has loaded - `MapView.navigationManager` traps
     before that. The storyboard starts all three buttons disabled, which is the right pre-load state anyway.
     */
    override func lateInit() {
        super.lateInit()
        updateUI()
        observeManagers()
        printSearchRuleNames()
        installPointOfInterestList()
    }

    // The sheet is presented, so it needs a window and outlives the screen if left up: attached on appearing, or
    // once the map has loaded if that comes later, and detached before leaving.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        attachPointOfInterestListIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard #available(iOS 16.4, *) else {
            return
        }
        // A swipe back can be given up halfway, and detaching at its start would close the sheet and open it again.
        guard let transitionCoordinator, transitionCoordinator.isInteractive else {
            pointOfInterestList?.detach()
            return
        }
        transitionCoordinator.notifyWhenInteractionChanges { [weak self] context in
            if !context.isCancelled {
                self?.pointOfInterestList?.detach()
            }
        }
    }

    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate(alongsideTransition: nil) { [weak self] _ in
            self?.liftAboveCollapsedSheet()
        }
    }

    /** After `super.lateInit()`, which sets the simulator the route sort follows once a navigation starts. */
    private func installPointOfInterestList() {
        guard #available(iOS 16.4, *) else {
            return
        }
        let list = PointOfInterestListController(mapView: map, sorting: .graphDistance) { [weak self] poi in
            self?.planItinerary(to: poi)
        }
        pointOfInterestListStorage = list
        additionalSafeAreaInsets.bottom = Self.collapsedSheetHeight // the buttons sit on that edge
        attachPointOfInterestListIfNeeded()
    }

    private func attachPointOfInterestListIfNeeded() {
        guard #available(iOS 16.4, *), let pointOfInterestList,
              pointOfInterestList.presentingViewController == nil, view.window != nil else {
            return
        }
        pointOfInterestList.attach(to: self)
        pointOfInterestList.transitionCoordinator?.animate(alongsideTransition: nil) { [weak self] _ in
            self?.liftAboveCollapsedSheet()
        }
    }

    /**
     Keeps the buttons on the bottom edge clear of the collapsed sheet, measured rather than assumed: an iPad's
     sheet floats above the edge, and iOS 26 insets a phone's, so no one height fits. Only while it is collapsed —
     an open sheet covers the buttons by design, and following it would move them with every drag.
     */
    private func liftAboveCollapsedSheet() {
        guard #available(iOS 16.4, *), let pointOfInterestList, pointOfInterestList.detent == .collapsed,
              let sheet = pointOfInterestList.sheetPresentationController?.presentedView, sheet.window != nil else {
            return
        }
        let sheetTop = sheet.convert(sheet.bounds, to: view).minY
        let systemInset = view.safeAreaInsets.bottom - additionalSafeAreaInsets.bottom
        additionalSafeAreaInsets.bottom = max(0, view.bounds.maxY - sheetTop - systemInset)
    }

    /**
     A row picked in the sheet: the form's destination. With the form closed it opens the form towards that point
     of interest, as a POI selected on the map does; open, it replaces the destination and keeps the origin.
     */
    private func planItinerary(to poi: PointOfInterest) {
        guard !navigationManager.hasActiveNavigation else {
            ToastHelper.showToast(
                message: "Stop the navigation to plan a route to \(poi.name)", onView: view, hideDelay: Delay.long
            )
            return
        }
        let destination = ItineraryEndpoint(poi)
        guard let itineraryForm else {
            presentItineraryForm(destination: destination)
            return
        }
        // On the controller rather than through `destination:`, which only seeds the form as it appears.
        itineraryForm.setEndpoint(destination, for: .destination)
        if #available(iOS 16.4, *) {
            pointOfInterestList?.detent = .collapsed // uncovers the form showing the route to it
        }
    }

    private func observeManagers() {
        let selectionUpdates = pointOfInterestManager.selectionUpdates
        observationTasks = [
            Task { [weak self] in
                for await update in selectionUpdates {
                    guard let self else {
                        return
                    }
                    let message = "POI(s) selected with id(s) - \(update.selected.map(\.id))"
                    ToastHelper.showToast(message: message, onView: view, hideDelay: Delay.short)
                }
            },
            // Whether the previewed itinerary starts at the user changes as the user moves.
            Task { [weak self, coordinates = locationManager.coordinates] in
                for await _ in coordinates {
                    guard let self else {
                        return
                    }
                    updateUI()
                }
            }
        ]
        observationTasks += observeNavigation(infoLabel: navigationInfo) { [weak self] _ in
            self?.updateUI()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        for task in observationTasks {
            task.cancel()
        }
        observationTasks.removeAll()
    }

    @IBAction func planItineraryTouched() {
        // The livemap way in: a user who already picked a POI is asking for directions *to it*, so the selection
        // seeds the end instead of being asked for again.
        presentItineraryForm(destination: pointOfInterestManager.getSelectedPOI().map {
            ItineraryEndpoint($0)
        })
    }

    @IBAction func startNavigationTouched() {

        guard let itinerary = previewedItinerary else {
            return
        }

        startNavigationButton.isEnabled = false

        // The form's switch is the only place the user expressed this, and these rules are what a
        // recalculation on the way will use - so a navigation started from a wheelchair-accessible preview has
        // to carry the constraint forward or it can quietly lose it at the first recalculation.
        let rules: ItinerarySearchRules = itineraryForm?.isWheelchairAccessible == true ? .wheelchair : .init()

        Task {
            do {
                let navigation = try await navigationManager.startNavigation(
                    itinerary, options: globalNavigationOptions, searchRules: rules,
                    itineraryOptions: globalItineraryOptions
                )
                // It can have stopped already, by the Stop button or at the destination, and that reset the simulator
                if navigationManager.hasActiveNavigation {
                    simulator?.setItinerary(navigation.itinerary)
                }
                // Only after the navigation has taken the drawn itinerary over: `addNavigation` reuses the
                // line the form already drew and restyles it, which leaves the form's `detach()` with nothing
                // to erase. Detaching first would instead erase it and make the navigation redraw the same
                // geometry from scratch.
                dismissItineraryForm()
            } catch {
                updateUI()
                ToastHelper.showToast(
                    message: "Failed to start navigation along the planned itinerary with error - \(error)",
                    onView: view, hideDelay: Delay.long
                )
            }
        }
    }

    @IBAction func stopNavigation() {
        // Success needs nothing here: `.stopped` resets the simulator and updates the buttons.
        if case let .failure(error) = navigationManager.stopNavigation() {
            ToastHelper.showToast(message: "Failed to stop navigation with error - \(error)", onView: view, hideDelay: Delay.long)
        }
    }

    /**
     The form is created per presentation rather than kept, because `detach()` is what erases the itinerary it
     drew — so a form that outlived its card would keep a line on the map that nothing owns.
     */
    private func presentItineraryForm(destination: ItineraryEndpoint?) {

        let form = ItineraryFormController(
            mapView: map,
            destination: destination,
            itineraryOptions: globalItineraryOptions,
            onItineraries: { [weak self] itineraries in
                guard let self else {
                    return
                }
                previewedItinerary = itineraries.first
                updateUI()
                if let reason = previewedItinerary.flatMap(whyNotNavigable) {
                    ToastHelper.showToast(message: reason, onView: view, hideDelay: Delay.long)
                }
            },
            onFailure: { [weak self] failure in
                guard let self else {
                    return
                }
                // The form erases the line it had drawn, so the previewed itinerary is gone with it — left
                // set, *Start navigation* stays enabled for a route that is no longer on the map.
                previewedItinerary = nil
                updateUI()

                guard let retry = failure.retry else {
                    // Nothing to re-ask: the form's own *My position* button is still there, and tapping it
                    // again is the way to try again. So this is news rather than a decision, and news is
                    // what a toast is for.
                    ToastHelper.showToast(
                        message: "Failed to resolve your position - \(failure.error.localizedDescription)",
                        onView: view, hideDelay: Delay.long
                    )
                    return
                }
                presentFailure(failure.error, retry: retry)
            },
            onClose: { [weak self] in
                self?.dismissItineraryForm()
            }
        )
        // Placement and inset from the controller, and deliberately no height: the card grows as the form does
        // — focusing a field adds two buttons, and picking a point replaces the card altogether — and the
        // controller constrains that.
        form.attach(to: self, in: map, alignment: .top)
        itineraryForm = form
        if #available(iOS 16.4, *) {
            pointOfInterestList?.detent = .collapsed // presented, so it covers the form
        }

        updateUI()
    }

    /**
     Asks the user whether to compute the itinerary again.

     An alert rather than a toast, because there is a decision in it: the retry is only good while the
     question is unchanged, and an alert is answered before the form can be touched — a fading toast would
     take the way back off screen, leaving a form with both ends filled, no line, and nothing to press.
     */
    private func presentFailure(_ error: any Error, retry: @escaping @MainActor () -> Void) {
        let alert = UIAlertController(
            title: "Failed to plan the itinerary", message: error.localizedDescription, preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in retry() })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        // From the sheet when it is up: this screen is already presenting it, and presents one thing at a time.
        (presentedViewController ?? self).present(alert, animated: true)
    }

    private func dismissItineraryForm() {
        itineraryForm?.detach()
        itineraryForm = nil
        previewedItinerary = nil
        updateUI()
    }

    /**
     Clears the selection the way tapping empty map does everywhere else, since a selected POI is what the
     form opens with as its destination.

     Not while the form is up: it turns POI selection off for as long as it is presented, and a tap there is
     part of the panning a point pick is made of.
     */
    override func mapTouched(at _: CGPoint) {
        guard itineraryForm == nil else {
            return
        }
        _ = pointOfInterestManager.unselectPOI()
    }

    private func updateUI() {
        // The manager is the source of truth for this - a flag of our own would have to be kept in step with
        // navigations the SDK ends by itself, arrival being the obvious one.
        let isNavigating = navigationManager.hasActiveNavigation
        planItineraryButton.isEnabled = itineraryForm == nil && !isNavigating
        let isNavigable = previewedItinerary.map { whyNotNavigable($0) == nil } ?? false
        startNavigationButton.isEnabled = isNavigable && !isNavigating
        stopNavigationButton.isEnabled = isNavigating
    }

    /**
     Why the itinerary cannot be navigated from where the user is, or `nil` when it can.

     A navigation follows the user, so it has to start where they are. One starting elsewhere puts them off
     the route from its first fix — and when they stand at its destination, as swapping the ends of a route
     from *My position* has them, the SDK announces the arrival the moment the navigation starts.

     With no fix at all there is nothing to contradict: `SimulatorLocationSource` emits nothing until a
     navigation gives it an itinerary, and then starts the user at that itinerary's start.
     */
    private func whyNotNavigable(_ itinerary: Itinerary) -> String? {
        guard let userCoordinate = locationManager.lastCoordinate else {
            return nil
        }
        // `nil` across levels, which is the other way a route can fail to start at the user.
        guard let distance = itinerary.origin.distance(to: userCoordinate),
              distance <= Self.navigableOriginDistance else {
            return "This route does not start at your position - set the origin to My position to navigate it"
        }
        return nil
    }
}
