import SwiftUI

import CountryFlagsDomain

/// One region on Home, as a flat card (#517).
///
/// The continent has the trailing side to itself and the words the leading
/// one, so neither is ever drawn over the other: on a small card the
/// continent is the top row and the name and its line stand under it, on the
/// wide one they stand beside it. They used to share the bottom of the card,
/// and a name as long as "Americas" ran across its own continent.
///
/// Before anything is started the continent is one soft colour and the line
/// is the deck's size. After that the continent fills from the bottom, dim
/// for the share known and bright for the share learned, the line says how
/// many are known, and the learned ones are counted beside the seal in the
/// top leading corner, where the figure tiles keep their symbols.
///
/// Flat rather than glass (#510): the card's subject is the continent drawn on
/// it, and glass gave every card a tint from the scene behind it.
struct HomeRegionCard: View {
    let deck: DeckRecord
    /// The backend's counts for this deck, when there are any.
    let progress: DeckProgressRow?
    /// The first region spans both columns.
    let isWide: Bool

    var body: some View {
        FlatCard {
            Group {
                if isWide {
                    HStack(alignment: .bottom, spacing: DesignTokens.Spacing.small) {
                        VStack(alignment: .leading, spacing: 0) {
                            learnedMark
                            Spacer(minLength: DesignTokens.Spacing.small)
                            words
                        }
                        Spacer(minLength: 0)
                        continent(in: DesignTokens.Layout.homeWideTileContinent)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .top, spacing: 0) {
                            learnedMark
                            Spacer(minLength: DesignTokens.Spacing.extraSmall)
                            continent(in: DesignTokens.Layout.homeTileContinent, givesWay: true)
                        }
                        Spacer(minLength: DesignTokens.Spacing.extraSmall)
                        words
                    }
                }
            }
            .frame(
                maxWidth: .infinity,
                minHeight: isWide
                    ? DesignTokens.Layout.homeWideTileContentHeight
                    : DesignTokens.Layout.homeTileContentHeight,
                alignment: .bottomLeading
            )
        }
        // One sentence for VoiceOver, the name first: read as drawn, the
        // learned count in the corner would come before the region it counts.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(deck.name)
                .font(isWide ? DesignTokens.Typography.cardAnswer : DesignTokens.Typography.sectionTitle)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(line)
                .font(DesignTokens.Typography.caption)
                .foregroundStyle(.white.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// The continent in its box. On the small card the box gives way: it is
    /// as wide as the layout says when there is room, and narrower when the
    /// learned count beside it needs the room, as on a narrow phone or at a
    /// large text size. The count is never cut to fit a drawing.
    private func continent(in box: CGSize, givesWay: Bool = false) -> some View {
        ContinentSilhouetteView(
            code: deck.code,
            opacity: Self.untouchedOpacity,
            known: share(progress?.startedCards),
            learned: share(progress?.learnedCards)
        )
        .frame(minWidth: givesWay ? 0 : box.width, maxWidth: box.width)
        .frame(height: box.height)
    }

    /// How many of the region are learned, beside the seal: the one place the
    /// card wears the learned green. Absent until there is one to count.
    @ViewBuilder
    private var learnedMark: some View {
        if let learned = progress?.learnedCards, learned > 0 {
            HStack(spacing: DesignTokens.Spacing.extraSmall) {
                Image(systemName: "checkmark.seal.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.black.opacity(0.75), DesignTokens.Colors.learned)
                Text("\(learned)")
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .foregroundStyle(.white)
            }
            .font(DesignTokens.Typography.caption.weight(.semibold))
            .lineLimit(1)
            .fixedSize()
        }
    }

    /// The deck's size until something is started, then how many are known.
    private var line: String {
        guard let progress, progress.startedCards > 0 else {
            return L10n.deckItemCount(deck.cardCount, contentKinds: deck.contentKinds)
        }
        return L10n.homeRegionKnown(progress.startedCards, of: progress.totalCards)
    }

    private var spokenLabel: String {
        guard let learned = progress?.learnedCards, learned > 0 else {
            return "\(deck.name), \(line)"
        }
        return "\(deck.name), \(line), \(L10n.homeRegionLearned(learned))"
    }

    /// Clamped for the reason `DeckProgressRow.fraction` is.
    private func share(_ count: Int?) -> Double {
        guard let count, let total = progress?.totalCards, total > 0 else { return 0 }
        return min(1, Double(count) / Double(total))
    }

    /// The continent before anything is started, and the part of it nothing
    /// has reached afterwards: present, and quiet.
    private static let untouchedOpacity = 0.22
}
