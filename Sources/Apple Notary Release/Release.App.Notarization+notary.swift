#if Release
    public import Apple_Notary
    import Apple_Notary_HTTP_Client
    import Byte
    internal import Dispatch
    public import File_System
    public import File_System_Interface
    public import Path
    public import Process
    public import Process_Interface
    public import Release_App
    import Synchronization

    extension Release.App.Notarization {
        /// Apple's notary service as release's notarization: `notarize` submits the archive and waits for Apple's verdict, and `staple` has `xcrun stapler` put the ticket on the app.
        ///
        /// The contract is synchronous and Apple's API is not, so `notarize` waits for its own task. Release's contract should be asynchronous; until then the caller must not be the only thread of the executor that runs the task.
        public static func notary(
            _ notarization: Apple.Notary.Notarization,
            reading: File.System.Reading,
            running: Process.Running,
            path: [Path::Path]
        ) -> Self {
            Self(
                ready: { _ in
                    do {
                        _ = try Apple.Notary.Token(key: notarization.key, now: notarization.now())
                        return nil
                    } catch {
                        return Apple.Notary.Notarization.Failure.key.description
                    }
                },
                notarize: { input throws(Release.App.Failure) in
                    let bytes: [Byte]
                    do {
                        bytes = try reading.bytes(at: input.archive)
                    } catch {
                        throw .init("could not read \(input.archive.string)")
                    }
                    let name = input.archive.string.split(separator: "/").last.map(Swift.String.init) ?? input.archive.string
                    let outcome = Self.blocking { () async -> Apple.Notary.Notarization.Failure? in
                        do throws(Apple.Notary.Notarization.Failure) {
                            try await notarization.notarize(bytes, named: name)
                            return nil
                        } catch {
                            return error
                        }
                    }
                    if let outcome { throw .init(outcome.description) }
                },
                staple: { input throws(Release.App.Failure) in
                    let configuration = Process.Spawn.Configuration(
                        executable: "/usr/bin/env",
                        arguments: ["PATH=\(path.map(\.string).joined(separator: ":"))", "xcrun", "stapler", "staple", input.app.string],
                        stdout: .pipe,
                        stderr: .pipe,
                        directory: nil
                    )
                    let output: Process.Output
                    do throws(Process.Error) {
                        output = try running(configuration)
                    } catch {
                        throw .init("xcrun stapler staple \(input.app.string) could not run: \(error)")
                    }
                    guard output.status == .exited(code: 0) else {
                        let said = Swift.String(decoding: (output.stderr ?? []) + (output.stdout ?? []), as: UTF8.self)
                        throw .init("xcrun stapler staple \(input.app.string) ended with \(output.status)\n\(said)")
                    }
                }
            )
        }

        static func blocking<Value: Sendable>(_ body: @escaping @Sendable () async -> Value) -> Value {
            let done = DispatchSemaphore(value: 0)
            let result = Mutex<Value?>(nil)
            Task.detached {
                let value = await body()
                result.withLock { $0 = value }
                done.signal()
            }
            done.wait()
            return result.withLock { $0 }!
        }
    }
#endif
