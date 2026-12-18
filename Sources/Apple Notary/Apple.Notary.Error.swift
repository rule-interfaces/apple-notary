import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary {
    /// What Apple writes with a refusal: a list of errors.
    @Coded
    @frozen public struct Error: JSON.Coded, Hashable, Sendable {
        public var errors: [Apple.Notary.Error.Detail]

        public init(errors: [Apple.Notary.Error.Detail]) {
            self.errors = errors
        }
    }
}

extension Apple.Notary.Error {
    @Coded(nulls: .omitted)
    @frozen public struct Detail: JSON.Coded, Hashable, Sendable {
        public var code: String?
        public var title: String?
        public var detail: String?

        public init(code: String? = nil, title: String? = nil, detail: String? = nil) {
            self.code = code
            self.title = title
            self.detail = detail
        }
    }
}
