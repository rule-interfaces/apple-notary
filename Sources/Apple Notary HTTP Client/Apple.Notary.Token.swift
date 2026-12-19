#if HTTPClient
    internal import Byte
    internal import NIST_FIPS_186_5
    internal import IETF_RFC_4648
    internal import IETF_RFC_5915
    internal import IETF_RFC_5958
    internal import IETF_RFC_7468
    internal import ISO_8825
    public import Apple_Notary

    extension Apple.Notary {
        public struct Token: Hashable, Sendable {
            public let compact: String

            public init(compact: String) {
                self.compact = compact
            }
        }
    }

    extension Apple.Notary.Token {
        public static let lifetime: Int = 1200

        public init(key: Apple.Notary.Key, now: Duration) throws(Apple.Notary.Token.Error) {
            let issued = Int(now.components.seconds)
            let header = #"{"alg":"ES256","kid":"\#(key.id)","typ":"JWT"}"#
            let claims = #"{"iss":"\#(key.issuer)","iat":\#(issued),"exp":\#(issued + Self.lifetime),"aud":"appstoreconnect-v1"}"#
            let signing = [Byte](utf8: header).base64.url.encoded() + "." + [Byte](utf8: claims).base64.url.encoded()
            let private_ = try Self.scalar(pem: key.pem)
            let signature: [UInt8]
            do {
                signature = try NIST.FIPS.`186`.`5`.ECDSA.P256.PrivateKey(rawRepresentation: private_)
                    .signature(for: Array(signing.utf8)).rawRepresentation
            } catch {
                throw .key
            }
            self.init(compact: signing + "." + signature.map(Byte.init(_:)).base64.url.encoded())
        }

        static func scalar(pem: String) throws(Apple.Notary.Token.Error) -> [UInt8] {
            do {
                let message = try IETF.RFC.`7468`.Message(ascii: pem)
                guard message.label == .privateKey else { throw Apple.Notary.Token.Error.key }
                let info = try IETF.RFC.`5958`.OneAsymmetricKey(derEncoded: message.contents)
                let curve = try IETF.RFC.`5915`.ECPrivateKey(derEncoded: info.privateKey)
                return curve.privateKey
            } catch {
                throw .key
            }
        }
    }
#endif
