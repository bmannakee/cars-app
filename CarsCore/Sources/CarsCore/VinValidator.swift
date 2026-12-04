import Foundation

public enum VinValidationResult: Equatable, Sendable {
    case empty
    case valid
    case invalidLength(Int)
    case invalidCharacters([Character])
    case checkDigitMismatch

    public var isAcceptable: Bool {
        switch self {
        case .empty, .valid, .checkDigitMismatch:
            // Some non-North-American or pre-1981 VINs don't follow the ISO check digit,
            // so we surface a soft warning rather than blocking save.
            true
        case .invalidLength, .invalidCharacters:
            false
        }
    }

    public var message: String? {
        switch self {
        case .empty:
            nil
        case .valid:
            "Valid 17-character VIN"
        case .invalidLength(let count):
            "VINs are 17 characters (\(count) entered)"
        case .invalidCharacters(let chars):
            "Invalid characters in VIN: \(chars.map(String.init).joined(separator: ", ")) (I, O, Q are never used)"
        case .checkDigitMismatch:
            "Check digit doesn't match standard US/ISO formula — double-check characters"
        }
    }
}

public enum VinValidator {
    private static let transliteration: [Character: Int] = [
        "A": 1, "B": 2, "C": 3, "D": 4, "E": 5, "F": 6, "G": 7, "H": 8,
        "J": 1, "K": 2, "L": 3, "M": 4, "N": 5, "P": 7, "R": 9,
        "S": 2, "T": 3, "U": 4, "V": 5, "W": 6, "X": 7, "Y": 8, "Z": 9,
        "0": 0, "1": 1, "2": 2, "3": 3, "4": 4, "5": 5, "6": 6, "7": 7, "8": 8, "9": 9
    ]

    private static let weights = [8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2]

    public static func normalize(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .uppercased()
    }

    public static func validate(_ raw: String) -> VinValidationResult {
        let vin = normalize(raw)
        if vin.isEmpty { return .empty }

        let invalid = vin.filter { transliteration[$0] == nil }
        if !invalid.isEmpty {
            var seen: Set<Character> = []
            let unique = Array(invalid.filter { seen.insert($0).inserted })
            return .invalidCharacters(unique)
        }

        if vin.count != 17 {
            return .invalidLength(vin.count)
        }

        let chars = Array(vin)
        var sum = 0
        for (index, ch) in chars.enumerated() {
            guard let value = transliteration[ch] else { return .invalidCharacters([ch]) }
            sum += value * weights[index]
        }

        let remainder = sum % 11
        let expected: Character = remainder == 10 ? "X" : Character(String(remainder))
        return chars[8] == expected ? .valid : .checkDigitMismatch
    }
}
