#if Release
    public import Apple_Notary
    import Apple_Notary_HTTP_Client
    import Byte
    public import File_System
    public import File_System_Interface
    public import Path
    public import Process
    public import Process_Interface
    public import Release_App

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
                    let name = Swift.String(input.archive.string.split(separator: "/").suffix(1).joined())
                    do throws(Apple.Notary.Notarization.Failure) {
                        try await notarization.notarize(bytes, named: name)
                    } catch {
                        throw .init(error.description)
                    }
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
    }
#endif
