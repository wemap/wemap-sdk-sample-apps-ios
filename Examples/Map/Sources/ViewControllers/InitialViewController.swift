//
//  InitialViewController.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 28/03/2023.
//  Copyright © 2023 Wemap SAS. All rights reserved.
//

import UIKit
import WemapCoreSDK
import WemapMapSDK

final class InitialViewController: UIViewController {

    // MARK: - Packdata UI

    @IBOutlet var packdataLabel: UILabel!
    @IBOutlet var packdataStackView: UIStackView!
    @IBOutlet var checkAndDownloadButton: UIButton!

    // MARK: - Common UI

    @IBOutlet var mapIDTextField: UITextField!
    @IBOutlet var sourcePicker: UIPickerView!
    @IBOutlet var onlineSwitch: UISwitch!
    @IBOutlet var onlineLabel: UILabel!
    @IBOutlet var loadMapButton: UIButton!
    @IBOutlet var envLabel: UILabel!
    @IBOutlet var envSwitch: UISwitch!

    private let locationSourceTitles = LocationSourceType.allCases.map(\.name)

    private var isLoadingMap = false

    // MARK: - Packdata Properties

    private var isPackdataUpdateAvailable = false
    /** Whether the stored packdata failed to load, so an update check that finds none still leaves it to download. */
    private var isPackdataBroken = false
    private var isPackdataWorkRunning = false

    // MARK: - Computed Properties

    private var environment: Environment {
        envSwitch.isOn ? .prod : .dev
    }

    /** Whether the next tap downloads the packdata instead of checking for an update. */
    private var shouldDownloadPackdata: Bool {
        packdata == nil || isPackdataUpdateAvailable || isPackdataBroken
    }

    /** The map id in the field, or `nil` when it is empty or not a number. */
    private var enteredMapID: Int? {
        mapIDTextField.text.flatMap { Int($0) }
    }

