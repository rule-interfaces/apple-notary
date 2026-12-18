public import Apple_Notary

extension Apple.Notary.API {
    public static func served(_ api: Apple.Notary.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
