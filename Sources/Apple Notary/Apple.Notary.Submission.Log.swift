import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    @Coded
    @frozen public struct Log: JSON.Coded, Hashable, Sendable {
        public var data: Apple.Notary.Submission.Log.Resource

        public init(data: Apple.Notary.Submission.Log.Resource) {
            self.data = data
        }

        public var address: String { data.attributes.address }
    }
}
