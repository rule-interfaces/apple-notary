#if Release
    public import Apple_Notary

    extension Apple.Notary.Notarization {
        @frozen public enum Failure: Swift.Error, Hashable, Sendable {
            case key
            case apple(Apple.Notary.Failure)
            case upload(String)
            case verdict(Apple.Notary.Submission.Status, log: String?)
            case timedOut(Apple.Notary.Submission.ID)
        }
    }
#endif
