#if Release
    import Apple_Notary
    import Apple_Notary_HTTP_Client
    import Apple_Notary_Release
    import Apple_Notary_Test_Support
    import Byte
    import FIPS_180_4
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
            let requests = Mutex<[HTTP.Router.Request]>([])

            func to(host: Swift.String) -> [HTTP.Router.Request] {
                requests.withLock { $0.filter { $0.target.reference?.contains(host) == true } }
            }
        }

        final class Count: Sendable {
            let value = Mutex(0)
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
                sleep: { _ in slept.value.withLock { $0 += 1 } }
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
            #expect(upload.target.reference == "https://notary-submissions.s3.us-west-2.amazonaws.com/prod/submission-1")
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
            #expect(text.contains(#""sha256":"\#(NIST.FIPS.`180`.`4`.SHA256.digest(Self.bytes).hex)""#))
        }

        @Test(.timeLimit(.minutes(1)))
        func `it looks again after the interval while Apple is still working`() async throws {
            let wire = Wire()
            let slept = Count()

            try await Self.notarization(wire, statuses: [.inProgress, .inProgress, .accepted], slept: slept).notarize(Self.bytes, named: "App.zip")

            #expect(slept.value.withLock { $0 } == 2)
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
        func `the contract notarizes an archive it reads and staples with xcrun`() throws {
            let wire = Wire()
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
            try contract.notarize(path)
            try contract.staple("/tmp/App.app")

            #expect(wire.to(host: "amazonaws.com").count == 1)
            #expect(commands.withLock { $0 } == [["PATH=/usr/bin", "xcrun", "stapler", "staple", "/tmp/App.app"]])
        }

        @Test(.timeLimit(.minutes(1)))
        func `a failed stapler is a failure with what it said`() {
            let contract = Release.App.Notarization.notary(
                Self.notarization(Wire()),
                reading: .system,
                running: Process.Running { _ in Process.Output(status: .exited(code: 65), stdout: [], stderr: Array("no ticket".utf8)) },
                path: []
            )

            #expect(throws: Release.App.Failure.self) { try contract.staple("/tmp/App.app") }
        }
    }
#endif
