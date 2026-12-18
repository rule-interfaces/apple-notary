public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON

extension Apple.Notary.Submissions.Submit: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "notary/v2/submissions"
        HTTP.Body.json(Apple.Notary.Submission.Create.self)
    }
}
