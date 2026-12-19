import Coder_Macros
public import JSON
public import JSON_Macros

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
}
