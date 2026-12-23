#if HTTPClient
    public import Apple_Notary
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_6750
    import IETF_RFC_9110

    extension Apple.Notary {
        public static func client(
            key: Apple.Notary.Key,
            now: Duration,
            over client: HTTP.Client
        ) throws(Apple.Notary.Token.Error) -> HTTP.Client {
            let token = try Apple.Notary.Token(key: key, now: now)
            let bearer: IETF.RFC.`6750`.Bearer
            do throws(IETF.RFC.`6750`.Bearer.Error) {
                bearer = try IETF.RFC.`6750`.Bearer(token: token.compact)
            } catch {
                throw .key
            }
            do throws(IETF.RFC.`9110`.Field.Error) {
                return
                    try client
                    .origin(IETF.RFC.`3986`.URI(unchecked: "https://appstoreconnect.apple.com"))
                    .bearer(bearer)
                    .header(IETF.RFC.`9110`.Field(name: .init(unchecked: "Accept"), value: .init(unchecked: "application/json")))
            } catch {
                throw .key
            }
        }
    }
#endif