    /** The offline map stored for the map id in the field, on the selected backend. */
    private var packdata: StoredPackdata? {
        enteredMapID.flatMap { PackdataStore.stored(mapID: $0, environment: environment) }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Wemap Map SDK Example"

        sourcePicker.dataSource = self
        sourcePicker.delegate = self
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        
        mapIDTextField.text = "\(Constants.mapID)"
        mapIDTextField.addTarget(self, action: #selector(mapChoiceChanged), for: .editingChanged)

        updatePackdataUI()
    }

    @IBAction func onlineSwitchToggle() {
        updateOnlineUI()
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func showMap() {
        
        let locationSourceType = LocationSourceType(rawValue: sourcePicker.selectedRow(inComponent: 0))
        
        let isAvailable = switch locationSourceType {
        case .simulator: SimulatorLocationSource.isAvailable
        case .systemDefault, .none: true
        }
        
        guard isAvailable else {
            return showAlert(message: "Desired location source is unavailable on this device")
        }
        
        loadMap(locationSourceType: locationSourceType)
    }

    @IBAction func checkForPackdataUpdatesButtonClicked() {
        if shouldDownloadPackdata {
            downloadPackdata()
        } else {
            checkForUpdates()
        }
    }

    @IBAction func envSwitched() {
        envLabel.text = envSwitch.isOn ? "Prod" : "Dev"
        // Each environment has maps of its own, and `Constants.mapID` is on Prod only
        mapIDTextField.text = envSwitch.isOn ? "\(Constants.mapID)" : ""
        mapChoiceChanged()
    }

    // MARK: - Private

    @objc private func mapChoiceChanged() {
        isPackdataUpdateAvailable = false
        isPackdataBroken = false
        updatePackdataUI()
    }

    private func updateOnlineUI() {
        let isOnline = onlineSwitch.isOn
        onlineLabel.text = isOnline ? "Online" : "Offline"
        packdataStackView.isHidden = isOnline
        loadMapButton.isEnabled = !isLoadingMap && (isOnline || packdata != nil)
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.addAction(.init(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func getMapID() -> Int? {
        guard let enteredMapID else {
            ToastHelper.showToast(message: "Enter a valid map id", onView: view)
            return nil
        }
        return enteredMapID
    }

    /**
     Loads the map in the field, then shows the samples.

     - Parameter locationSourceType: The source checked at the tap: the picker can be on another one once the map is
       ready.
     */
    private func loadMap(locationSourceType: LocationSourceType?) {
        guard let id = getMapID() else {
            return
        }

        let isOnline = onlineSwitch.isOn
        let config = makeSessionConfig(environment: environment)

        isLoadingMap = true
        updateOnlineUI()
        Task {
            defer {
                isLoadingMap = false
                updateOnlineUI()
            }
            do {
                let session = if isOnline {
                    try await MapSession(mapID: id, token: Constants.token, config: config)
                } else {
                    try await PackdataStore.makeSession(mapID: id, config: config)
                }
                showMap(session, locationSourceType: locationSourceType)
            } catch {
                ToastHelper.showToast(message: "Failed to load map with error - \(error)", onView: view)
                // The field and the switch stay editable while a map loads
                if !isOnline, id == enteredMapID, config.environment == environment {
                    isPackdataBroken = true
                    updatePackdataUI()
                }
            }
        }
    }

    private func showMap(_ session: MapSession, locationSourceType: LocationSourceType?) {

        SettingsBundleHelper.applySettings(customKeysAndValues: sdkVersions())

        let vc = UIStoryboard(name: "Main", bundle: nil)
            .instantiateViewController(withIdentifier: "samplesTVC") as! SamplesTableViewController // swiftlint:disable:this force_cast
        vc.session = session
        vc.locationSourceType = locationSourceType
        
        show(vc, sender: nil)
    }

    // MARK: - Packdata Methods

    private func downloadPackdata() {
        guard let id = getMapID() else {
            return
        }

        startPackdataWork(failureMessage: "Failed to download packdata with error") { [self] in
            try await PackdataStore.download(mapID: id, environment: environment, onProgress: showDownloadProgress)
            isPackdataUpdateAvailable = false
            isPackdataBroken = false
        }
    }

    private func checkForUpdates() {
        guard let id = getMapID() else {
            return
        }

        startPackdataWork(failureMessage: "Failed to check for packdata updates with error") { [self] in
            isPackdataUpdateAvailable = try await PackdataStore.isUpdateAvailable(mapID: id, environment: environment)
            if !isPackdataUpdateAvailable {
                showAlert(message: "No new packdata available yet")
            }
        }
    }

    /** Runs `work` with the map id and the backend locked: what it ends with is about that map only. */
    private func startPackdataWork(failureMessage: String, work: @escaping @MainActor () async throws -> Void) {
        isPackdataWorkRunning = true
        checkAndDownloadButton.isEnabled = false
        setMapChoiceEnabled(false)

        Task {
            do {
                try await work()
            } catch {
                ToastHelper.showToast(message: "\(failureMessage): \(error)", onView: view, hideDelay: 5)
            }
            isPackdataWorkRunning = false
            setMapChoiceEnabled(true)
            updatePackdataUI()
        }
    }

    /** Reflects the offline map of the map id in the field, which is what can be loaded offline. */
    private func updatePackdataUI() {
        updateOnlineUI()
        // The button shows the progress meanwhile
        guard !isPackdataWorkRunning else {
            return
        }

        let packdata = packdata
        packdataLabel.text = packdata.map { "Offline packdata (v\($0.version))" } ?? "Offline packdata"
        let title = if packdata == nil {
            "Download"
        } else if shouldDownloadPackdata {
            "Download new packdata"
        } else {
            "Check for updates"
        }
        checkAndDownloadButton.setTitle(title, for: .normal)
        checkAndDownloadButton.isEnabled = true
    }

    private func showDownloadProgress(_ progress: OperationProgress) {
        let title = if let fraction = progress.fraction {
            "Downloading \(Int(fraction * 100)) %"
        } else {
            "Downloading…"
        }
        checkAndDownloadButton.setTitle(title, for: .normal)
    }

    private func setMapChoiceEnabled(_ isEnabled: Bool) {
        mapIDTextField.isEnabled = isEnabled
        envSwitch.isEnabled = isEnabled
    }
}

extension InitialViewController: UIPickerViewDataSource {

    func numberOfComponents(in _: UIPickerView) -> Int {
        1
    }

    func pickerView(_: UIPickerView, numberOfRowsInComponent _: Int) -> Int {
        locationSourceTitles.count
    }
}

extension InitialViewController: UIPickerViewDelegate {

    func pickerView(_: UIPickerView, titleForRow row: Int, forComponent _: Int) -> String? {
        locationSourceTitles[row]
    }
}
