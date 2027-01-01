import Foundation

/// A measurement the user chose to keep. BMI and the rest are always derived from it.
public struct HistoryRecord: Equatable, Sendable, Identifiable {
    public let id: UUID
    public var date: Date
    public var measurement: BodyMeasurement

    public init(id: UUID = UUID(), date: Date, measurement: BodyMeasurement) {
        self.id = id
        self.date = date
        self.measurement = measurement
    }
}

extension HistoryRecord: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, date, heightCm, weightKg
    }

    /// Decimals are kept as text, because JSON numbers may pass through `Double`.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        func decimal(_ key: CodingKeys) throws -> Decimal {
            let text = try container.decode(String.self, forKey: key)
            guard let value = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) else {
                throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Not a number")
            }
            return value
        }
        guard
            let measurement = BodyMeasurement(heightCm: try decimal(.heightCm), weightKg: try decimal(.weightKg))
        else {
            throw DecodingError.dataCorruptedError(
                forKey: .weightKg, in: container, debugDescription: "Outside the supported range")
        }
        self.init(
            id: try container.decode(UUID.self, forKey: .id),
            date: try container.decode(Date.self, forKey: .date),
            measurement: measurement
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(date, forKey: .date)
        try container.encode(measurement.heightCm.description, forKey: .heightCm)
        try container.encode(measurement.weightKg.description, forKey: .weightKg)
    }
}
