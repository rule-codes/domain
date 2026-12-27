public import IETF_RFC_1035

extension IETF.RFC.`1035`.Domain {

    public init(_ domain: Domain) throws(IETF.RFC.`1035`.Domain.Error) {
        self = try Self.form(of: domain)
    }

    private static func form(of domain: Domain) throws(IETF.RFC.`1035`.Domain.Error) -> Self {
        guard let rfc1035 = domain.rfc1035 else { return try Self(domain.name) }
        return rfc1035
    }
}
