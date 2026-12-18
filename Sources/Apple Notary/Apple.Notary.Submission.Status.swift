public import JSON

extension Apple.Notary.Submission {
    /// How far Apple is with a submission. Apple documents four values; another is kept as written.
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

    /// Whether Apple has finished with the submission, whatever its verdict.
    public var isFinished: Bool { self != .inProgress }
}

extension Apple.Notary.Submission.Status: JSON.Coded {}
