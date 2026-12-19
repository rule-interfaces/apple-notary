import Coder_Macros
public import JSON
public import JSON_Macros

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
