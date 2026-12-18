public import HTTP
public import HTTP_Router_Interface
public import Interface
public import JSON
import JSON_Macros

extension Apple.Notary {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"], inputAttributes: "@Coded(nulls: .omitted)")
    @frozen public struct Submissions: Submissions.Interface, Sendable {
        public protocol Interface {
            func submit(_ submission: Apple.Notary.Submission.Create) async throws(Apple.Notary.Failure) -> Apple.Notary.Submission.Receipt
            func report(id: Apple.Notary.Submission.ID) async throws(Apple.Notary.Failure) -> Apple.Notary.Submission.Report
            func log(id: Apple.Notary.Submission.ID) async throws(Apple.Notary.Failure) -> Apple.Notary.Submission.Log
        }
    }
}

extension Apple.Notary.Submissions: HTTP.Interface {}

extension Apple.Notary.Submissions.Submit.Input: JSON.Coded {}

extension Apple.Notary.Submissions.Report.Input: JSON.Coded {}

extension Apple.Notary.Submissions.Log.Input: JSON.Coded {}
