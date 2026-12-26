#if Release
    import Apple_Notary
    import Apple_Notary_HTTP_Client
    @testable import Apple_Notary_Release
    import Apple_Notary_Test_Support
    import Byte
    import NIST_FIPS_180
    import File_System
    import File_System_Interface
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import IETF_RFC_9110
    import Interface_Test_Support
    import Path
    import Process
    import Process_Interface
    import Release_App
    import Synchronization
    import Testing

    extension Apple.Notary.Notarization {
        @Suite
        struct Test {}
    }

    extension Apple.Notary.Notarization.Test {
        final class Wire: Sendable {
            // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
            let requests = Mutex<[HTTP.Router.Request]>([])

            func to(host: Swift.String) -> [HTTP.Router.Request] {
                requests.withLock { $0.filter { $0.target.reference?.contains(host) == true } }
            }
        }

        final class Count: Sendable {
            let value = Atomic<Int>(0)
        }

        static let bytes: [Byte] = Array("archive".utf8).map(Byte.init(bitPattern:))

        static func notarization(
            _ wire: Wire,
            statuses: [Apple.Notary.Submission.Status] = [.accepted],
            timeout: Duration = .seconds(60),
            slept: Count = Count()
        ) -> Apple.Notary.Notarization {
            let submitted = Interface::Interface.Recording<Apple.Notary.Submission.Create>()
            let apple = Apple.Notary.API.holding(submitted, statuses: statuses)
            let network = HTTP.Client.answered { request in
                wire.requests.withLock { $0.append(request) }
                let reference = request.target.reference ?? ""
                if reference.contains("appstoreconnect.apple.com") {
                    return await HTTP.answer(request, with: apple)
                }
                if reference.contains("amazonaws.com") {
                    return HTTP.Router.Response(status: .ok, headers: [], content: [])
                }
                return HTTP.Router.Response(status: .ok, headers: [], content: Array("{\"issues\":[\"bad\"]}".utf8).map(Byte.init(bitPattern:)))
            }
            return Apple.Notary.Notarization(
                key: Apple.Notary.Token.Test.key,
                network: network,
                now: { .seconds(1_000) },
                interval: .seconds(15),
                timeout: timeout,
                sleep: { _ in slept.value.add(1, ordering: .sequentiallyConsistent) }
            )
        }

        @Test(.timeLimit(.minutes(1)))
        func `an accepted archive is submitted with its name and digest, then written to the object Apple names with the session token signed`() async throws {
            let wire = Wire()

            try await Self.notarization(wire).notarize(Self.bytes, named: "App.zip")

            let submission = try #require(wire.to(host: "/notary/v2/submissions").first)
            #expect(submission.method == .post)
            let text = Swift.String(decoding: (submission.content ?? []).map(\.bitPattern), as: UTF8.self)
            #expect(text.contains(#""submissionName":"App.zip""#))
            let upload = try #require(wire.to(host: "amazonaws.com").first)
            #expect(upload.method == .put)
            #expect(upload.target.reference == "https://notary-submissions.s3.us-west-2.amazonaws.com/prod/submission-1?x-id=PutObject")
            #expect(upload.headers[.init(unchecked: "x-amz-security-token")].first?.text == "token")
            let authorization = try #require(upload.headers[.authorization].first?.text)
            #expect(authorization.contains("x-amz-security-token"))
            #expect(upload.content?.map(\.bitPattern) == Self.bytes.map(\.bitPattern))
        }

        @Test(.timeLimit(.minutes(1)))
        func `the submission's digest is the SHA-256 of the archive`() async throws {
            let wire = Wire()

            try await Self.notarization(wire).notarize(Self.bytes, named: "App.zip")

            let submission = try #require(wire.to(host: "/notary/v2/submissions").first)
            let text = Swift.String(decoding: (submission.content ?? []).map(\.bitPattern), as: UTF8.self)
            #expect(text.contains(#""sha256":"\#(NIST.FIPS.`180`.SHA256.digest(Self.bytes).hex)""#))
        }

        @Test(.timeLimit(.minutes(1)))
        func `it looks again after the interval while Apple is still working`() async throws {
            let wire = Wire()
            let slept = Count()

            try await Self.notarization(wire, statuses: [.inProgress, .inProgress, .accepted], slept: slept).notarize(Self.bytes, named: "App.zip")

            #expect(slept.value.load(ordering: .sequentiallyConsistent) == 2)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a rejected archive fails with the verdict and the developer log`() async throws {
            let wire = Wire()

            await #expect(throws: Apple.Notary.Notarization.Failure.verdict(.rejected, log: "{\"issues\":[\"bad\"]}")) {
                try await Self.notarization(wire, statuses: [.rejected]).notarize(Self.bytes, named: "App.zip")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `no verdict within the timeout fails with the submission's id`() async throws {
            let wire = Wire()

            await #expect(throws: Apple.Notary.Notarization.Failure.timedOut("submission-1")) {
                try await Self.notarization(wire, statuses: [.inProgress], timeout: .seconds(30)).notarize(Self.bytes, named: "App.zip")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the contract notarizes an archive it reads and staples with xcrun`() async throws {
            let wire = Wire()
            // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
            let commands = Mutex<[[Swift.String]]>([])
            let path: Path::Path = "/tmp/apple-notary-notarization-test.zip"
            try File.System.Writing.system.write(Self.bytes, to: path, intermediates: .created, options: .init())
            defer { try? File.System.Writing.system.delete(at: path, contents: .deleted) }
            let contract = Release.App.Notarization.notary(
                Self.notarization(wire),
                reading: .system,
                running: Process.Running { input in
                    commands.withLock { $0.append(input.configuration.arguments) }
                    return Process.Output(status: .exited(code: 0), stdout: [], stderr: [])
                },
                path: ["/usr/bin"]
            )

            #expect(contract.ready() == nil)
            try await contract.notarize(path)
            try await contract.staple("/tmp/App.app")

            #expect(wire.to(host: "amazonaws.com").count == 1)
            #expect(commands.withLock { $0 } == [["PATH=/usr/bin", "xcrun", "stapler", "staple", "/tmp/App.app"]])
        }

        @Test(.timeLimit(.minutes(1)))
        func `a failed stapler is a failure with what it said`() async {
            let contract = Release.App.Notarization.notary(
                Self.notarization(Wire()),
                reading: .system,
                running: Process.Running { _ in Process.Output(status: .exited(code: 65), stdout: [], stderr: Array("no ticket".utf8)) },
                path: []
            )

            await #expect(throws: Release.App.Failure.self) { try await contract.staple("/tmp/App.app") }
        }

        static func failing(
            _ answer: @escaping @Sendable (HTTP.Router.Request) async throws(HTTP.Client.Error) -> HTTP.Router.Response
        ) -> Apple.Notary.Notarization {
            Apple.Notary.Notarization(
                key: Apple.Notary.Token.Test.key,
                network: HTTP.Client { request throws(HTTP.Client.Error) in try await answer(request) },
                now: { .seconds(1_000) }
            )
        }

        @Test(.timeLimit(.minutes(1)))
        func `a refused submission fails with Apple's reason and says it`() async throws {
            let failure = await #expect(throws: Apple.Notary.Notarization.Failure.self) {
                try await Self.notarization(Wire()).notarize(Self.bytes, named: "")
            }

            let refused = Apple.Notary.Error(errors: [.init(code: "INVALID", title: "Invalid submission")])
            #expect(failure == .apple(.refused(refused, .badRequest)))
            #expect(failure?.description.hasSuffix(": Invalid submission") == true)
        }

        @Test
        func `a refusal without a reason says that none was given`() {
            let failure = Apple.Notary.Notarization.Failure.apple(.refused(nil, .forbidden))

            #expect(failure.description.hasSuffix("no reason given"))
        }

        @Test(.timeLimit(.minutes(1)))
        func `a service that cannot be reached fails as unreachable`() async {
            let notarization = Self.failing { _ throws(HTTP.Client.Error) in throw .unreachable }

            await #expect(throws: Apple.Notary.Notarization.Failure.apple(.unreachable)) {
                try await notarization.notarize(Self.bytes, named: "App.zip")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an answer that does not read fails as unreadable`() async {
            let notarization = Self.failing { _ throws(HTTP.Client.Error) in
                HTTP.Router.Response(status: .ok, headers: [], content: Array("not JSON".utf8).map(Byte.init(bitPattern:)))
            }

            await #expect(throws: Apple.Notary.Notarization.Failure.apple(.unreadable)) {
                try await notarization.notarize(Self.bytes, named: "App.zip")
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `without a sleep of its own it waits on the clock between looks`() async throws {
            var notarization = Apple.Notary.Notarization(
                key: Apple.Notary.Token.Test.key,
                network: Self.notarization(Wire(), statuses: [.inProgress, .accepted]).network,
                now: { .seconds(1_000) }
            )
            notarization.interval = .milliseconds(1)

            try await notarization.notarize(Self.bytes, named: "App.zip")
        }

        @Test(.timeLimit(.minutes(1)))
        func `a log answered without content is empty`() async throws {
            let notarization = Self.notarization(Wire())
            let logless = Self.failing { request throws(HTTP.Client.Error) in
                if (request.target.reference ?? "").contains("appstoreconnect.apple.com") {
                    return try await notarization.network.send(request)
                }
                return HTTP.Router.Response(status: .ok, headers: [], content: nil)
            }

            #expect(await logless.log(of: "submission-1", on: try logless.api())?.isEmpty == true)
        }

        @Test
        func `a verdict without a log says only the status`() {
            let failure = Apple.Notary.Notarization.Failure.verdict(.invalid, log: nil)

            #expect(failure.description.hasSuffix("ended with Invalid"))
        }

        @Test(.timeLimit(.minutes(1)))
        func `the contract fails with the verdict, and with a stapler that said nothing`() async throws {
            let path: Path::Path = "/tmp/apple-notary-rejected-test.zip"
            try File.System.Writing.system.write(Self.bytes, to: path, intermediates: .created, options: .init())
            defer { try? File.System.Writing.system.delete(at: path, contents: .deleted) }
            let contract = Release.App.Notarization.notary(
                Self.notarization(Wire(), statuses: [.rejected]),
                reading: .system,
                running: Process.Running { _ in Process.Output(status: .exited(code: 65), stdout: nil, stderr: nil) },
                path: []
            )

            await #expect(throws: Release.App.Failure.self) { try await contract.notarize(path) }
            await #expect(throws: Release.App.Failure.self) { try await contract.staple("/tmp/App.app") }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the contract fails a refused notarization with Apple's reason`() async throws {
            let path: Path::Path = "/tmp/apple-notary-refused-test.zip"
            try File.System.Writing.system.write(Self.bytes, to: path, intermediates: .created, options: .init())
            defer { try? File.System.Writing.system.delete(at: path, contents: .deleted) }
            let contract = Release.App.Notarization.notary(
                Self.failing { _ throws(HTTP.Client.Error) in
                    HTTP.Router.Response(
                        status: .badRequest,
                        headers: [],
                        content: Array(#"{"errors":[{"code":"INVALID","title":"Invalid submission"}]}"#.utf8).map(Byte.init(bitPattern:))
                    )
                },
                reading: .system,
                running: Process.Running { _ in Process.Output(status: .exited(code: 0), stdout: [], stderr: []) },
                path: []
            )

            let failure = await #expect(throws: Release.App.Failure.self) { try await contract.notarize(path) }

            #expect(failure?.description == "Apple refused the request with \(HTTP.Status.badRequest): Invalid submission")
        }

        @Test(.timeLimit(.minutes(1)))
        func `a cancelled call to the contract ends while Apple is still working`() async throws {
            let path: Path::Path = "/tmp/apple-notary-cancelled-test.zip"
            try File.System.Writing.system.write(Self.bytes, to: path, intermediates: .created, options: .init())
            defer { try? File.System.Writing.system.delete(at: path, contents: .deleted) }
            let contract = Release.App.Notarization.notary(
                Apple.Notary.Notarization(
                    key: Apple.Notary.Token.Test.key,
                    network: Self.notarization(Wire(), statuses: [.inProgress]).network,
                    now: { .seconds(1_000) }
                ),
                reading: .system,
                running: Process.Running { _ in Process.Output(status: .exited(code: 0), stdout: [], stderr: []) },
                path: []
            )

            let call = Task { try await contract.notarize(path) }
            call.cancel()
            let failure = await #expect(throws: Release.App.Failure.self) { try await call.value }

            #expect(failure?.description == "Apple gave no verdict on submission submission-1 in time")
        }
    }
#endif
