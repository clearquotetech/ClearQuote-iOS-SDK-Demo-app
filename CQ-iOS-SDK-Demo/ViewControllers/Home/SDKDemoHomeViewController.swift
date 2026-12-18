// Author: Stany Dsouza

import ClearQuoteSDK
import UIKit

/// Landing screen of the demo app once the SDK is initialized.
///
/// The layout lives in `SDKDemoHomeViewController.xib`: a horizontally paged
/// collection of pending offline quotes, manual sync, create inspection and
/// logout buttons, and the dealer code, SDK key and SDK version at the bottom.
final class SDKDemoHomeViewController: SDKDemoBaseViewController {
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var dealerCodeLabel: UILabel!
    @IBOutlet private weak var sdkKeyLabel: UILabel!
    @IBOutlet private weak var sdkVersionLabel: UILabel!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var manualSyncButton: UIButton!

    private var inspections: [CQSDKOfflineInspectionData] = []
    private var progressTimer: Timer?

    isolated deinit {
        NotificationCenter.default.removeObserver(self)
        progressTimer?.invalidate()
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        observeSyncNotifications()
        
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadOfflineQuotes { [weak self] in
            guard let self else { return }
            if inspections.isEmpty == false {
                emptyLabel.text = "Sync pending"
            }
            onTapManualSync()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopProgressTimer()
    }

    // MARK: - Setup

    private func setupView() {
        title = "Home"
        UIUtils.shared.hideBackButtonInNavigationController(classRef: self)
        dealerCodeLabel.text = "Dealer Code: \(ClearQuote.shared.getCurrentDealerCode() ?? "")"
        sdkKeyLabel.text = "Sdk key: \(ClearQuote.shared.getCurrentSDKKey())"
        sdkVersionLabel.text = "CQ SDK Version: \(ClearQuote.shared.getCurrentSDKVersion())"
        collectionView.register(
            DemoOfflineQuoteCell.self,
            forCellWithReuseIdentifier: DemoOfflineQuoteCell.reuseIdentifier
        )
    }

    private func observeSyncNotifications() {
        let center = NotificationCenter.default
        center.addObserver(
            self,
            selector: #selector(onSingleQuoteSynced),
            name: .singleInspectionSyncCompletedCQSDK,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(onOfflineInspectionsSyncStarted),
            name: .offlineInspectionsSyncStartedCQSDK,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(onOfflineInspectionsSyncStopped),
            name: .offlineInspectionsSyncStoppedCQSDK,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(onOfflineInspectionsSyncCompleted),
            name: .offlineInspectionsSyncCompletedCQSDK,
            object: nil
        )
    }

    // MARK: - Offline quotes

    private func loadOfflineQuotes(onCompletion: (() -> Void)? = nil) {
        Task { [weak self] in
            let offlineQuotes = await ClearQuote.shared.getOfflineInspections()
            self?.showOfflineQuotes(offlineQuotes)
            onCompletion?()
        }
    }

    private func showOfflineQuotes(_ offlineQuotes: [CQSDKOfflineInspectionData]) {
        inspections = offlineQuotes
        titleLabel.text = "Upload due (\(offlineQuotes.count))"
        collectionView.reloadData()
    }

    @objc private func onSingleQuoteSynced() {
        DispatchQueue.main.async { [weak self] in
            self?.loadOfflineQuotes()
        }
    }
    
    @objc private func onOfflineInspectionsSyncCompleted() {
        stopProgressTimer()
        titleLabel.text = "Upload due (0)"
        emptyLabel.text = "All inspections synced"
    }
    
    @objc private func onOfflineInspectionsSyncStarted() {
        startProgressTimer()
    }
    
    @objc private func onOfflineInspectionsSyncStopped() {
        stopProgressTimer()
        emptyLabel.text = "Syncing stopped"
        collectionView.reloadData()
    }

    // MARK: - Progress

    private func startProgressTimer() {
        emptyLabel.text = "Syncing in progress..."
        progressTimer?.invalidate()
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.refreshSyncProgress()
        }
        RunLoop.main.add(timer, forMode: .common)
        progressTimer = timer
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    private func refreshSyncProgress() {
        let syncData = ClearQuote.shared.currentSyncingInspectionData

        guard let syncData,
              let index = inspections.firstIndex(where: { $0.idDb == syncData.dbId }),
              let cell = collectionView.cellForItem(at: IndexPath(item: index, section: 0)) as? DemoOfflineQuoteCell
        else {
            return
        }
        cell.updateProgress(syncData.currentProgress)
    }

    // MARK: - Actions

    @IBAction private func onTapManualSync() {
        guard !inspections.isEmpty else {
            stopProgressTimer()
            showToast(message: "Nothing to sync")
            return
        }
        guard !ClearQuote.shared.offlineInspectionsSyncInProgress else {
            startProgressTimer()
            showToast(message: "Offline inspections already syncing")
            return
        }
        ClearQuote.shared.initiateOfflineInspectionsSync()
    }

    @IBAction private func onTapCreateInspection() {
        UIUtils.shared.navigateTo(classRef: self, viewController: SDKInputViewController())
    }

    @IBAction private func onTapLogout() {
        ClearQuote.shared.logout()
        DemoAppDefaults.shared.clearAll()
        UIUtils.shared.navigateTo(classRef: self, viewController: SDKDemoAppMainViewController())
    }
}

// MARK: - UICollectionViewDataSource

extension SDKDemoHomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        inspections.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DemoOfflineQuoteCell.reuseIdentifier,
            for: indexPath
        ) as? DemoOfflineQuoteCell else {
            return UICollectionViewCell()
        }

        let quote = inspections[indexPath.item]
        let syncData = ClearQuote.shared.currentSyncingInspectionData
        let progress = syncData?.dbId == quote.idDb ? syncData?.currentProgress : nil
        cell.configure(with: quote, syncProgress: progress)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension SDKDemoHomeViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let inset: CGFloat = inspections.count > 1 ? 40 : 20
        return CGSize(width: collectionView.bounds.width - inset, height: collectionView.bounds.height)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        inspections.count > 1 ? 10 : 0
    }
}
