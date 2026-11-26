import TraceableErrors

extension Mongo {
    public struct ServerError: Equatable, Error {
        public let message: String
        public let code: Code
        /// The `errorLabels` the server attached to its reply, such as `TransientTransactionError`.
        public let errorLabels: [String]

        public init(_ code: Code, message: String, errorLabels: [String] = []) {
            self.message = message
            self.code = code
            self.errorLabels = errorLabels
        }
    }
}
extension Mongo.ServerError: NamedError {
    public var name: String {
        "ServerError (\(self.code))"
    }
}
extension Mongo.ServerError: Mongo.RetryableError {
    public var isRetryable: Bool {
        self.code.indicatesRetryability
    }
}
extension Mongo.ServerError: Mongo.LabeledError {}
