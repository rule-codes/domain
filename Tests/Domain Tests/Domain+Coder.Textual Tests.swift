#if Coder
    import Coder
    import Domain
    import Testing

    @Suite struct `Domain+Coder.Textual Tests` {

        @Test func `a domain is coded as its name`() throws {
            #expect(try Domain(coded: "example.com").coded == "example.com")
        }

        @Test func `another text is refused`() {
            #expect(throws: Coder::Coder.Refusal(expected: "domain name", found: #""not a domain""#)) {
                try Domain(coded: "not a domain")
            }
        }
    }
#endif
