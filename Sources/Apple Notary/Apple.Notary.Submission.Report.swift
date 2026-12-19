import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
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
