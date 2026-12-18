public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Apple.Notary {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var submissions: Apple.Notary.Submissions { get }
        }
    }
}

extension Apple.Notary.API: HTTP.Interface {}
