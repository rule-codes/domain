#if Coder
    public import Coder

    extension Domain: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(Domain.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "domain name", text: text)
            }
        }

        public var coded: Swift::String { name }
    }
#endif
