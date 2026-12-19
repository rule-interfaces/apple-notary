import Coder_Macros
public import FIPS_180_4_Digest
public import JSON
public import JSON_Macros

extension Apple.Notary.Submission {
    @Coded(nulls: .omitted)
    @frozen public struct Create: JSON.Coded, Hashable, Sendable {
        @Named("submissionName")
        public var name: String
        public var sha256: NIST.FIPS.`180`.`4`.Digest

        public init(name: String, sha256: NIST.FIPS.`180`.`4`.Digest) {
            self.name = name
            self.sha256 = sha256
        }
    }
}
