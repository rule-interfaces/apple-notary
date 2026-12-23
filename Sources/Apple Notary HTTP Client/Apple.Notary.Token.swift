#if HTTPClient
    internal import Byte
    internal import NIST_FIPS_186_5
    internal import IETF_RFC_5915
    internal import IETF_RFC_5958
    internal import IETF_RFC_7468
    internal import IETF_RFC_7515
    internal import IETF_RFC_7518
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
            let claims = #"{"iss":"\#(key.issuer)","iat":\#(issued),"exp":\#(issued + Self.lifetime),"aud":"appstoreconnect-v1"}"#
            let private_ = try Self.scalar(pem: key.pem)
            do {
                let signer = IETF.RFC.`7518`.Signer(try NIST.FIPS.`186-5`.ECDSA.P256.PrivateKey(rawRepresentation: private_))
                let header = try IETF.RFC.`7515`.Header(algorithm: signer.algorithm.description, identifier: key.id, type: "JWT")
                self.init(compact: try IETF.RFC.`7515`.JWS(header: header, payload: [Byte](utf8: claims)).signed(by: signer).description)
            } catch {
                throw .key
            }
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
