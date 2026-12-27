import Testing

@testable import Domain

@Suite
struct `Domain+IDNA Tests` {

    @Test
    func `an ASCII domain converts to itself`() throws {
        let domain = try Domain("example.com")

        let ascii = try Domain(ascii: domain)

        #expect(ascii == domain)
    }

    @Test
    func `a domain with an A-label reports it`() throws {
        let domain = try Domain("xn--bcher-kva.example")

        #expect(domain.hasALabels)
    }

    @Test
    func `a plain domain has no A-labels`() throws {
        let domain = try Domain("example.com")

        #expect(!domain.hasALabels)
    }

    @Test
    func `a Unicode name converts its U-labels to A-labels`() throws {
        let domain = try Domain(unicode: "münchen.de")

        #expect(domain.name == "xn--mnchen-3ya.de")
        #expect(domain.hasALabels)
    }

    @Test
    func `an ASCII name passes through the Unicode initializer`() throws {
        let domain = try Domain(unicode: "example.com")

        #expect(domain == (try Domain("example.com")))
    }

    @Test
    func `the Unicode form converts A-labels back to U-labels`() throws {
        let domain = try Domain("xn--mnchen-3ya.de")

        #expect(try domain.unicode() == "münchen.de")
    }

    @Test
    func `a name IDNA refuses is an IDNA conversion failure`() {
        #expect(
            throws: Domain.Error.idnaConversionFailure("Failed to convert 'a..b' to ASCII: A domain label is empty")
        ) {
            try Domain(unicode: "a..b")
        }
    }

    @Test
    func `an A-label that is not Punycode has no ASCII and no Unicode form`() throws {
        let domain = try Domain("xn--99999999.example")

        #expect {
            try Domain(ascii: domain)
        } throws: { error in
            String(describing: error)
                .hasPrefix("IDNA conversion failed: Failed to convert 'xn--99999999.example' to ASCII: Punycode failed: ")
        }
        #expect {
            try domain.unicode()
        } throws: { error in
            String(describing: error)
                .hasPrefix("IDNA conversion failed: Failed to convert 'xn--99999999.example' to Unicode: Punycode failed: ")
        }
    }
}
