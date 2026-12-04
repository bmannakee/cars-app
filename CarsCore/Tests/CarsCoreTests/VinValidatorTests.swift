import Testing
@testable import CarsCore

@Suite("VinValidator")
struct VinValidatorTests {
    @Test("Validates well-known 17-character VIN with valid check digit")
    func validVin() {
        // Classic ISO 3779 example VIN: 1M8GDM9AXKP042788
        #expect(VinValidator.validate("1M8GDM9AXKP042788") == .valid)
        #expect(VinValidator.validate(" 1m8gdm9a-xkp042788 ") == .valid)
    }

    @Test("Rejects forbidden characters I, O, Q")
    func forbiddenChars() {
        let result = VinValidator.validate("1M8GDM9AXKP04278O")
        #expect(result == .invalidCharacters(["O"]))
        #expect(!result.isAcceptable)
    }

    @Test("Flags wrong length")
    func wrongLength() {
        let result = VinValidator.validate("1M8GDM9A")
        #expect(result == .invalidLength(8))
        #expect(!result.isAcceptable)
    }

    @Test("Soft-warns on check digit mismatch")
    func checkDigitMismatch() {
        let result = VinValidator.validate("1M8GDM9A1KP042788")
        #expect(result == .checkDigitMismatch)
        #expect(result.isAcceptable)
    }
}
