#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Domain
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        @Test
        func `Domain takes an RFC 1035 name and keeps its RFC 1123 labels`() throws {
            let name = try IETF.RFC.`1035`.Domain("example.com")
            // CEILING: the RFC 1123 form it keeps holds its own array of labels.
            Self.record("Domain.init(rfc1035:)", expected: 1) {
                do { Benchmark.consume(try Domain(rfc1035: name)) } catch {}
            }
        }

        @Test
        func `Domain parses a name into its RFC 1123 and RFC 1035 forms`() {
            Self.record("Domain.init(_:)", expected: 13) {
                do { Benchmark.consume(try Domain("example.com")) } catch {}
            }
        }

        @Test
        func `Domain joins its labels and parses them`() {
            Self.record("Domain.init(labels:)", expected: 13) {
                do { Benchmark.consume(try Domain(labels: ["example", "com"])) } catch {}
            }
        }

        @Test
        func `Domain finds its parent`() throws {
            let domain = try Domain("mail.example.com")
            Self.record("Domain.parent()", expected: 2) {
                Benchmark.consume(domain.parent())
            }
        }

        @Test
        func `Domain finds its root`() throws {
            let domain = try Domain("mail.example.com")
            Self.record("Domain.root()", expected: 2) {
                Benchmark.consume(domain.root())
            }
        }

        @Test
        func `an RFC 1035 name is taken from a domain that keeps it`() throws {
            let domain = try Domain("example.com")
            Self.record("IETF.RFC.`1035`.Domain.init(_:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`1035`.Domain(domain)) } catch {}
            }
        }

        @Test
        func `Domain converts a Unicode name to ASCII and parses it`() {
            Self.record("Domain.init(unicode:)", expected: 19) {
                do { Benchmark.consume(try Domain(unicode: "example.com")) } catch {}
            }
        }
    }
#endif
