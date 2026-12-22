import Byte
public import Coder
public import HTTP
public import HTTP_Router
public import IETF_RFC_9110
import JSON

extension Apple.Notary.Failure {
    @frozen public struct Refusal: Sendable {
        public init() {}
    }
}

extension Apple.Notary.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = Apple.Notary.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Apple.Notary.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        let refusal: Apple.Notary.Error?
        do throws(JSON.Error) {
            refusal = try input.content.map { content throws(JSON.Error) in try Apple.Notary.Error.coder.parse(content.span) }
        } catch {
            refusal = nil
        }
        input.content = nil
        return .refused(refusal, input.status)
    }

    public func serialize(_ output: Apple.Notary.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .refused(let error, let status) = output else { throw .unprintable }
        buffer.status = status
        buffer.headers.remove(.contentType)
        guard let error else {
            buffer.content = nil
            return
        }
        var text: [UInt8] = []
        do throws(JSON.Error) {
            try Apple.Notary.Error.coder.serialize(error, into: &text)
        } catch {
            throw .unprintable
        }
        buffer.headers.append(HTTP.Field(name: .contentType, value: .init(unchecked: "application/json")))
        buffer.content = text.map(Byte.init(bitPattern:))
    }
}

extension Apple.Notary.Failure.Refusal: Swift.Equatable {}
extension Apple.Notary.Failure.Refusal: Swift.Hashable {}
