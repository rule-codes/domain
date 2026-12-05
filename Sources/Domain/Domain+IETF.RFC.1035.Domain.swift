public import IETF_RFC_1035

extension IETF.RFC.`1035`.Domain {

    public init(_ domain: Domain) throws(IETF.RFC.`1035`.Domain.Error) {
        if let rfc1035 = domain.rfc1035 {
            self = rfc1035
        } else {

            try self.init(domain.name)
        }
    }
}
