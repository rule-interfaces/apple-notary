import Coder_Macros
public import IETF_RFC_3339
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission.Report {
    @Coded(nulls: .omitted)
    @frozen public struct Attributes: JSON.Coded, Hashable, Sendable {
        public var status: Apple.Notary.Submission.Status
        public var name: String?
        @Named("createdDate")
        public var created: IETF.RFC.`3339`.DateTime?

        public init(status: Apple.Notary.Submission.Status, name: String? = nil, created: IETF.RFC.`3339`.DateTime? = nil) {
            self.status = status
            self.name = name
            self.created = created
        }
    }
}
