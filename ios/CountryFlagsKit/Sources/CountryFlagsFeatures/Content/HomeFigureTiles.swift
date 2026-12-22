import SwiftUI

import CountryFlagsDomain

/// Countries met at all, as a small tile (#512).
///
/// One of the three blocks the design language lets carry colour (#510), and
/// the colour is the flags themselves: the ones the learner has met lie across
/// the top of the tile like stickers in an album, sharp, and fade out before
/// the figure. Only the flags met are drawn, so three known flags are three
/// flags and room for more.
///
/// The ground used to be those flags blurred into a mosaic. Blurred, a flag is
/// a smear of its colours, and sixteen smears read as a photograph out of
/// focus rather than as anything the learner had done.
///
/// The album is a picture of the number, never a second number: which flags
/// it shows comes from the cards on this phone, and the figure is the
/// backend's (ADR-016).
struct HomeKnownTile: View {
    let known: Int
    let flags: [LearningCardRecord]
    let store: ContentStore
    let assets: (any AssetLoading)?

    var body: some View {
        HomeFigureTile(value: known, caption: L10n.homeKnownCaption(known)) {
            // The flags are the tile's symbol. The seat is kept so the tile
            // is laid out exactly as the learned one beside it.
            Color.clear
                .frame(width: HomeFigureTileMetrics.symbolSeat, height: HomeFigureTileMetrics.symbolSeat)
        } ground: { foot in
            ZStack {
                DesignTokens.Colors.flatSurface
                // Not before the figure has been measured: until then the
                // album does not know where to stop.
                if let assets, foot > 0 {
                    FlagAlbum(flags: flags, store: store, assets: assets, foot: foot)
                }
            }
        }
    }
}

/// Countries learned, as a small tile (#512): green, with the seal large and
/// faint behind the figure. At zero it is the flat surface the known tile
/// lies on, the same seal fainter still and only the small one green:
/// present, and plainly not yet. It used to be glass with a dashed green
/// edge, which beside a flat tile read as a box left to be filled in.
struct HomeLearnedTile: View {
    let learned: Int

    @Environment(\.displayScale) private var displayScale

    var body: some View {
        HomeFigureTile(
            value: learned,
            caption: L10n.homeLearnedCaption,
            tint: learned > 0 ? .white : .white.opacity(0.35)
        ) {
            Image(systemName: "checkmark.seal.fill")
                .resizable()
                .scaledToFit()
                .symbolRenderingMode(.palette)
                .foregroundStyle(
                    learned > 0 ? Self.darkGreen : .black.opacity(0.75),
                    learned > 0 ? Color.white : DesignTokens.Colors.learned
                )
                .frame(width: 34, height: 34)
                .padding(-6)
        } ground: { _ in
            ZStack {
                if learned > 0 {
                    LinearGradient(
                        colors: [DesignTokens.Colors.learned, Self.darkGreen],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                } else {
                    DesignTokens.Colors.flatSurface
                }
                Image(systemName: "checkmark.seal.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white.opacity(learned > 0 ? 0.14 : 0.04))
                    .frame(width: Self.watermark, height: Self.watermark)
                    .rotationEffect(.degrees(-14))
                    .offset(x: Self.watermark * 0.36, y: Self.watermark * 0.3)
            }
        }
    }

    /// The far end of the tile's green, and the seal's tick on it.
    private static let darkGreen = Color(.sRGB, red: 13 / 255, green: 92 / 255, blue: 38 / 255)
    /// The faint seal behind the figure, larger than the tile is tall so only
    /// part of it shows.
    private static let watermark: CGFloat = 170
}

/// The shape both figure tiles share: a symbol at the top, the figure and its
/// word at the bottom, a ground of the caller's choosing, the large radius.
///
/// The symbols are drawn large (#556), and each one's negative padding lets it
/// reach past the tile's inset by what it is larger than the other. Both then
/// take the same 22 points of the column, so the figures line up across the
/// two tiles.
///
/// The ground is told how much of the tile's foot the figure and its word
/// take, inset included. A ground with a picture in it keeps the picture
/// above that line at every text size, where a share of the tile's height
/// would hold at one size only.
private struct HomeFigureTile<Symbol: View, Ground: View>: View {
    let value: Int
    let caption: String
    var tint: Color = .white
    @ViewBuilder let symbol: Symbol
    @ViewBuilder let ground: (CGFloat) -> Ground

    @State private var foot: CGFloat = 0
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: DesignTokens.Radius.large, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            symbol
                .accessibilityHidden(true)

            Spacer(minLength: DesignTokens.Spacing.medium)

            VStack(alignment: .leading, spacing: 0) {
                Text("\(value)")
                    .font(DesignTokens.Typography.heroNumber)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(tint)
                Text(caption)
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                foot = height + DesignTokens.Spacing.medium
            }
        }
        .frame(
            maxWidth: .infinity,
            minHeight: DesignTokens.Layout.homeTileContentHeight,
            alignment: .leading
        )
        .padding(DesignTokens.Spacing.medium)
        .background { ground(foot) }
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(
                .white.opacity(DesignTokens.Card.borderOpacity),
                lineWidth: 1 / displayScale
            )
        }
    }
}

