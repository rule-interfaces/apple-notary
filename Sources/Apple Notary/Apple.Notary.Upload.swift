import Coder_Macros
public import JSON
public import JSON_Macros

extension Apple.Notary {
    /// The temporary place Apple gives for one archive: an Amazon S3 object and the credentials to write it.
    @Coded
    @frozen public struct Upload: JSON.Coded, Hashable, Sendable {
        @Named("awsAccessKeyId")
        public var accessKeyID: String
        @Named("awsSecretAccessKey")
        public var secretAccessKey: String
        @Named("awsSessionToken")
        public var sessionToken: String
        public var bucket: String
        public var object: String

        public init(accessKeyID: String, secretAccessKey: String, sessionToken: String, bucket: String, object: String) {
            self.accessKeyID = accessKeyID
            self.secretAccessKey = secretAccessKey
            self.sessionToken = sessionToken
            self.bucket = bucket
            self.object = object
        }
    }
}
