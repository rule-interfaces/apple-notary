import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    /// Apple's answer to the log of a submission: the address of the developer log, a JSON document.
    @Coded
    @frozen public struct Log: JSON.Coded, Hashable, Sendable {
        public var data: Apple.Notary.Submission.Log.Resource

        public init(data: Apple.Notary.Submission.Log.Resource) {
            self.data = data
        }

        public var address: String { data.attributes.address }
    }
}

extension Apple.Notary.Submission.Log {
    @Coded
    @frozen public struct Resource: JSON.Coded, Hashable, Sendable {
        public var id: Apple.Notary.Submission.ID
        public var attributes: Apple.Notary.Submission.Log.Attributes

        public init(id: Apple.Notary.Submission.ID, attributes: Apple.Notary.Submission.Log.Attributes) {
            self.id = id
            self.attributes = attributes
        }
    }

    @Coded
    @frozen public struct Attributes: JSON.Coded, Hashable, Sendable {
        @Named("developerLogUrl")
        public var address: String

        public init(address: String) {
            self.address = address
        }
    }
}
