public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON

extension Apple.Notary.Submissions.Log: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "notary/v2/submissions"
        \.id
        "logs"
    }
}