/// A figure tile before its number has arrived: the flat surface, with the
/// symbol, the figure and its word as blanks where each will stand.
///
/// It used to be one empty block the size of the tile, which said a tile was
/// coming and nothing about what a tile is.
struct HomeFigureTileSkeleton: View {
    @ScaledMetric(relativeTo: .largeTitle) private var figureHeight: CGFloat = 34
    @ScaledMetric(relativeTo: .footnote) private var captionHeight: CGFloat = 12

    var body: some View {
        FlatCard {
            VStack(alignment: .leading, spacing: 0) {
                SkeletonBlock(
                    height: HomeFigureTileMetrics.symbolSeat,
                    radius: DesignTokens.Radius.small
                )
                .frame(width: HomeFigureTileMetrics.symbolSeat)

                Spacer(minLength: DesignTokens.Spacing.medium)

                SkeletonBlock(height: figureHeight, radius: DesignTokens.Radius.medium)
                    .frame(width: 56)
                SkeletonBlock(height: captionHeight, radius: DesignTokens.Radius.small)
                    .frame(width: 92)
                    .padding(.top, DesignTokens.Spacing.small)
            }
            .frame(
                maxWidth: .infinity,
                minHeight: DesignTokens.Layout.homeTileContentHeight,
                alignment: .leading
            )
        }
    }
}

/// What the two figure tiles agree on.
enum HomeFigureTileMetrics {
    /// The room a tile's symbol takes at the top of its column.
    static let symbolSeat: CGFloat = 22
}

/// The known tile's ground: the flags met, as an album lying across the top of
/// the tile at a slight angle.
///
/// Every flag keeps its own proportions and its hairline, as a flag does
/// everywhere (design language, 4.7). The pockets are filled from the top
/// trailing corner outwards, so a learner's first flags sit where the eye
/// lands and the album grows towards the figure.
///
/// The album is sized from the tile's width alone and stops where the figure
/// starts. Larger text makes the tile taller and the figure start higher:
/// the flags stay the size they were and fewer rows of them show.
struct FlagAlbum: View {
    let flags: [LearningCardRecord]
    let store: ContentStore
    let assets: any AssetLoading
    /// How much of the tile's foot the figure and its word take.
    let foot: CGFloat

    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // Gone where the figure's line starts, over the height of one
            // flag: text is never laid over flag artwork.
            let gone = max(0, size.height - foot)
            let fading = max(0, gone - Self.pocket(in: size).height)
            let pockets = Self.pockets(in: size, clearAbove: fading)
            ZStack {
                ForEach(Array(zip(flags, pockets).enumerated()), id: \.offset) { _, pair in
                    flag(pair.0, in: pair.1.size)
                        .rotationEffect(.degrees(Self.turn))
                        .position(pair.1.center)
                }
            }
            .frame(width: size.width, height: size.height)
            .mask {
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: .white, location: 0),
                        Gradient.Stop(color: .white, location: fading / max(size.height, 1)),
                        Gradient.Stop(color: .clear, location: gone / max(size.height, 1)),
                        Gradient.Stop(color: .clear, location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .accessibilityHidden(true)
    }

