public import Apple_Notary
public import Interface_Test_Support

extension Apple.Notary.API {
    public static func served(_ api: Apple.Notary.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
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
