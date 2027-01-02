public import Apple_Notary

extension Apple.Notary.API {
    public enum Laws {}
}

extension Apple.Notary.API.Laws {
    public static func reads(_ call: Apple.Notary.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Apple.Notary.API.router)
    }
}
