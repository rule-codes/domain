import Domain
import Testing

@Suite
struct `Domain.Error Tests` {

    @Test(arguments: [
        (Domain.Error.invalidFormat("a b"), "Invalid domain format: a b"),
        (.cannotCreateSubdomain, "Cannot create subdomain for this domain type"),
        (.conversionFailure("RFC 1035", to: "RFC 1123"), "Failed to convert from RFC 1035 to RFC 1123"),
        (.idnaConversionFailure("a label is empty"), "IDNA conversion failed: a label is empty"),
    ])
    func `each error says what failed`(_ error: Domain.Error, _ text: String) {
        #expect(error.description == text)
    }
}
