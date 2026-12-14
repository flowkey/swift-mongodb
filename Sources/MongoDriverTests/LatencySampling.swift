@testable import MongoDriver
import Testing

@Suite struct LatencySampling {
    @Test func SampleWithinIntervalMovesTheMetric() {
        let metric: Double = Mongo.Sampler.metric(
            1_000_000,
            after: .milliseconds(6),
            interval: .seconds(10),
            alpha: 0.2
        )
        #expect(metric == 2_000_000)
    }

    @Test func SampleSpanningAPauseLeavesTheMetric() {
        let metric: Double = Mongo.Sampler.metric(
            1_000_000,
            after: .seconds(60),
            interval: .seconds(10),
            alpha: 0.2
        )
        #expect(metric == 1_000_000)
    }
}
