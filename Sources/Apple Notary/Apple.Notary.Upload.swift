import Coder_Macros
public import JSON
public import JSON_Macros
import Product_Macro

extension Apple.Notary {
    @Coded
    @Memberwise
    @frozen public struct Upload: JSON.Coded, Hashable, Sendable {
        @Named("awsAccessKeyId")
        public var accessKeyID: String
        @Named("awsSecretAccessKey")
        public var secretAccessKey: String
        @Named("awsSessionToken")
        public var sessionToken: String
        public var bucket: String
        public var object: String
    }
}
