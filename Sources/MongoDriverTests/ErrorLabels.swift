import BSON
@testable import MongoDriver
import MongoWire
import Testing

@Suite struct ErrorLabels {
    private static func reply(_ body: BSON.Document) throws -> Mongo.Reply {
        try .init(
            message: .init(sections: .init(body: body), id: .none)
        )
    }

    @Test static func labelsAreParsedFromFailedReply() throws {
        let reply: Mongo.Reply = try Self.reply(.init(BSON.Key.self) {
            $0["ok"] = 0.0
            $0["code"] = 112 as Int32
            $0["errmsg"] = "WriteConflict"
            $0["errorLabels"] = ["TransientTransactionError"]
        })
        let error: Mongo.ServerError = try #require(
            #expect(throws: Mongo.ServerError.self) { try reply() }
        )
        #expect(error.errorLabels == ["TransientTransactionError"])
        #expect(error.isTransientTransactionError)
        #expect(!error.isUnknownTransactionCommitResult)
    }

    @Test static func failedReplyWithoutLabelsHasNone() throws {
        let reply: Mongo.Reply = try Self.reply(.init(BSON.Key.self) {
            $0["ok"] = 0.0
            $0["code"] = 11000 as Int32
            $0["errmsg"] = "duplicate"
        })
        let error: Mongo.ServerError = try #require(
            #expect(throws: Mongo.ServerError.self) { try reply() }
        )
        #expect(error.errorLabels.isEmpty)
    }
}
