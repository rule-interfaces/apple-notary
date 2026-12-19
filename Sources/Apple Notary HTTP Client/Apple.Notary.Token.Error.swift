#if HTTPClient
    public import Apple_Notary

    extension Apple.Notary.Token {
        @frozen public enum Error: Swift.Error, Hashable, Sendable {
            case key
        }
    }
#endif
