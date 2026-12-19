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
                    // SAFETY: a lock because the task that notarizes and the thread that waits for it share the one failure; the semaphore orders the two.
                    let outcome = Mutex<Apple.Notary.Notarization.Failure?>(nil)
                    Self.blocking {
                        do throws(Apple.Notary.Notarization.Failure) {
                            try await notarization.notarize(bytes, named: name)
                        } catch {
                            outcome.withLock { $0 = error }
                        }
                    }
                    if let failure = outcome.withLock({ $0 }) { throw .init(failure.description) }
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

        static func blocking(_ body: @escaping @Sendable () async -> Void) {
            let done = DispatchSemaphore(value: 0)
            let work = Task {
                await body()
                done.signal()
            }
            done.wait()
            work.cancel()
        }
    }
#endif
