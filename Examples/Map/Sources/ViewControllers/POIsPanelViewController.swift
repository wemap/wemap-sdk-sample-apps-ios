//
//  POIsPanelViewController.swift
//  MapExample
//
//  Created by Evgenii Khrushchev on 09/12/2026.
//  Copyright © 2026 Wemap SAS. All rights reserved.
//

import UIKit
import WemapCoreSDK
import WemapMapSDK

/**
 The sheet over the map of the points of interest sample: the POIs the map shows, narrowed by a search, sorted by
 name, distance or travel time, with what applies to one of them in its row and what applies to all the listed
 ones below the list.

 The list is `getVisiblePOIs()` and follows `visibilityUpdates`, so a POI hidden or left out by the tag has no
 row. It changes the POIs through `MapPointOfInterestManaging` alone and keeps the POIs it hid, for their count:
 no getter has them.
 */
final class POIsPanelViewController: UIViewController {

    private enum Sorting: Int, CaseIterable {
        case name, distance, time

        var title: String {
            "\(self)".capitalized
        }
    }

    private struct Row {
        let poi: PointOfInterest
        let info: ItineraryInfo?
    }

    fileprivate struct States {
        let names: [String]
        let symbol: String
        let color: UIColor
    }

    /** The height of the collapsed sheet, which shows the header alone. */
    static let collapsedHeight: CGFloat = 64
    private static let cellIdentifier = "poi"
    private static let headerHeight: CGFloat = 34
    private static let headerInset = (collapsedHeight - headerHeight) / 2
    private static let fadeDistance: CGFloat = 40
    private static let collapsedDetent = UISheetPresentationController.Detent.Identifier("collapsed")
    private static let listedTagsCount = 30

    /** Called after the panel changed the selected, highlighted, hidden or filtered POIs. */
    var onStateChange: () -> Void = {}

    /** Called with POIs the map should frame; one POI is centered on. */
    var onFit: (Set<PointOfInterest>) -> Void = { _ in }

    /** Called when the sheet has settled at a detent. Not at each step of a drag: the map would follow it. */
    var onCoverChange: () -> Void = {}

    /** The POIs this screen hid. None has a row: `showAllPOIs()` brings them all back. */
    private(set) var hiddenPOIs: Set<PointOfInterest> = []

    /** The tag the map, and so the list, is narrowed to; `nil` for none. */
    private(set) var tag: String?

    private let pointOfInterestManager: MapPointOfInterestManaging
    private let origin: () -> Coordinate?

    private var rows: [Row] = []
    private var query = ""
    private var isSettling = false
    private var sorting = Sorting.name
    private var sortingTask: Task<Void, Never>?
    private var visibilityTask: Task<Void, Never>?

    private let titleLabel = UILabel()
    private let tagButton = UIButton(configuration: .gray())
    private let searchBar = UISearchBar()
    private let sortingControl = UISegmentedControl(items: Sorting.allCases.map(\.title))
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let footer = UIStackView()

    /** `origin` gives where distances and travel times are counted from, `nil` while the user has no location. */
    init(pointOfInterestManager: MapPointOfInterestManaging, origin: @escaping () -> Coordinate?) {
        self.pointOfInterestManager = pointOfInterestManager
        self.origin = origin
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
        // Nothing presents it again once swiped away, and the screen is nothing without it.
        isModalInPresentation = true
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        sortingTask?.cancel()
        visibilityTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .systemBackground

        fillFooter()
        let stack = UIStackView(arrangedSubviews: [makeHeader(), searchBar, sortingControl, tableView, footer])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        searchBar.searchBarStyle = .minimal
        searchBar.placeholder = "Search by name"
        searchBar.delegate = self

        sortingControl.selectedSegmentIndex = sorting.rawValue
        sortingControl.addAction(UIAction { [weak self] _ in self?.sortingChanged() }, for: .valueChanged)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Self.cellIdentifier)
        tableView.keyboardDismissMode = .onDrag

