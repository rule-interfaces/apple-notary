import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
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
