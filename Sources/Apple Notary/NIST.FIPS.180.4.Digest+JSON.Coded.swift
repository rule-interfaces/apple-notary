public import Coder
public import JSON
public import NIST_FIPS_180_4_Digest

extension NIST.FIPS.`180`.`4`.Digest: JSON.Coded {

    static func validated(_ text: String) throws(JSON.Error) -> Self {
        guard let digest = Self(hex: text) else {
            throw .typeMismatch(expected: "FIPS 180-4 digest in hexadecimal", got: "\"\(text)\"")
        }
        return digest
    }

    static func text(_ value: borrowing Self) throws(JSON.Error) -> String {
        value.hex
    }

    public static var coder: Map<String, Self, JSON.Error>.Coder<JSON.String> {
        Map.Coder(upstream: JSON.String(), forward: validated, backward: text)
    }
}
