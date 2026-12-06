import SwiftUI

/// Countdown and progress bar for one user's next presence fetch. Ticks on its
/// own timeline so the rest of the debug strip does not have to re-render.
struct PollCountdown: View {
    let nextPollAt: Date?
    let interval: TimeInterval

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            let remaining = remaining(at: context.date)

            HStack(spacing: 6) {
                Capsule()
                    .fill(.quaternary)
                    .frame(width: 44, height: 4)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Color.green)
                            .frame(width: 44 * remaining.fraction, height: 4)
                    }

                Text(remaining.label)
                    .monospacedDigit()
                    .frame(width: 28, alignment: .trailing)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy(duration: 0.25), value: remaining.label)
            }
        }
    }
}

private extension PollCountdown {
    struct Remaining {
        let fraction: Double
        let label: String
    }

    func remaining(at date: Date) -> Remaining {
        guard let nextPollAt else {
            return Remaining(fraction: 0, label: "…")
        }

        let seconds = max(0, nextPollAt.timeIntervalSince(date))
        let clamped = min(seconds, interval)

        return Remaining(
            fraction: interval > 0 ? clamped / interval : 0,
            label: "\(Int(clamped.rounded(.up)))s"
        )
    }
}
