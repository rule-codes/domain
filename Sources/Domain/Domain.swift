public import IETF_RFC_1035
public import IETF_RFC_1123
import IETF_RFC_5890

public struct Domain: Hashable, Sendable {

    public let rfc1035: IETF.RFC.`1035`.Domain?

    public let rfc1123: IETF.RFC.`1123`.Domain

    public init(rfc1035: IETF.RFC.`1035`.Domain) throws(Error) {
        self.rfc1035 = rfc1035

        do throws(IETF.RFC.`1123`.Domain.Error) {
            self.rfc1123 = try IETF.RFC.`1123`.Domain(rfc1035.name)
        } catch {
            throw Error.conversionFailure("RFC 1035", to: "RFC 1123")
        }
    }

    public init(rfc1123: IETF.RFC.`1123`.Domain) {

        do throws(IETF.RFC.`1035`.Domain.Error) {
            self.rfc1035 = try IETF.RFC.`1035`.Domain(rfc1123.name)
        } catch {
            self.rfc1035 = nil
        }
        self.rfc1123 = rfc1123
    }
}

extension Domain {

    public init<S: StringProtocol>(_ string: S) throws(Error) {

        let rfc1123: IETF.RFC.`1123`.Domain
        do throws(IETF.RFC.`1123`.Domain.Error) {
            rfc1123 = try IETF.RFC.`1123`.Domain(String(string))
        } catch {
            throw Error.invalidFormat(String(string))
        }

        self.init(rfc1123: rfc1123)
    }

    public init<S: StringProtocol>(labels: [S]) throws(Error) {
        try self.init(labels.map { String($0) }.joined(separator: "."))
    }
}

extension Domain {

    public var name: String {
        rfc1035?.name ?? rfc1123.name
    }

    public var tld: String? {
        rfc1035?.tld?.description ?? rfc1123.tld?.description
    }

    public var sld: String? {
        rfc1035?.sld?.description ?? rfc1123.sld?.description
    }
}

extension Domain {

    public func isSubdomain(of parent: Domain) -> Bool {

        if let myRFC1035 = rfc1035, let parentRFC1035 = parent.rfc1035 {
            return myRFC1035.isSubdomain(of: parentRFC1035)
        }
        return rfc1123.isSubdomain(of: parent.rfc1123)
    }

    /// The domain with `labels` in front of this one: `example.com` with `"www"` is `www.example.com`.
    public func subdomain<S: StringProtocol>(_ labels: S...) throws(Error) -> Domain {
        try subdomain(labels: labels.map { String($0) })
    }

    @available(*, deprecated, renamed: "subdomain(_:)")
    public func addingSubdomain<S: StringProtocol>(_ components: S...) throws(Error) -> Domain {
        try subdomain(labels: components.map { String($0) })
    }

    internal func subdomain(labels stringComponents: [String]) throws(Error) -> Domain {

        if let domain = rfc1035 {
            do {
                return try Domain(rfc1035: domain.addingSubdomain(stringComponents))
            } catch {
                throw Error.cannotCreateSubdomain
            }
        }

        do throws(IETF.RFC.`1123`.Domain.Error) {
            let subdomain = try rfc1123.addingSubdomain(stringComponents)
            return Domain(rfc1123: subdomain)
        } catch {
            throw Error.cannotCreateSubdomain
        }
    }

    public func parent() throws(Error) -> Domain? {

        if let domain = rfc1035 {
            do {
                guard let parent = try domain.parent() else { return nil }
                return try Domain(rfc1035: parent)
            } catch {
                throw Error.conversionFailure("RFC 1035", to: "parent domain")
            }
        }

        guard let parent = rfc1123.parent() else { return nil }
        return Domain(rfc1123: parent)
    }

    public func root() throws(Error) -> Domain? {
        if let domain = rfc1035 {
            do {
                guard let root = try domain.root() else { return nil }
                return try Domain(rfc1035: root)
            } catch {
                throw Error.conversionFailure("RFC 1035", to: "root domain")
            }
        }

        guard let root = rfc1123.root() else { return nil }
        return Domain(rfc1123: root)
    }
}

extension Domain.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidFormat(let desc):
            return "Invalid domain format: \(desc)"

        case .cannotCreateSubdomain:
            return "Cannot create subdomain for this domain type"

        case .conversionFailure(let from, let to):
            return "Failed to convert from \(from) to \(to)"

        case .idnaConversionFailure(let reason):
            return "IDNA conversion failed: \(reason)"
        }
    }
}

extension Domain: CustomStringConvertible {
    public var description: String { name }
}

#if !hasFeature(Embedded)
    extension Domain: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            do throws(Error) {
                try self.init(string)
            } catch {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Invalid domain: \(error.description)"
                )
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(name)
        }
    }
#endif

extension Domain {

    public init(ascii domain: Domain) throws(Error) {
        let asciiString: String
        do throws(IETF.RFC.`5890`.IDNA.Error) {
            asciiString = try IETF.RFC.`5890`.IDNA.toASCII(domain.name)
        } catch {
            throw Error.idnaConversionFailure(
                "Failed to convert '\(domain.name)' to ASCII: \(error.description)"
            )
        }
        try self.init(asciiString)
    }

    /// Creates a domain from a name that may hold U-labels, converting each to its A-label.
    public init<S: StringProtocol>(unicode string: S) throws(Error) {
        let asciiString: String
        do throws(IETF.RFC.`5890`.IDNA.Error) {
            asciiString = try IETF.RFC.`5890`.IDNA.toASCII(String(string))
        } catch {
            throw Error.idnaConversionFailure(
                "Failed to convert '\(string)' to ASCII: \(error.description)"
            )
        }
        try self.init(asciiString)
    }
}

extension Domain {

    public var hasALabels: Bool {
        name.split(separator: ".").contains { IETF.RFC.`5890`.IDNA.isALabel(String($0)) }
    }

    /// The name with each A-label converted to its U-label.
    public func unicode() throws(Error) -> String {
        do throws(IETF.RFC.`5890`.IDNA.Error) {
            return try IETF.RFC.`5890`.IDNA.toUnicode(name)
        } catch {
            throw Error.idnaConversionFailure(
                "Failed to convert '\(name)' to Unicode: \(error.description)"
            )
        }
    }
}
