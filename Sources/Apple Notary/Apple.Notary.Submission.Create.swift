import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    @Coded(nulls: .omitted)
    @frozen public struct Create: JSON.Coded, Hashable, Sendable {
        @Named("submissionName")
        public var name: String
        public var sha256: String

        public init(name: String, sha256: String) {
            self.name = name
            self.sha256 = sha256
        }
    }
}
