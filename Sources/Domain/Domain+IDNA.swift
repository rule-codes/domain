import RFC_5890

extension Domain {

    public init(ascii domain: Domain) throws(Error) {
        let asciiString: String
        do throws(IDNA.Error) {
            asciiString = try IDNA.toASCII(domain.name)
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
        do throws(IDNA.Error) {
            asciiString = try IDNA.toASCII(String(string))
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
        name.split(separator: ".").contains { IDNA.isALabel(String($0)) }
    }

    /// The name with each A-label converted to its U-label.
    public func unicode() throws(Error) -> String {
        do throws(IDNA.Error) {
            return try IDNA.toUnicode(name)
        } catch {
            throw Error.idnaConversionFailure(
                "Failed to convert '\(name)' to Unicode: \(error.description)"
            )
        }
    }
}
