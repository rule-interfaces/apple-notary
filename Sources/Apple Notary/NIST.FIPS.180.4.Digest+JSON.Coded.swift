public import FIPS_180_4_Digest
public import JSON

extension NIST.FIPS.`180`.`4`.Digest: JSON.Serializable {
    public static var shape: JSON.Shape { .string }

    public static func serialize(_ value: Self) -> JSON {
        .string(value.hex)
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        try validated(try String.deserialize(json))
    }

    public static func deserialize(events: inout JSON.Span.Stream) throws(JSON.Error) -> Self {
        try validated(try String.deserialize(events: &events))
    }

    static func validated(_ text: String) throws(JSON.Error) -> Self {
        guard let digest = Self(hex: text) else {
            throw .typeMismatch(expected: "FIPS 180-4 digest in hexadecimal", got: "\"\(text)\"")
        }
        return digest
    }
}

extension NIST.FIPS.`180`.`4`.Digest: JSON.Coded {
    public static var coder: JSON.Serialized<Self> { JSON.Serialized() }
}
