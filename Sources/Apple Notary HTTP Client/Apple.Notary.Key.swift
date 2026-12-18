#if HTTPClient
    public import Apple_Notary
    extension Apple.Notary {
        /// An App Store Connect API key: the issuer of the team, the key's id, and the text of its `.p8` file.
        public struct Key: Hashable, Sendable {
            public var issuer: String
            public var id: String
            public var pem: String

            public init(issuer: String, id: String, pem: String) {
                self.issuer = issuer
                self.id = id
                self.pem = pem
            }
        }
    }
#endif
