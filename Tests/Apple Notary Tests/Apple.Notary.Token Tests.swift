#if HTTPClient
    import Apple_Notary
    @testable import Apple_Notary_HTTP_Client
    import Byte
    import IETF_RFC_4648
    import NIST_FIPS_186
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import Apple_Notary_Test_Support
    import Synchronization
    import Testing

    extension Apple.Notary.Token {
        @Suite
        struct Test {}
    }

    extension Apple.Notary.Token.Test {
        static let pem = """
            -----BEGIN PRIVATE KEY-----
            MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgQ/6kWy1/HTcwqlCd
            SN5U1kRPsd76iOfHXQmB8K8MxMehRANCAAQ7lowAFBH0T7rRnJ1lUvLJGIPjR2cS
            l859vNAnA2dCl0WskUWxBHq/EfQlffVuO0nTIZ6zlAl8UL5LLCHb73RW
            -----END PRIVATE KEY-----
            """

        static let key = Apple.Notary.Key(issuer: "issuer-1", id: "KEY1234567", pem: pem)

        @Test(.timeLimit(.minutes(1)))
        func `the token is three parts, with the key's id and the issuer, valid for twenty minutes`() throws {
            let token = try Apple.Notary.Token(key: Self.key, now: .seconds(1_000))
            let parts = token.compact.split(separator: ".").map(String.init)

            #expect(parts.count == 3)
            #expect(parts[0] == #"{"typ":"JWT","alg":"ES256","kid":"KEY1234567"}"#.utf8.map(Byte.init(_:)).base64.url.encoded(padding: .omitted))
            #expect(
                parts[1]
                    == #"{"iss":"issuer-1","iat":1000,"exp":2200,"aud":"appstoreconnect-v1"}"#.utf8.map(Byte.init(_:)).base64.url.encoded(padding: .omitted)
            )
        }

        @Test(.timeLimit(.minutes(1)))
        func `the signature is the raw r and s of ES256 over the first two parts, and the key's public key verifies it`() throws {
            let token = try Apple.Notary.Token(key: Self.key, now: .seconds(1_000))
            let parts = token.compact.split(separator: ".").map(String.init)
            let scalar = try Apple.Notary.Token.scalar(pem: Self.pem)
            let publicKey = try NIST.FIPS.`186`.ECDSA.P256.PrivateKey(rawRepresentation: scalar).publicKey
            let raw = try #require(String(parts[2]).base64.url.decoded()).map(\.bitPattern)
            let signature = try NIST.FIPS.`186`.ECDSA.P256.Signature(rawRepresentation: raw)

            #expect(raw.count == 64)
            #expect(publicKey.isValidSignature(signature, for: Array((parts[0] + "." + parts[1]).utf8)))
        }

        @Test(.timeLimit(.minutes(1)))
        func `a text that is not a PKCS 8 private key is refused`() {
            #expect(throws: Apple.Notary.Token.Error.key) {
                _ = try Apple.Notary.Token(key: .init(issuer: "i", id: "k", pem: "not a key"), now: .zero)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the client sends to appstoreconnect.apple.com with the token as bearer, and the router reads the request back`() async throws {
            // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
            let asked = Mutex<[HTTP.Router.Request]>([])
            let fake = Apple.Notary.API.holding()
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await HTTP.answer(request, with: fake)
            }
            let notary = Apple.Notary.API(over: try Apple.Notary.client(key: Self.key, now: .seconds(1_000), over: network))

            _ = try await notary.submissions.submit(.init(name: "App.zip", sha256: Apple.Notary.API.Test.Integration.digest))

            let request = try #require(asked.withLock { $0.first })
            let token = try Apple.Notary.Token(key: Self.key, now: .seconds(1_000))
            #expect(request.target.reference == "https://appstoreconnect.apple.com/notary/v2/submissions")
            #expect(request.headers[.authorization].first?.text == "Bearer " + token.compact)
        }
    }
#endif
