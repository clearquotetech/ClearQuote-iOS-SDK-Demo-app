// Author: Stany Dsouza

import ClearQuoteSDK
import UIKit

/// Card shown for each pending (not yet synced) offline inspection on the demo home screen.
final class DemoOfflineQuoteCell: UICollectionViewCell {
    static let reuseIdentifier = "DemoOfflineQuoteCell"

    private let statusLabel = UILabel()
    private let registrationLabel = UILabel()
    private let vinLabel = UILabel()
    private let makeModelLabel = UILabel()
    private let dateLabel = UILabel()
    private let customerLabel = UILabel()
    private let fleetTypeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configure

    func configure(with quote: CQSDKOfflineInspectionData, syncProgress: Double?) {
        if let syncProgress {
            statusLabel.text = "Uploading (\(String(format: "%.0f%%", syncProgress)))"
        } else {
            statusLabel.text = "Upload due"
        }

        registrationLabel.text = registrationText(for: quote)
        vinLabel.text = makeText(prefix: "VIN", value: quote.vehicleVinDb)
        makeModelLabel.text = [quote.vehicleMakeDb, quote.vehicleModelDb]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        dateLabel.text = displayDate(from: quote.createdOnDb)
        customerLabel.text = makeText(prefix: "Customer", value: quote.customerNameDb)
        fleetTypeLabel.text = makeText(prefix: "Fleet image type", value: quote.fleetImageTypeDb)

        [vinLabel, makeModelLabel, dateLabel, customerLabel, fleetTypeLabel].forEach {
            $0.isHidden = $0.text?.isEmpty ?? true
        }
    }

    func updateProgress(_ progress: Double) {
        statusLabel.text = "Uploading (\(String(format: "%.0f%%", progress)))"
    }

    // MARK: - Setup

    private func setupView() {
        contentView.layer.cornerRadius = 8
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.systemGray3.cgColor
        contentView.backgroundColor = .secondarySystemBackground

        statusLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        statusLabel.textColor = .systemOrange

        registrationLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        registrationLabel.textColor = .label

        [vinLabel, makeModelLabel, dateLabel, customerLabel, fleetTypeLabel].forEach {
            $0.font = .systemFont(ofSize: 14)
            $0.textColor = .secondaryLabel
        }

        let stackView = UIStackView(arrangedSubviews: [
            statusLabel,
            registrationLabel,
            vinLabel,
            makeModelLabel,
            dateLabel,
            customerLabel,
            fleetTypeLabel
        ])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.alignment = .leading
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    // MARK: - Helpers

    private func registrationText(for quote: CQSDKOfflineInspectionData) -> String {
        let licensePlate = quote.vehicleLicenseplatenoDb ?? ""
        let vehicleNo = quote.vehicleNoDb ?? ""

        switch (licensePlate.isEmpty, vehicleNo.isEmpty) {
        case (false, false):
            return "\(licensePlate) | \(vehicleNo)"
        case (false, true):
            return licensePlate
        default:
            return vehicleNo
        }
    }

    private func makeText(prefix: String, value: String?) -> String? {
        guard let value, !value.isEmpty else {
            return nil
        }
        return "\(prefix): \(value)"
    }

    private func displayDate(from serverDate: String?) -> String? {
        guard let serverDate else {
            return nil
        }

        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = TimeZone(secondsFromGMT: 0)
        parser.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"

        guard let date = parser.date(from: serverDate) else {
            return nil
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}
