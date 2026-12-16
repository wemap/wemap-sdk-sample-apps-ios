//
//  VPSLSViewController.swift
//  Positioning+ARExample
//
//  Created by Evgenii Khrushchev on 29/05/2024.
//  Copyright © 2024 Wemap SAS. All rights reserved.
//

import UIKit
import WemapCoreSDK
import WemapGeoARSDK
import WemapPositioningSDKVPSARKit

final class VPSLSViewController: GeoARViewController {
    
    @IBOutlet var startScanningButton: UIButton!
    @IBOutlet var stopScanningButton: UIButton!
    
    @IBOutlet var startNavigationButton: UIButton!
    @IBOutlet var stopNavigationButton: UIButton!
    
    /** `nil` once another screen has set its own source: the session, and its source, are shared between screens. */
    private var vpsLocationSource: VPSARKitLocationSource? {
        locationManager.locationSource as? VPSARKitLocationSource
    }
    
    private weak var currentVPSToast: UIView?

    private var isStartingNavigation = false
    private var observationTasks: [Task<Void, Never>] = []

    override func geoARLoaded() {
        let vpsLocationSource: VPSARKitLocationSource
        do {
            vpsLocationSource = try VPSARKitLocationSource(session: arView.session)
        } catch {
            print("Failed to create VPS location source: \(error)")
            return
        }
        locationManager.locationSource = vpsLocationSource
        handleStateChange(vpsLocationSource.state)

        let selectionUpdates = arView.pointOfInterestManager.selectionUpdates
        let navigationEvents = arView.navigationManager.navigationEvents
        let states = vpsLocationSource.states
        let scanStatuses = vpsLocationSource.scanStatuses
        let locationErrors = arView.locationManager.errors
        observationTasks = [
            Task { [weak self] in
                for await _ in selectionUpdates {
                    guard let self else {
                        return
                    }
                    updateNavigationButtons()
                }
            },
            Task { [weak self] in
                for await _ in navigationEvents {
                    guard let self else {
                        return
                    }
                    updateNavigationButtons()
                }
            },
            Task { [weak self] in
                for await state in states {
                    guard let self else {
                        return
                    }
                    handleStateChange(state)
                }
            },
            Task { [weak self] in
                for await status in scanStatuses {
                    guard let self else {
                        return
                    }
                    handleScanStatusChange(status)
                }
            },
            Task {
                for await error in locationErrors {
                    print("LocationManager failed with error - \(error)")
                }
            }
        ]
    }

    deinit {
        for task in observationTasks {
            task.cancel()
        }
    }
    
    @IBAction func startNavigation() {
        guard let selectedPOI = pointOfInterestManager.getSelectedPOI() else {
            return print("Failed to start navigation because selected POI is nil")
        }
        
        isStartingNavigation = true
        updateNavigationButtons()

        Task {
            do {
                let navigation = try await navigationManager.startNavigation(destination: selectedPOI.coordinate)
                print("navigation started - \(navigation)")
            } catch {
                ToastHelper.showToast(message: "Failed to start navigation with error - \(error)", onView: view)
            }
            isStartingNavigation = false
            updateNavigationButtons()
        }
    }
    
    @IBAction func stopNavigation() {
        switch navigationManager.stopNavigation() {
        case .success:
            updateNavigationButtons()
        case let .failure(error):
            print("failed to stop navigation with error - \(error)")
            if let navError = error as? NavigationError, case .noActiveNavigation = navError {
                updateNavigationButtons()
            }
        }
    }
    
    @IBAction func close(_: UIButton) {
        dismiss(animated: true)
    }
    
    @IBAction func startScanning() {
        vpsLocationSource?.startScan()
    }
    
    @IBAction func stopScanning() {
        vpsLocationSource?.stopScan()
    }
    
    private func handleStateChange(_ state: VPSARKitLocationSource.State) {
        print("state - \(state)")

        updateScanningButtons()
        updateNavigationButtons()

        switch state {
        case .notPositioning:
            print("scan required")
            currentVPSToast?.removeFromSuperview()
        case let .degradedPositioning(reason):
            showVPSToast(message: "Tracking is limited due to - \(reason)")
        default: // .accuratePositioning
            currentVPSToast?.removeFromSuperview()
        }
    }
    
    /** Start needs a selected POI, a position, and no navigation that runs or is being started. */
    private func updateNavigationButtons() {
        let hasActiveNavigation = navigationManager.hasActiveNavigation
        let hasPosition = vpsLocationSource.map { !$0.state.isLost && !$0.scanStatus.isStarted } ?? false
        startNavigationButton.isEnabled = pointOfInterestManager.getSelectedPOI() != nil && hasPosition
            && !hasActiveNavigation && !isStartingNavigation
        stopNavigationButton.isEnabled = hasActiveNavigation
    }

    /** Start needs a position that is not accurate yet, and no scan running. */
    private func updateScanningButtons() {
        guard let vpsLocationSource else {
            return
        }
        let isScanning = vpsLocationSource.scanStatus.isStarted
        startScanningButton.isEnabled = !isScanning && !vpsLocationSource.state.isAccurate
        stopScanningButton.isEnabled = isScanning
    }
}

extension VPSLSViewController {

    private func handleScanStatusChange(_ status: VPSARKitLocationSource.ScanStatus) {

        print("scan status - \(status)")

        updateScanningButtons()
        updateNavigationButtons()
    }

    private func showVPSToast(message: String) {
        currentVPSToast?.removeFromSuperview()
        currentVPSToast = ToastHelper.showToast(message: message, onView: view, hideDelay: .infinity)
    }
}
