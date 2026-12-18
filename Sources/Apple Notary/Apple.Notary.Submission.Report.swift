import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    /// Apple's answer to the status of a submission.
    @Coded
    @frozen public struct Report: JSON.Coded, Hashable, Sendable {
        public var data: Apple.Notary.Submission.Report.Resource

        public init(data: Apple.Notary.Submission.Report.Resource) {
            self.data = data
        }

        public var id: Apple.Notary.Submission.ID { data.id }

        public var status: Apple.Notary.Submission.Status { data.attributes.status }

        public var name: String? { data.attributes.name }
    }
}

extension Apple.Notary.Submission.Report {
    @Coded
    @frozen public struct Resource: JSON.Coded, Hashable, Sendable {
        public var id: Apple.Notary.Submission.ID
        public var attributes: Apple.Notary.Submission.Report.Attributes

        public init(id: Apple.Notary.Submission.ID, attributes: Apple.Notary.Submission.Report.Attributes) {
            self.id = id
            self.attributes = attributes
        }
    }

    @Coded(nulls: .omitted)
    @frozen public struct Attributes: JSON.Coded, Hashable, Sendable {
        public var status: Apple.Notary.Submission.Status
        public var name: String?
        @Named("createdDate")
        public var created: String?

        public init(status: Apple.Notary.Submission.Status, name: String? = nil, created: String? = nil) {
            self.status = status
            self.name = name
            self.created = created
        }
    }
}
