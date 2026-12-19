import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission.Log {
    @Coded
    @frozen public struct Attributes: JSON.Coded, Hashable, Sendable {
        @Named("developerLogUrl")
        public var address: String

        public init(address: String) {
            self.address = address
        }
    }
}