        let margins = view.layoutMarginsGuide
        // Not required: the collapsed sheet is shorter than what the stack holds above the list.
        let bottom = stack.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor, constant: -8)
        bottom.priority = .defaultHigh
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: Self.headerInset),
            stack.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            bottom
        ])

        updateTagMenu()
        // The stream first, then the starting value in `updateRows()`: a change between the two is not missed.
        let visibilityUpdates = pointOfInterestManager.visibilityUpdates
        visibilityTask = Task { [weak self] in
            for await _ in visibilityUpdates {
                self?.updateRowsIfListedPOIsChanged()
            }
        }
        updateRows()
    }

    // MARK: - Internal

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Faded with the height, not hidden on the collapsed detent: the sheet would be dragged open empty.
        let alpha = min(max((view.bounds.height - Self.collapsedHeight) / Self.fadeDistance, 0), 1)
        [searchBar, sortingControl, tableView, footer].forEach { $0.alpha = alpha }
        guard isSettling else {
            return
        }
        isSettling = false
        onCoverChange()
    }

    /**
     Sets the sheet up for a presentation that is about to start. Called before every `present`: UIKit gives
     each presentation a new sheet controller with its defaults, one full-height detent over a dimmed map.
     */
    func prepareForPresentation() {
        guard let sheet = sheetPresentationController else {
            return
        }
        var detents: [UISheetPresentationController.Detent] = [.medium(), .large()]
        if #available(iOS 16, *) {
            detents.insert(.custom(identifier: Self.collapsedDetent) { _ in Self.collapsedHeight }, at: 0)
        }
        sheet.detents = detents
        sheet.selectedDetentIdentifier = .medium
        sheet.largestUndimmedDetentIdentifier = .large
        sheet.prefersGrabberVisible = true
        sheet.prefersScrollingExpandsWhenScrolledToEdge = false
        // A phone in landscape otherwise gets a full-screen sheet that ignores its detents.
        sheet.prefersEdgeAttachedInCompactHeight = true
        sheet.delegate = self
    }

    /** Redraws the rows after the POIs' state changed outside the panel: a tap on the map, a chip. */
    func reload() {
        tableView.reloadData()
    }

    func showAllPOIs() {
        _ = pointOfInterestManager.showAllPOIs()
        hiddenPOIs = []
        updateRows()
        onStateChange()
    }

    /** Narrows the map to `tag` through the manager's tag filter, and the list follows it; `nil` lifts it. */
    func setTag(_ tag: String?) {
        self.tag = tag
        pointOfInterestManager.tagFilter = tag.map { .tag($0) }
        updateTagMenu()
        onStateChange()
    }

    fileprivate func stateChanged() {
        tableView.reloadData()
        onStateChange()
    }

    // MARK: - Private

    private func makeHeader() -> UIView {
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        tagButton.setContentHuggingPriority(.required, for: .horizontal)

        tagButton.showsMenuAsPrimaryAction = true
        tagButton.configuration?.buttonSize = .small

        let header = UIStackView(arrangedSubviews: [titleLabel, tagButton])
        header.spacing = 8
        header.alignment = .center
        header.heightAnchor.constraint(equalToConstant: Self.headerHeight).isActive = true
        return header
    }

    private func fillFooter() {
        let highlight = makeButton("Highlight listed", .filled()) { [weak self] in self?.highlightListed() }
        let fit = makeButton("Fit", .tinted()) { [weak self] in self?.fitHighlighted() }
        let clear = makeButton("Unhighlight all", .tinted()) { [weak self] in self?.clearHighlighted() }
        [highlight, fit, clear].forEach(footer.addArrangedSubview)
        footer.spacing = 8
        footer.distribution = .fillProportionally
    }

    /** Tells the user something, above the buttons the message is about. */
    private func showMessage(_ message: String) {
        let inset = footer.convert(footer.bounds, to: view).minY - view.bounds.maxY - 12
        ToastHelper.showToast(message: message, onView: view, bottomInset: inset)
    }

    private func makeButton(
        _ title: String, _ configuration: UIButton.Configuration, action: @escaping () -> Void
    ) -> UIButton {
        var configuration = configuration
        configuration.title = title
        configuration.buttonSize = .small
        return UIButton(configuration: configuration, primaryAction: UIAction { _ in action() })
    }

    /** The most used tags of the map's POIs, each with how many POIs carry it. */
    private func updateTagMenu() {
        var counts: [String: Int] = [:]
        for tag in pointOfInterestManager.getPOIs().flatMap(\.tags) {
            counts[tag, default: 0] += 1
        }
        let tags = counts.sorted { ($0.value, $1.key) > ($1.value, $0.key) }.prefix(Self.listedTagsCount)

        let all = UIAction(title: "All tags", state: tag == nil ? .on : .off) { [weak self] _ in
            self?.setTag(nil)
        }
        let actions = tags.map { tag, count in
            UIAction(title: "\(tag) (\(count))", state: tag == self.tag ? .on : .off) { [weak self] _ in
                self?.setTag(tag)
            }
        }
        tagButton.menu = UIMenu(children: [all] + actions)
        tagButton.configuration?.title = tag.map { "Tag: \($0)" } ?? "All tags"
    }

    /**
     The POIs the map shows that the search leaves. A selected or highlighted POI the tag would leave out is
     among them: the map still draws it.
     */
    private func listedPOIs() -> [PointOfInterest] {
        pointOfInterestManager.getVisiblePOIs().filter { poi in
            query.isEmpty || poi.name.localizedCaseInsensitiveContains(query)
        }
    }

    /** `updateRows()` for a visibility change the list does not show yet; the panel's own hide is listed at once. */
    private func updateRowsIfListedPOIsChanged() {
        if Set(listedPOIs()) != Set(rows.map(\.poi)) {
            updateRows()
        }
    }

    private func updateRows() {
        sortingTask?.cancel()
        let listed = listedPOIs()
        let byName = listed.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        guard sorting != .name else {
            show(byName.map { Row(poi: $0, info: nil) })
            return
        }
        guard let origin = origin() else {
            sorting = .name
            sortingControl.selectedSegmentIndex = sorting.rawValue
            show(byName.map { Row(poi: $0, info: nil) })
            showMessage("No user location yet. Long-press the map to simulate one")
            return
        }

        // Until the routes are computed the rows keep their order, the POIs new to the list last: showing them by
        // name meanwhile made a sorted list jump twice at each change.
        let listedSet = Set(listed)
        let keptRows = rows.filter { listedSet.contains($0.poi) }
        let keptPOIs = Set(keptRows.map(\.poi))
        show(keptRows + byName.filter { !keptPOIs.contains($0) }.map { Row(poi: $0, info: nil) })

        let sorting = sorting
        sortingTask = Task { [weak self, pointOfInterestManager] in
            do {
                let sorted = if sorting == .distance {
                    try await pointOfInterestManager.sortPOIsByGraphDistance(origin: origin, pois: listed)
                } else {
                    try await pointOfInterestManager.sortPOIsByDuration(origin: origin, pois: listed)
                }
                try Task.checkCancellation()
                self?.show(sorted.map { Row(poi: $0.pointOfInterest, info: $0.itineraryInfo) })
            } catch is CancellationError {
                return
            } catch {
                self?.showMessage("Failed to sort the POIs - \(error)")
            }
        }
    }

    private func show(_ rows: [Row]) {
        self.rows = rows
        titleLabel.text = "\(rows.count) of \(pointOfInterestManager.getPOIs().count) POIs"
        tableView.reloadData()
    }

    private func sortingChanged() {
        sorting = Sorting(rawValue: sortingControl.selectedSegmentIndex) ?? .name
        updateRows()
    }

    // MARK: - The listed POIs

    private func highlightListed() {
        let listed = Set(rows.map(\.poi))
        // `false` also when every one of them is highlighted already, which is no failure here.
        _ = pointOfInterestManager.highlightPOIs(listed)
        if !listed.isEmpty, listed.isSubset(of: pointOfInterestManager.getHighlightedPOIs()) {
            onFit(pointOfInterestManager.getHighlightedPOIs())
        } else {
            showMessage("Nothing was highlighted: the SDK's log says why")
        }
        stateChanged()
    }

    private func fitHighlighted() {
        let highlighted = pointOfInterestManager.getHighlightedPOIs()
        // Said here and not by the screen: its messages show on the map, which a sheet open in full covers.
        guard !highlighted.isEmpty else {
            showMessage("No POI is highlighted")
            return
        }
        onFit(highlighted)
    }

    private func clearHighlighted() {
        _ = pointOfInterestManager.unhighlightAllPOIs()
        stateChanged()
    }
}