    private func flag(_ card: LearningCardRecord, in size: CGSize) -> some View {
        let shape = RoundedRectangle(cornerRadius: Self.radius, style: .continuous)
        return FlagImageView(
            assetID: card.promptAssetID,
            accessibilityLabel: card.displayName,
            store: store,
            assets: assets,
            drawnWidth: size.width
        )
        // Clipped and edged before it is framed, so the corner and the
        // hairline follow the flag's own outline rather than the pocket's.
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(
                .white.opacity(DesignTokens.Card.borderOpacity),
                lineWidth: 1 / displayScale
            )
        }
        .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
        .frame(width: size.width, height: size.height)
    }

    struct Pocket {
        let center: CGPoint
        let size: CGSize
    }

    /// The room one flag is given on a tile of this size.
    ///
    /// A share of the tile's width up to a limit. The room above the figure
    /// does not grow with the tile's width, so past the limit a wider tile
    /// shows more of the album rather than taller flags.
    static func pocket(in size: CGSize) -> CGSize {
        let width = min(size.width * widthShare, widestPocket)
        return CGSize(width: width, height: width / DesignTokens.Card.aspectRatio)
    }

    /// The pockets that show on a tile of this size, in the order they are
    /// filled: nearest the top trailing corner first.
    ///
    /// A staggered grid wider than the tile, turned about a point near the
    /// tile's top. Sized from the tile's width, so a narrow phone gets the
    /// same album drawn smaller rather than fewer, larger flags.
    ///
    /// A pocket the tile's edge cuts, or one that reaches below `clearAbove`
    /// into the fade, is filled after every whole and clear one: the first
    /// flags a learner meets are shown entire.
    static func pockets(in size: CGSize, clearAbove: CGFloat) -> [Pocket] {
        guard size.width > 0, size.height > 0 else { return [] }
        let pocket = pocket(in: size)
        let stepX = pocket.width * (1 + gapShare)
        let stepY = pocket.height + pocket.width * gapShare
        let anchor = CGPoint(x: size.width / 2, y: pocket.width * anchorDrop)
        let angle = CGFloat(turn) * .pi / 180
        // What a turned pocket reaches past its own half height.
        let lift = pocket.width / 2 * abs(sin(angle))
        let halfHeight = pocket.height / 2 + lift
        let tile = CGRect(origin: .zero, size: size)
        let reach = tile.insetBy(dx: -pocket.width / 2, dy: -pocket.height / 2)
        // Whole, and with air between it and the tile's edge.
        let whole = tile.insetBy(dx: pocket.width * wholeInset, dy: halfHeight)
        let corner = CGPoint(x: size.width * 0.78, y: anchor.y - stepY / 2)

        var pockets: [Pocket] = []
        for row in 0..<rows {
            for column in 0..<columns {
                let shift: CGFloat = row.isMultiple(of: 2) ? 0 : stepX / 2
                let x: CGFloat = (CGFloat(column) - CGFloat(columns - 1) / 2) * stepX + shift
                let y: CGFloat = (CGFloat(row) - CGFloat(rows - 1) / 2) * stepY
                let center = CGPoint(
                    x: anchor.x + x * cos(angle) - y * sin(angle),
                    y: anchor.y + x * sin(angle) + y * cos(angle)
                )
                guard reach.contains(center) else { continue }
                pockets.append(Pocket(center: center, size: pocket))
            }
        }
        func rank(_ pocket: Pocket) -> CGFloat {
            hypot(pocket.center.x - corner.x, pocket.center.y - corner.y)
                + (whole.contains(pocket.center) ? 0 : size.width)
                + (pocket.center.y <= clearAbove ? 0 : size.width)
        }
        return pockets.sorted { rank($0) < rank($1) }
    }

    /// A pocket's width as a share of the tile's, the most it may be, and the
    /// gap as a share of the pocket's.
    private static let widthShare: CGFloat = 0.21
    private static let widestPocket: CGFloat = 36
    private static let gapShare: CGFloat = 0.16
    /// How far from the tile's side a pocket's middle has to be for the
    /// pocket to count as whole, as a share of the pocket's width.
    private static let wholeInset: CGFloat = 0.65
    private static let columns = 6
    private static let rows = 4
    /// How far below the tile's top the middle of the grid lies, in pocket
    /// widths. With four rows the first is above the tile, the next two are
    /// whole and the last fades out above the figure.
    private static let anchorDrop: CGFloat = 1
    /// How far the album is turned, in degrees.
    static let turn = -8.0
    private static let radius = DesignTokens.Radius.small / 2
}
