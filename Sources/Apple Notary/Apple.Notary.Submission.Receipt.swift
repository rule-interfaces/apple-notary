import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    /// Apple's answer to a new submission: its id and where to upload the archive.
    @Coded
    @frozen public struct Receipt: JSON.Coded, Hashable, Sendable {
        public var data: Apple.Notary.Submission.Receipt.Resource

        public init(data: Apple.Notary.Submission.Receipt.Resource) {
            self.data = data
        }

        public var id: Apple.Notary.Submission.ID { data.id }

        public var upload: Apple.Notary.Upload { data.attributes }
    }
}

extension Apple.Notary.Submission.Receipt {
    @Coded
    @frozen public struct Resource: JSON.Coded, Hashable, Sendable {
        public var id: Apple.Notary.Submission.ID
        public var attributes: Apple.Notary.Upload

        public init(id: Apple.Notary.Submission.ID, attributes: Apple.Notary.Upload) {
            self.id = id
            self.attributes = attributes
        }
    }
}
