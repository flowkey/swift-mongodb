import UnixTime

extension Mongo {
    struct Sampler: Sendable {
        private let connection: Connection

        private let interval: Milliseconds,
        seed: Nanoseconds

        init(
            connection: Connection,
            interval: Milliseconds,
            seed: Nanoseconds
        ) {
            self.connection = connection
            self.interval = interval
            self.seed = seed
        }
    }
}
extension Mongo.Sampler {
    func start(alongside pool: Mongo.ConnectionPool) async {
        do {
            let interval: Duration = .init(self.interval)

            var metric: Double = .init(seed.rawValue)
            let alpha: Double = 0.2

            while true {
                async let cooldown: Void = Task.sleep(for: interval)
                let deadline: ContinuousClock.Instant = .now.advanced(by: interval)

                let sampleLatency: Duration = try await self.connection.sample(by: deadline)

                metric = Self.metric(metric, after: sampleLatency, interval: interval, alpha: alpha)

                let rounded: Nanoseconds = .nanoseconds(Int64.init(metric))

                pool.updateLatency(with: rounded)
                pool.log(event: Event.sampled(sampleLatency, metric: rounded))

                try await cooldown
            }
        } catch let error {
            pool.monitor.resume(from: .sampler)
            pool.log(event: Event.errored(error))
            await self.connection.close()
        }
    }
}
extension Mongo.Sampler {
    /// The latency metric, in nanoseconds, after weighting `sample` by `alpha` against `metric`.
    ///
    /// A sample longer than the sampling `interval` outlasted its own deadline: it spanned a
    /// pause of the whole process, such as a frozen serverless instance, and measures that pause
    /// rather than the network. It leaves the metric as it was, as the metric shortens every
    /// command's deadline and a pause counted as latency would fail commands before they are sent.
    static func metric(
        _ metric: Double,
        after sample: Duration,
        interval: Duration,
        alpha: Double
    ) -> Double {
        guard sample <= interval else {
            return metric
        }

        let nanoseconds: Double =
        1e-9 * Double.init(sample.components.attoseconds) +
        1e+9 * Double.init(sample.components.seconds)

        return alpha * nanoseconds + (1 - alpha) * metric
    }
}
