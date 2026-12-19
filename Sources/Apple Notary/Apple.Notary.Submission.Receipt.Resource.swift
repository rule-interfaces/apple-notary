import Coder_Macros
public import JSON
public import JSON_Macros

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