// MARK: - One POI

private extension POIsPanelViewController {

    func isSelected(_ poi: PointOfInterest) -> Bool {
        if pointOfInterestManager.selectionMode.isSingle {
            pointOfInterestManager.getSelectedPOI() == poi
        } else {
            pointOfInterestManager.getSelectedPOIs().contains(poi)
        }
    }

    func toggleSelection(of poi: PointOfInterest) {
        if isSelected(poi) {
            _ = pointOfInterestManager.unselectPOI(poi)
        } else {
            // Centered by the screen, once it has brought a sheet open in full down to where the map shows.
            if pointOfInterestManager.selectPOI(poi, shouldCenter: false) {
                onFit([poi])
            } else {
                // A refusal by the map leaves the POI among the selected ones, with nothing drawn for it.
                let outcome = isSelected(poi) ? "is selected, but the map did not draw it" : "was not selected"
                showMessage("\(poi.name) \(outcome): the SDK's log says why")
            }
        }
        stateChanged()
    }

    func toggleHighlight(of poi: PointOfInterest) {
        if pointOfInterestManager.getHighlightedPOIs().contains(poi) {
            _ = pointOfInterestManager.unhighlightPOIs([poi])
        } else if !pointOfInterestManager.highlightPOIs([poi]) {
            showMessage("Nothing was highlighted: the SDK's log says why")
        }
        stateChanged()
    }

