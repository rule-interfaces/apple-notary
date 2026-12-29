# apple-notary

An unofficial interface for the Apple API. Not affiliated with or endorsed by Apple.

Apple's notary web API, for Swift

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/apple-notary", branch: "main")`
- `.product(name: "Apple Notary", package: "apple-notary")`
- `.product(name: "Apple Notary HTTP Client", package: "apple-notary")`, which needs `traits: ["HTTPClient"]` on the `.package` line
- `.product(name: "Apple Notary Release", package: "apple-notary")`, which needs `traits: ["Release"]` on the `.package` line
- `.product(name: "Apple Notary Test Support", package: "apple-notary")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Apple Notary` (library)
- `Apple Notary HTTP Client` (library)
- `Apple Notary Release` (library)
- `Apple Notary Test Support` (library)

## Traits

- `HTTPClient`
- `Release`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Apple_Notary

- `Apple.Notary` (enum)
- `Apple.Notary.API` (struct)
- `Apple.Notary.API.Interface` (protocol)
- `Apple.Notary.Error` (struct)
- `Apple.Notary.Error.Detail` (struct)
- `Apple.Notary.Failure` (enum)
- `Apple.Notary.Failure.Refusal` (struct)
- `Apple.Notary.Failure.Refusal.Body` (typealias)
- `Apple.Notary.Failure.Refusal.Buffer` (typealias)
- `Apple.Notary.Failure.Refusal.Failure` (typealias)
- `Apple.Notary.Failure.Refusal.Input` (typealias)
- `Apple.Notary.Failure.Refusal.Output` (typealias)
- `Apple.Notary.Submission` (enum)
- `Apple.Notary.Submission.Create` (struct)
- `Apple.Notary.Submission.ID` (struct)
- `Apple.Notary.Submission.Log` (struct)
- `Apple.Notary.Submission.Log.Attributes` (struct)
- `Apple.Notary.Submission.Log.Resource` (struct)
- `Apple.Notary.Submission.Receipt` (struct)
- `Apple.Notary.Submission.Receipt.Resource` (struct)
- `Apple.Notary.Submission.Report` (struct)
- `Apple.Notary.Submission.Report.Attributes` (struct)
- `Apple.Notary.Submission.Report.Resource` (struct)
- `Apple.Notary.Submission.Status` (struct)
- `Apple.Notary.Submissions` (struct)
- `Apple.Notary.Submissions.Interface` (protocol)
- `Apple.Notary.Upload` (struct)

### Apple_Notary_HTTP_Client

- `Apple.Notary.Key` (struct)
- `Apple.Notary.Token` (struct)
- `Apple.Notary.Token.Error` (enum)

### Apple_Notary_Release

- `Apple.Notary.Notarization` (struct)
- `Apple.Notary.Notarization.Failure` (enum)

## Operations

### `Apple.Notary.Submissions`

- `submit(_:)`: `POST /notary/v2/submissions`
- `report(id:)`: `GET /notary/v2/submissions/{id}`
- `log(id:)`: `GET /notary/v2/submissions/{id}/logs`
