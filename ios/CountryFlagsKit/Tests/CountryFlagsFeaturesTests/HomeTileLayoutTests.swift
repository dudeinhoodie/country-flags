import SwiftUI
import XCTest

@testable import CountryFlagsFeatures

/// The two drawings on Home that are laid out by arithmetic: the album of
/// flags on the known tile and the fill of a region's continent.
final class HomeTileLayoutTests: XCTestCase {
    /// A small tile on the narrowest phone, on the one the design was drawn
    /// for and on the widest, and what the figure and its word take of it at
    /// the default text size.
    private let tiles: [CGSize] = [
        CGSize(width: 157.5, height: 158),
        CGSize(width: 171, height: 158),
        CGSize(width: 190, height: 158),
    ]
    private let foot: CGFloat = 73

    private func pockets(in tile: CGSize, foot: CGFloat) -> [FlagAlbum.Pocket] {
        let clear = tile.height - foot - FlagAlbum.pocket(in: tile).height
        return FlagAlbum.pockets(in: tile, clearAbove: clear)
    }

    /// The box a pocket takes once it is turned.
    private func turned(_ pocket: FlagAlbum.Pocket) -> CGRect {
        let angle = CGFloat(FlagAlbum.turn) * .pi / 180
        let width = pocket.size.width * abs(cos(angle)) + pocket.size.height * abs(sin(angle))
        let height = pocket.size.width * abs(sin(angle)) + pocket.size.height * abs(cos(angle))
        return CGRect(
            x: pocket.center.x - width / 2,
            y: pocket.center.y - height / 2,
            width: width,
            height: height
        )
    }

    /// A learner's first flags are shown entire: the first pockets filled lie
    /// inside the tile, turn included, and above the line the album starts to
    /// fade at. A first flag cut by the tile's edge was what the album showed
    /// before the order took the edge into account.
    func testTheFirstFlagsLieWhollyInsideTheTile() {
        for tile in tiles {
            let bounds = CGRect(origin: .zero, size: tile)
            let clear = tile.height - foot - FlagAlbum.pocket(in: tile).height
            let first = pockets(in: tile, foot: foot).prefix(3)

            XCTAssertEqual(first.count, 3, "\(tile.width)")
            for pocket in first {
                XCTAssertTrue(bounds.contains(turned(pocket)), "\(tile.width): \(pocket.center)")
                XCTAssertLessThanOrEqual(pocket.center.y, clear, "\(tile.width): \(pocket.center)")
            }
        }
    }

    /// A wider tile has no more room above its figure, so its flags are no
    /// larger: past the limit the album shows more pockets instead.
    func testAWiderTileDoesNotDrawTallerFlags() {
        let drawn = FlagAlbum.pocket(in: CGSize(width: 171, height: 158))
        let widest = FlagAlbum.pocket(in: CGSize(width: 190, height: 158))
        let narrow = FlagAlbum.pocket(in: CGSize(width: 157.5, height: 158))

        XCTAssertLessThanOrEqual(widest.height, drawn.height + 0.5)
        XCTAssertLessThan(narrow.width, drawn.width)
    }

    /// Larger text makes the tile taller and its figure start higher. The
    /// album is the same album: the pockets stay where they were, and only
    /// the order they are filled in follows the room that is left.
    func testLargerTextMovesNoPocket() {
        let regular = pockets(in: CGSize(width: 171, height: 158), foot: 73)
        let large = pockets(in: CGSize(width: 171, height: 229), foot: 140)

        for pocket in regular {
            XCTAssertTrue(
                large.contains { abs($0.center.x - pocket.center.x) < 0.01 && abs($0.center.y - pocket.center.y) < 0.01 },
                "\(pocket.center)"
            )
        }
    }

    // MARK: - The continent's fill

    private let ground = 0.22

    /// A gradient whose stops run backwards draws nothing predictable, and a
    /// stop outside the shape is one too. Every pair of shares, the awkward
    /// ones included, gives stops in order from the foot of the shape to its
    /// top.
    func testTheFillStopsRunInOrderFromFootToTop() {
        let shares: [Double] = [0, 0.01, 0.03, 0.2, 0.5, 0.97, 0.99, 1]
        for known in shares {
            for learned in shares {
                let stops = ContinentSilhouetteView.fillStops(known: known, learned: learned, ground: ground)

                XCTAssertEqual(stops.first?.location, 0)
                XCTAssertEqual(stops.last?.location, 1)
                for (lower, upper) in zip(stops, stops.dropFirst()) {
                    XCTAssertLessThanOrEqual(lower.location, upper.location, "known \(known), learned \(learned)")
                }
            }
        }
    }

    /// Nothing reached is the ground the card passes, at the top of a region
    /// that is only started, and a region learned through is solid from foot
    /// to top.
    func testTheFillEndsOnTheGroundUntilEverythingIsLearned() {
        let started = ContinentSilhouetteView.fillStops(known: 0.4, learned: 0.1, ground: ground)
        XCTAssertEqual(started.first?.color, Color.white.opacity(1))
        XCTAssertEqual(started.last?.color, Color.white.opacity(ground))

        let finished = ContinentSilhouetteView.fillStops(known: 1, learned: 1, ground: ground)
        XCTAssertTrue(finished.allSatisfy { $0.color == Color.white.opacity(1) })
    }

    /// Known includes learned. A deck republished smaller can report more
    /// learned than known, and the fill then treats the learned share as the
    /// known one rather than drawing the brighter level past the dimmer.
    func testALearnedShareAboveTheKnownOneIsTheKnownShare() {
        let reported = ContinentSilhouetteView.fillStops(known: 0.2, learned: 0.5, ground: ground)
        let clamped = ContinentSilhouetteView.fillStops(known: 0.5, learned: 0.5, ground: ground)

        XCTAssertEqual(reported.map(\.location), clamped.map(\.location))
        XCTAssertEqual(reported.map(\.color), clamped.map(\.color))
    }
}
