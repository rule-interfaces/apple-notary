public import JSON

extension Apple.Notary.Submission {
    @frozen public struct Status: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Apple.Notary.Submission.Status: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(rawValue: value)
    }
}

extension Apple.Notary.Submission.Status {
    public static var accepted: Self { Self(rawValue: "Accepted") }

    public static var inProgress: Self { Self(rawValue: "In Progress") }

    public static var invalid: Self { Self(rawValue: "Invalid") }

    public static var rejected: Self { Self(rawValue: "Rejected") }

    public var isFinished: Bool { self != .inProgress }
}

extension Apple.Notary.Submission.Status: JSON.Coded {}

extension Apple.Notary.Submission.Status: CustomStringConvertible {
    public var description: String { rawValue }
}
