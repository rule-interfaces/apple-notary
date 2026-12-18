public import Apple_Notary
public import Interface_Test_Support
import Synchronization

extension Apple.Notary.Submissions {
    /// An in-memory notary: it takes each submission, answers its status from `statuses` in turn (the last one repeats), and refuses an id it does not hold with `404`.
    public static func holding(
        _ submitted: Interface::Interface.Recording<Apple.Notary.Submission.Create> = .init(),
        statuses: [Apple.Notary.Submission.Status] = [.accepted],
        log: String = "https://notary.example.com/log.json"
    ) -> Self {
        let looked = Mutex(0)
        return Self(
            submit: { input throws(Apple.Notary.Failure) in
                guard !input.submission.name.isEmpty, !input.submission.sha256.isEmpty else {
                    throw .refused(Apple.Notary.Error(errors: [Apple.Notary.Error.Detail(code: "INVALID", title: "Invalid submission")]), .badRequest)
                }
                submitted.record(input.submission)
                return Apple.Notary.Submission.Receipt(
                    data: .init(
                        id: Apple.Notary.Submission.ID(rawValue: "submission-\(submitted.calls.count)"),
                        attributes: Apple.Notary.Upload(
                            accessKeyID: "ASIA",
                            secretAccessKey: "secret",
                            sessionToken: "token",
                            bucket: "notary-submissions",
                            object: "prod/submission-\(submitted.calls.count)"
                        )
                    )
                )
            },
            report: { input throws(Apple.Notary.Failure) in
                guard input.id.rawValue.hasPrefix("submission-") else {
                    throw .refused(Apple.Notary.Error(errors: [Apple.Notary.Error.Detail(code: "NOT_FOUND", title: "Not found")]), .notFound)
                }
                let index = looked.withLock { count in
                    defer { count += 1 }
                    return count
                }
                let status = statuses.isEmpty ? .accepted : statuses[min(index, statuses.count - 1)]
                return Apple.Notary.Submission.Report(
                    data: .init(id: input.id, attributes: .init(status: status, name: "App.zip"))
                )
            },
            log: { input throws(Apple.Notary.Failure) in
                guard input.id.rawValue.hasPrefix("submission-") else {
                    throw .refused(Apple.Notary.Error(errors: [Apple.Notary.Error.Detail(code: "NOT_FOUND", title: "Not found")]), .notFound)
                }
                return Apple.Notary.Submission.Log(data: .init(id: input.id, attributes: .init(address: log)))
            }
        )
    }
}

extension Apple.Notary.API {
    public static func holding(
        _ submitted: Interface::Interface.Recording<Apple.Notary.Submission.Create> = .init(),
        statuses: [Apple.Notary.Submission.Status] = [.accepted]
    ) -> Self {
        Self(submissions: .holding(submitted, statuses: statuses))
    }
}
