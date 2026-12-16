//
//  POIsViewController.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 22/03/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import MapLibre
import UIKit
import WemapCoreSDK
import WemapMapSDK

/**
 The points of interest sample: what `MapPointOfInterestManaging` does to the POIs of a map.

 A POI is in up to four states at once — selected, highlighted, hidden, filtered out by a tag — and the chips
 over the map count each one and reset it. The sheet over the map (`POIsPanelViewController`) is where a POI
 or a set of them is chosen: highlighting what a search or a tag lists, then framing it, is what an app does to
 open its map on several places at once.
 */
final class POIsViewController: MapViewController {

    private enum Chip: CaseIterable {
        case selected, highlighted, hidden, tag
    }

    private static let fitPadding: CGFloat = 48
    /** MapLibre's default distance between an ornament and the map's edge. */
    private static let ornamentMargin: CGFloat = 8

    private var panel: POIsPanelViewController?
    private var chips: [Chip: UIButton] = [:]
    private var simulatedUserPosition: MLNPointAnnotation?
    private var coveredHeight: CGFloat = 0

    private let chipsStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Points of interest"
        installChips()
        map.addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(longPressed(_:))))
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateContentInset()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Again after a swipe back that was cancelled, which had dismissed it.
        presentPanel()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        panel?.dismiss(animated: animated)
    }

    override func lateInit() {
        super.lateInit()

        makePanel()
        presentPanel()
        updateSettingsMenu()
        updateChips()

        // A tap on the map changes the selection behind the panel's back; highlighting has no stream, since
        // only this screen changes it.
        let touchedPOIs = pointOfInterestManager.touchedPOIs
        let selectionUpdates = pointOfInterestManager.selectionUpdates
        lifecycleTasks += [
            Task { [weak self] in
                for await poi in touchedPOIs {
                    guard let self else {
                        return
                    }
                    ToastHelper.showToast(message: "Touched \(poi.name)", onView: view, bottomInset: toastInset)
                }
            },
            Task { [weak self] in
                for await _ in selectionUpdates {
                    guard let self else {
                        return
                    }
                    updateChips()
                    panel?.reload()
                }
            }
        ]
    }

    override func mapTouched(at _: CGPoint) {
        unselectAll()
    }

    override func mapLoadingFailed(error: any Error) {
        let message = "Failed to load map with error - \(error)"
        ToastHelper.showToast(message: message, onView: view, bottomInset: UIConstants.Inset.top)
    }

    // MARK: - Private

    /** Above the sheet, wherever it stands. */
    private var toastInset: CGFloat {
        -(max(coveredHeight, view.safeAreaInsets.bottom) + 16)
    }

    /**
     Reads how much of the map's bottom the sheet covers. A sheet opened past its half leaves no map to center
     in, so the half-open measure is kept; the share is a threshold between the two detents, not a size.
     */
    private func sheetMoved() {
        guard let sheet = panel?.viewIfLoaded, sheet.window != nil else {
            return
        }
        let covered = view.bounds.maxY - sheet.convert(sheet.bounds, to: view).minY
        guard covered < view.bounds.height * 0.7 else {
            return
        }
        coveredHeight = covered
        updateContentInset()
    }

    /**
     Brings a fully open sheet down to its half, where the map it is about to move shows. The keyboard goes
     first: while it is up the sheet stays open in full, whatever detent is asked for.
     */
    private func lowerFullSheet() {
        panel?.viewIfLoaded?.endEditing(true)
        guard let sheet = panel?.sheetPresentationController, sheet.selectedDetentIdentifier == .large else {
            return
        }
        sheet.animateChanges { sheet.selectedDetentIdentifier = .medium }
        // A change made in code is not reported to the sheet's delegate.
        sheetMoved()
    }

    /**
     Tells the map which part of it the sheet covers, so that everything that centers — `centerToPOI`, a
     selection, the user's location — centers in the part still visible. The map only knows the safe area by
     itself, and the sheet is not part of it.
     */
    private func updateContentInset() {
        let bottom = max(coveredHeight, view.safeAreaInsets.bottom)
        let insets = UIEdgeInsets(top: view.safeAreaInsets.top, left: 0, bottom: bottom, right: 0)
        guard map.contentInset != insets else {
            return
        }
        // The map keeps its center coordinate in the middle of what the inset leaves, so a new inset alone
        // would shift the map under the sheet. What is drawn in the new middle becomes the center instead.
        let visible = map.bounds.inset(by: insets)
        let center = map.convert(CGPoint(x: visible.midX, y: visible.midY), toCoordinateFrom: map)
        map.automaticallyAdjustsContentInset = false
        map.setContentInset(insets, animated: false, completionHandler: nil)
        map.setCenter(center, animated: false)
        // MapLibre moves its ornaments up with the content inset. The margin takes that distance back, and the
        // credits button stays where the collapsed sheet leaves it in sight, whatever the sheet does.
        let aboveCollapsedSheet = Self.ornamentMargin + POIsPanelViewController.collapsedHeight
        map.attributionButtonMargins.y = aboveCollapsedSheet - (bottom - view.safeAreaInsets.bottom)
    }

    private func installChips() {
        chipsStack.spacing = 6
        chipsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(chipsStack)

        for chip in Chip.allCases {
            var configuration = UIButton.Configuration.filled()
            configuration.buttonSize = .mini
            configuration.cornerStyle = .capsule
            configuration.image = UIImage(systemName: "xmark")
            configuration.imagePlacement = .trailing
            configuration.imagePadding = 4
            configuration.preferredSymbolConfigurationForImage = .init(scale: .small)
            let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
                self?.reset(chip)
            })
            button.isHidden = true
            chips[chip] = button
            chipsStack.addArrangedSubview(button)
        }

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            chipsStack.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 8),
            chipsStack.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 12),
            chipsStack.trailingAnchor.constraint(lessThanOrEqualTo: safeArea.trailingAnchor, constant: -12)
        ])
    }

    private func makePanel() {
        let panel = POIsPanelViewController(pointOfInterestManager: pointOfInterestManager) { [weak self] in
            self?.userCoordinate()
        }
        panel.onStateChange = { [weak self] in self?.updateChips() }
        panel.onFit = { [weak self] in self?.fit($0) }
        panel.onCoverChange = { [weak self] in self?.sheetMoved() }
        self.panel = panel
    }

    /** Presents the sheet once the map has loaded and the screen is on, whichever comes last. */
    private func presentPanel() {
        guard let panel, viewIfLoaded?.window != nil, presentedViewController == nil else {
            return
        }
        panel.prepareForPresentation()
        present(panel, animated: true) { [weak self] in
            self?.sheetMoved()
        }
    }

    private func updateChips() {
        let selected = pointOfInterestManager.selectionMode.isSingle
            ? (pointOfInterestManager.getSelectedPOI() == nil ? 0 : 1)
            : pointOfInterestManager.getSelectedPOIs().count
        set(.selected, title: selected > 0 ? "\(selected) selected" : nil)

        let highlighted = pointOfInterestManager.getHighlightedPOIs().count
        set(.highlighted, title: highlighted > 0 ? "\(highlighted) highlighted" : nil)

        let hidden = panel?.hiddenPOIs.count ?? 0
        set(.hidden, title: hidden > 0 ? "\(hidden) hidden" : nil)

        set(.tag, title: panel?.tag.map { "Tag: \($0)" })
    }

    private func set(_ chip: Chip, title: String?) {
        chips[chip]?.isHidden = title == nil
        chips[chip]?.configuration?.title = title
    }

    private func reset(_ chip: Chip) {
        switch chip {
        case .selected: unselectAll()
        case .highlighted: _ = pointOfInterestManager.unhighlightAllPOIs()
        case .hidden: panel?.showAllPOIs()
        case .tag: panel?.setTag(nil)
        }
        updateChips()
        panel?.reload()
    }

    private func unselectAll() {
        if pointOfInterestManager.selectionMode.isSingle {
            _ = pointOfInterestManager.unselectPOI()
        } else {
            _ = pointOfInterestManager.unselectAllPOIs()
        }
    }

    /**
     Frames `pois` in what the chips and the sheet leave of the map. Highlighting moves no camera: the insets
     are the screen's to know, so the screen does the framing. The padding adds to the map's content inset,
     which already leaves the sheet out.
     */
    private func fit(_ pois: Set<PointOfInterest>) {
        // Nothing to frame, which the panel has said already: the sheet stays where it is.
        guard let bounds = pois.coordinateBounds else {
            return
        }
        lowerFullSheet()
        // The bounds of one POI are a point, which would be framed at the map's maximum zoom.
        if pois.count == 1, let poi = pois.first {
            pointOfInterestManager.centerToPOI(poi)
            return
        }
        let padding = UIEdgeInsets(
            top: chipsStack.frame.maxY - view.safeAreaInsets.top + Self.fitPadding, left: Self.fitPadding,
            bottom: Self.fitPadding, right: Self.fitPadding
        )
        map.setVisibleCoordinateBounds(bounds, edgePadding: padding, animated: true, completionHandler: nil)
    }

    // MARK: - Settings

    private func updateSettingsMenu() {
        let manager = pointOfInterestManager
        let modes = PointOfInterestSelectionMode.allCases.map { mode in
            UIAction(
                title: "\(mode)".capitalized, state: manager.selectionMode == mode ? .on : .off
            ) { [weak self] _ in
                self?.pointOfInterestManager.selectionMode = mode
                self?.settingsChanged()
            }
        }
        let userSelection = UIAction(
            title: "Select on tap", state: manager.isUserSelectionEnabled ? .on : .off
        ) { [weak self] _ in
            self?.pointOfInterestManager.isUserSelectionEnabled.toggle()
            self?.settingsChanged()
        }
        let menu = UIMenu(children: [
            UIMenu(title: "Selection mode", options: .displayInline, children: modes),
            UIMenu(options: .displayInline, children: [userSelection])
        ])
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "ellipsis.circle"), menu: menu
        )
    }

    private func settingsChanged() {
        updateSettingsMenu()
        updateChips()
        panel?.reload()
    }

    // MARK: - User location

    /** The user's last location, or the one a long press simulated; `nil` with neither. */
    private func userCoordinate() -> Coordinate? {
        if let lastCoordinate = locationManager.lastCoordinate {
            return lastCoordinate
        }
        guard let simulatedUserPosition else {
            return nil
        }
        let level = simulatedUserPosition.subtitle.flatMap(Float.init)
        return Coordinate(
            coordinate2D: simulatedUserPosition.coordinate, levels: level.map { .single($0) } ?? .outdoor
        )
    }

    @objc private func longPressed(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .ended else {
            return
        }

        if let simulatedUserPosition {
            map.removeAnnotation(simulatedUserPosition)
        }

        let coordinate = map.convert(gesture.location(in: map), toCoordinateFrom: map)
        let point = MLNPointAnnotation()
        point.coordinate = coordinate
        // The level the position is on, kept where the annotation can carry it.
        if let building = focusedBuilding, building.boundingBox.contains(coordinate) {
            point.subtitle = String(building.activeLevel.id)
        }
        map.addAnnotation(point)
        simulatedUserPosition = point

        let message = "Simulated the user location: the list can now sort by distance and time"
        ToastHelper.showToast(message: message, onView: view, bottomInset: toastInset)
    }
}
