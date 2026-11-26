extension Mongo {
    /// An error that carries the `errorLabels` a server attached to its reply.
    public protocol LabeledError: Error {
        var errorLabels: [String] { get }
    }
}
extension Mongo.LabeledError {
    /// Whether the server labeled this error `TransientTransactionError`: the whole
    /// transaction can be run again from the start.
    public var isTransientTransactionError: Bool {
        self.errorLabels.contains("TransientTransactionError")
    }
    /// Whether the server labeled this error `UnknownTransactionCommitResult`: the
    /// commit can be retried on its own.
    public var isUnknownTransactionCommitResult: Bool {
        self.errorLabels.contains("UnknownTransactionCommitResult")
    }
}
