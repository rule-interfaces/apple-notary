#if Release
    import Amazon_S3
    public import Apple_Notary
    public import Apple_Notary_HTTP_Client
    import Amazon_S3_HTTP_Client
    import Amazon_Signature
    public import Byte
    import NIST_FIPS_180_4
    import NIST_FIPS_180_4_Digest
    import HTTP_Client_Interface
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_1123
    import IETF_RFC_3986
    import IETF_RFC_9110

    extension Apple.Notary {
        public struct Notarization: Sendable {
            public var key: Apple.Notary.Key
            public var network: HTTP.Client
            public var now: @Sendable () -> Duration
            public var interval: Duration
            public var timeout: Duration
            public var sleep: @Sendable (Duration) async throws(CancellationError) -> Void

            public init(
                key: Apple.Notary.Key,
                network: HTTP.Client,
                now: @escaping @Sendable () -> Duration,
                interval: Duration = .seconds(15),
                timeout: Duration = .seconds(3 * 3600),
                sleep: @escaping @Sendable (Duration) async throws(CancellationError) -> Void = { duration throws(CancellationError) in
                    do {
                        try await ContinuousClock().sleep(for: duration)
                    } catch {
                        throw CancellationError()
                    }
                }
            ) {
                self.key = key
                self.network = network
                self.now = now
                self.interval = interval
                self.timeout = timeout
                self.sleep = sleep
            }
        }
    }

    extension Apple.Notary.Notarization {
        static let region = "us-west-2"

        public func notarize(_ archive: [Byte], named name: String) async throws(Apple.Notary.Notarization.Failure) {
            let notary = try api()
            let receipt: Apple.Notary.Submission.Receipt
            do throws(Apple.Notary.Failure) {
                let digest = NIST.FIPS.`180`.`4`.SHA256.digest(archive)
                receipt = try await notary.submissions.submit(.init(name: name, sha256: digest))
            } catch {
                throw .apple(error)
            }
            try await upload(archive, to: receipt.upload)
            try await await_(receipt.id, on: notary)
        }

        func api() throws(Apple.Notary.Notarization.Failure) -> Apple.Notary.API {
            do {
                return Apple.Notary.API(over: try Apple.Notary.client(key: key, now: now(), over: network))
            } catch {
                throw .key
            }
        }

        func upload(_ archive: [Byte], to upload: Apple.Notary.Upload) async throws(Apple.Notary.Notarization.Failure) {
            let bucket: Amazon.S3.Bucket
            do {
                bucket = Amazon.S3.Bucket(name: upload.bucket, host: try IETF.RFC.`1123`.Domain("s3.\(Self.region).amazonaws.com"), region: Self.region)
            } catch {
                throw .upload("Apple named the bucket \(upload.bucket), which is not a host name")
            }
            let token = IETF.RFC.`9110`.Field(name: .init(unchecked: "x-amz-security-token"), value: .init(unchecked: upload.sessionToken))
            let client = Amazon.S3.client(
                bucket: bucket,
                credential: Amazon.Signature.Credential(id: upload.accessKeyID, secret: upload.secretAccessKey),
                now: { Int(now().components.seconds) },
                over: network
            )
            .prepared { request throws(HTTP.Client.Error) in
                var request = request
                request.headers.remove(token.name)
                request.headers.append(token)
                return request
            }
            do throws(Amazon.S3.Failure) {
                try await Amazon.S3.API(over: client).objects.write(archive, to: Amazon.S3.Key(rawValue: upload.object))
            } catch {
                throw .upload("Amazon did not take the archive: \(error)")
            }
        }

        func await_(_ id: Apple.Notary.Submission.ID, on notary: Apple.Notary.API) async throws(Apple.Notary.Notarization.Failure) {
            var waited: Duration = .zero
            while true {
                let report: Apple.Notary.Submission.Report
                do throws(Apple.Notary.Failure) {
                    report = try await notary.submissions.report(id: id)
                } catch {
                    throw .apple(error)
                }
                if report.status == .accepted { return }
                if report.status.isFinished {
                    throw .verdict(report.status, log: await log(of: id, on: notary))
                }
                guard waited < timeout else { throw .timedOut(id) }
                do {
                    try await sleep(interval)
                } catch {
                    throw .timedOut(id)
                }
                waited += interval
            }
        }

        func log(of id: Apple.Notary.Submission.ID, on notary: Apple.Notary.API) async -> String? {
            do {
                let address = try await notary.submissions.log(id: id).address
                let request = IETF.RFC.`9110`.Message.Request<[Byte]>(method: .get, target: .resource(IETF.RFC.`3986`.URI(unchecked: address)))
                let response = try await network.send(request)
                guard response.status == .ok else { return nil }
                return String(decoding: (response.content ?? []).map(\.bitPattern), as: UTF8.self)
            } catch {
                return nil
            }
        }
    }

    extension Apple.Notary.Notarization.Failure: CustomStringConvertible {
        public var description: String {
            switch self {
            case .key:
                "the App Store Connect API key is not the text of a P-256 private key"

            case .apple(.refused(let error, let status)):
                "Apple refused the request with \(status): " + (error?.errors.map { [$0.title, $0.detail].compactMap { $0 }.joined(separator: ": ") }.joined(separator: "; ") ?? "no reason given")

            case .apple(.unreachable):
                "Apple's notary service could not be reached"

            case .apple(.unreadable):
                "Apple's notary service gave an answer that does not read"

            case .upload(let reason):
                reason

            case .verdict(let status, let log):
                "Apple's notary service ended with \(status)" + (log.map { "\n\($0)" } ?? "")

            case .timedOut(let id):
                "Apple gave no verdict on submission \(id) in time"
            }
        }
    }
#endif
