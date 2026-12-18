public import IETF_RFC_9110

extension Apple.Notary {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case refused(Apple.Notary.Error?, IETF.RFC.`9110`.Status)
        case unreachable
        case unreadable
    }
}