    func hide(_ poi: PointOfInterest) {
        if pointOfInterestManager.hidePOI(poi) {
            hiddenPOIs.insert(poi)
        }
        updateRows()
        onStateChange()
    }

    func menu(for poi: PointOfInterest) -> UIMenu {
        let isHighlighted = pointOfInterestManager.getHighlightedPOIs().contains(poi)
        return UIMenu(children: [
            UIAction(
                title: isHighlighted ? "Unhighlight" : "Highlight", image: UIImage(systemName: "star")
            ) { [weak self] _ in self?.toggleHighlight(of: poi) },
            UIAction(title: "Hide", image: UIImage(systemName: "eye.slash")) { [weak self] _ in
                self?.hide(poi)
            },
            UIAction(title: "Center", image: UIImage(systemName: "scope")) { [weak self] _ in
                self?.onFit([poi])
            }
        ])
    }

    /** Where a POI is, as a row shows it: "level 1", "levels [0, 1]" or "outdoor". */
    func levelText(of poi: PointOfInterest) -> String {
        // `%g` drops the fraction of a whole level and keeps a mezzanine's: 1, 0.5.
        let text: (Float) -> String = { String(format: "%g", $0) }
        switch poi.coordinate.levels {
        case .outdoor:
            return "outdoor"
        case let .single(level):
            return "level \(text(level))"
        case let .range(levels):
            return "levels [\(text(levels.lowerBound)), \(text(levels.upperBound))]"
        @unknown default:
            return "\(poi.coordinate.levels)"
        }
    }

    /** The states of a POI, in words and as one symbol: the state the map draws it in comes first. */
    func states(of poi: PointOfInterest) -> States {
        var names: [String] = []
        if isSelected(poi) {
            names.append("selected")
        }
        if pointOfInterestManager.getHighlightedPOIs().contains(poi) {
            names.append("highlighted")
        }
        return switch names.first {
        case "selected": States(names: names, symbol: "checkmark.circle.fill", color: .systemBlue)
        case "highlighted": States(names: names, symbol: "star.fill", color: .systemOrange)
        default: States(names: names, symbol: "circle", color: .tertiaryLabel)
        }
    }
}

// MARK: - UITableViewDataSource

extension POIsPanelViewController: UITableViewDataSource {

    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = rows[indexPath.row]
        let states = states(of: row.poi)
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellIdentifier, for: indexPath)

        var details = [levelText(of: row.poi)]
        if let info = row.info {
            details.append("\(Int(info.distance)) m, \(Int(info.duration / 60)) min")
        }
        details.append(contentsOf: states.names)

        var content = UIListContentConfiguration.subtitleCell()
        content.text = row.poi.name
        content.secondaryText = details.joined(separator: " · ")
        content.secondaryTextProperties.color = .secondaryLabel
        content.image = UIImage(systemName: states.symbol)
        content.imageProperties.tintColor = states.color
        cell.contentConfiguration = content

        let more = UIButton(type: .system)
        more.setImage(UIImage(systemName: "ellipsis.circle"), for: .normal)
        more.menu = menu(for: row.poi)
        more.showsMenuAsPrimaryAction = true
        more.sizeToFit()
        cell.accessoryView = more
        return cell
    }
}

// MARK: - UITableViewDelegate

extension POIsPanelViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        toggleSelection(of: rows[indexPath.row].poi)
    }
}

// MARK: - UISearchBarDelegate

extension POIsPanelViewController: UISearchBarDelegate {

    func searchBar(_: UISearchBar, textDidChange searchText: String) {
        query = searchText.trimmingCharacters(in: .whitespaces)
        updateRows()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - UISheetPresentationControllerDelegate

extension POIsPanelViewController: UISheetPresentationControllerDelegate {

    func sheetPresentationControllerDidChangeSelectedDetentIdentifier(_: UISheetPresentationController) {
        // The sheet is still where the finger left it: the layout that follows carries the detent's frame.
        isSettling = true
    }
}
