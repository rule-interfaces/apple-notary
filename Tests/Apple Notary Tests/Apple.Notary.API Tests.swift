import Apple_Notary
import Apple_Notary_Test_Support
import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import Interface_Test_Support
import NIST_FIPS_180_4
import Testing

extension Apple.Notary.API {
    @Suite
    struct Test {
        @Suite
        struct Integration {}
    }
}

extension Apple.Notary.API.Test {
    static func body(_ request: HTTP.Router.Request) -> String {
        String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
    }

    static func request(_ call: Apple.Notary.API.Call) throws -> HTTP.Router.Request {
        try Apple.Notary.API.router.request(for: call)
    }
}

extension Apple.Notary.API.Test.Integration {
    static let digest = NIST.FIPS.`180`.`4`.Digest(bytes: [Byte](repeating: Byte(bitPattern: 0xab), count: 32))

    @Test(.timeLimit(.minutes(1)))
    func `a submission is POST /notary/v2/submissions with its name and digest as JSON`() throws {
        let call = Apple.Notary.API.Call.submissions(.submit(.init(name: "App.zip", sha256: Self.digest)))
        let request = try Apple.Notary.API.Test.request(call)

        #expect(request.method == .post)
        #expect(request.target.reference == "/notary/v2/submissions")
        #expect(Apple.Notary.API.Test.body(request) == #"{"submissionName":"App.zip","sha256":"\#(Self.digest.hex)"}"#)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a status is GET /notary/v2/submissions/{id} and its log is GET .../logs`() throws {
        let report = try Apple.Notary.API.Test.request(.submissions(.report(id: "abc")))
        let log = try Apple.Notary.API.Test.request(.submissions(.log(id: "abc")))

        #expect(report.method == .get)
        #expect(report.target.reference == "/notary/v2/submissions/abc")
        #expect(log.method == .get)
        #expect(log.target.reference == "/notary/v2/submissions/abc/logs")
    }

    @Test(.timeLimit(.minutes(1)))
    func `the router reads each request back as the call that printed it`() throws {
        for call in [
            Apple.Notary.API.Call.submissions(.submit(.init(name: "App.zip", sha256: Self.digest))),
            .submissions(.report(id: "abc")),
            .submissions(.log(id: "abc")),
        ] {
            let request = try Apple.Notary.API.Test.request(call)
            #expect(try Apple.Notary.API.router.call(for: request) == call)
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `the served fake answers a submission with Apple's JSON and refuses an unknown id with 404`() async throws {
        let submitted = Interface::Interface.Recording<Apple.Notary.Submission.Create>()
        let serve = Apple.Notary.API.served(.holding(submitted, statuses: [.rejected]))

        let sent = await serve(try Apple.Notary.API.Test.request(.submissions(.submit(.init(name: "App.zip", sha256: Self.digest)))))
        #expect(sent.status == .ok)
        #expect(submitted.calls == [.init(name: "App.zip", sha256: Self.digest)])

        let report = await serve(try Apple.Notary.API.Test.request(.submissions(.report(id: "submission-1"))))
        let text = String(decoding: (report.content ?? []).map(\.bitPattern), as: UTF8.self)
        #expect(text.contains(#""status":"Rejected""#))

        let missing = await serve(try Apple.Notary.API.Test.request(.submissions(.report(id: "nope"))))
        #expect(missing.status == .notFound)
    }

    @Test(.timeLimit(.minutes(1)))
    func `a report gives its submission, its status and its name`() async throws {
        let report = try await Apple.Notary.API.holding(statuses: [.rejected]).submissions.report(id: "submission-1")

        #expect(report.id == "submission-1")
        #expect(report.status == .rejected)
        #expect(report.name == "App.zip")
    }

    @Test
    func `a status is the word Apple sends`() {
        let status: Apple.Notary.Submission.Status = "Invalid"

        #expect(status == .invalid)
        #expect(status.isFinished)
    }
}
