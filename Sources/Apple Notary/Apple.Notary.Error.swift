import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary {
    @Coded
    @frozen public struct Error: JSON.Coded, Hashable, Sendable {
        public var errors: [Apple.Notary.Error.Detail]

        public init(errors: [Apple.Notary.Error.Detail]) {
            self.errors = errors
        }
    }
}
