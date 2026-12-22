import SwiftUI
import UIKit

/// The pieces every screen is built out of.
///
/// They exist so that a deck, the catalogue, the progress screen and a session
/// are recognisably the same app: one card, one section label, two buttons and
/// one skeleton, defined once. A screen that needs something none of these
/// cover is a screen with a hero, and it draws that hero itself.

/// A pane of glass holding content.
///
/// The system's own liquid glass — what the iOS 26 floor was raised for. The
/// hand-drawn hairline is gone with the hand-rolled material: real glass
/// carries its own edge, and drawing a second one over it read as a smudge
/// outline rather than a rim.
struct GlassCard<Content: View>: View {
    var padding: CGFloat = DesignTokens.Spacing.medium
    @ViewBuilder var content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .glassEffect(
                .regular,
                in: RoundedRectangle(cornerRadius: DesignTokens.Radius.large, style: .continuous)
            )
    }
}

/// A card on the flat surface: the one a continent sits on (#510).
///
/// Opaque where `GlassCard` is glass. A continent card's subject is the
/// continent drawn on it, and glass let the scene's colours through, so each
/// card wore a tint the card did not mean. The hairline is drawn here because
/// there is no glass to carry an edge.
struct FlatCard<Content: View>: View {
    var padding: CGFloat = DesignTokens.Spacing.medium
    @ViewBuilder var content: Content

    @Environment(\.displayScale) private var displayScale

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: DesignTokens.Radius.large, style: .continuous)
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(DesignTokens.Colors.flatSurface, in: shape)
            .overlay {
                shape.strokeBorder(
                    .white.opacity(DesignTokens.Card.borderOpacity),
                    lineWidth: 1 / displayScale
                )
            }
    }
}

/// The name of a group of things.
///
/// Small, spaced and quiet: it is read once on the way past, and anything
/// louder would compete with the content it is introducing.
struct SectionLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(DesignTokens.Typography.caption.weight(.semibold))
            .textCase(.uppercase)
            .kerning(DesignTokens.Typography.labelKerning)
            .foregroundStyle(.white.opacity(0.55))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The one thing a screen wants you to do.
///
/// White on a dark scene, which is the highest contrast the app has and is
/// therefore spent once per screen.
struct PrimaryActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(minHeight: DesignTokens.Layout.actionHeight)
            .background(.white.opacity(isEnabled ? 1 : 0.4), in: Capsule(style: .continuous))
            // Without this the button is only its words. A frame makes room; it
            // does not make a target — so a person aiming at the middle of a
            // wide capsule was pressing the gap beside the label.
            .contentShape(Capsule(style: .continuous))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
    }
}

/// Everything else a screen offers. Glass rather than white: it is available,
/// not recommended.
struct GlassActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.medium))
            .foregroundStyle(.white.opacity(isEnabled ? 1 : 0.4))
            .frame(maxWidth: .infinity)
            .frame(minHeight: DesignTokens.Layout.actionHeight)
            .glassEffect(.regular.interactive(), in: Capsule(style: .continuous))
            .contentShape(Capsule(style: .continuous))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
    }
}

/// The action a screen is built around, when it has to hold its own over
/// moving content.
///
/// Plain glass took the colour of whatever passed behind it, and on a shelf of
/// two hundred flags that is every colour — the button stopped being findable.
/// This one is lit from inside: the same material, tinted white and stroked, so
/// it stays the brightest thing on the screen without becoming a white slab
/// that hides what it floats over.
struct GlassProminentActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DesignTokens.Typography.body.weight(.semibold))
            .foregroundStyle(.white.opacity(isEnabled ? 1 : 0.4))
            .frame(maxWidth: .infinity)
            .frame(minHeight: DesignTokens.Layout.actionHeight)
            .glassEffect(
                .regular.tint(.white.opacity(isEnabled ? 0.22 : 0.08)).interactive(),
                in: Capsule(style: .continuous)
            )
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(.white.opacity(0.28), lineWidth: 1 / displayScale)
            }
            .shadow(color: .black.opacity(0.28), radius: 18, y: 8)
            .contentShape(Capsule(style: .continuous))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: configuration.isPressed)
    }
}

/// One segmented control for the whole app: the system's, dressed for this
/// scene.
///
/// The control itself is `Picker(.segmented)` everywhere — the platform draws
/// it, so VoiceOver, Dynamic Type, Increase Contrast and the drag-between-
/// segments gesture are the ones a person already knows. What this adds is the
/// only part the system gets wrong here: on a dark glass scene its default
/// track and tint disappear into the material. The appearance proxy is applied
/// once, at the root, so the settings and a deck cannot drift apart — there is
/// no per-screen styling to forget.
enum SegmentedControlAppearance {
    /// Applied once from `RootView`. A proxy is global state, which is exactly
    /// why it is set in one place and never from a screen.
    static func apply() {
        let control = UISegmentedControl.appearance()
        // The track: barely there, the way the glass cards are.
        control.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        // The thumb: the same white the primary action uses, so "chosen" reads
        // the same everywhere in the app.
        control.selectedSegmentTintColor = .white
        control.setTitleTextAttributes(
            [
                .foregroundColor: UIColor.black,
                .font: UIFont.preferredFont(forTextStyle: .subheadline).semibold,
            ],
            for: .selected
        )
        control.setTitleTextAttributes(
            [
                .foregroundColor: UIColor.white.withAlphaComponent(0.85),
                .font: UIFont.preferredFont(forTextStyle: .subheadline),
            ],
            for: .normal
        )
    }
}

extension UIFont {
    /// The semibold companion of a Dynamic Type font, which is the weight the
    /// chosen segment wears. Built from the descriptor so the size still
    /// follows the text style.
    fileprivate var semibold: UIFont {
        guard let descriptor = fontDescriptor.withSymbolicTraits(.traitBold) else { return self }
        return UIFont(descriptor: descriptor, size: 0)
    }
}

/// The session chrome both study modes wear: the counter, the deck's name,
/// and the way out — capsules over the scene, one component so the two modes
/// cannot drift apart.
struct SessionHUD: View {
    let position: Int
    let total: Int
    /// The deck the learner is inside; hidden while it has not loaded.
    let deckName: String
    let onClose: () -> Void

    var body: some View {
        HStack {
            Text(L10n.studyProgress(position, total))
                .font(DesignTokens.Typography.caption.weight(.medium))
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(.white)
                .padding(.horizontal, DesignTokens.Spacing.medium)
                .frame(minHeight: DesignTokens.Layout.minimumTouchTarget * 0.75)
                .glassEffect(.regular, in: Capsule())
                .accessibilityIdentifier(AccessibilityIdentifier.studyProgress)

            Spacer()

            if !deckName.isEmpty {
                Text(deckName)
                    .font(DesignTokens.Typography.caption)
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
                    .accessibilityIdentifier(AccessibilityIdentifier.studyDeckName)
            }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(DesignTokens.Typography.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(
                        width: DesignTokens.Layout.minimumTouchTarget,
                        height: DesignTokens.Layout.minimumTouchTarget
                    )
                    .glassEffect(.regular, in: Circle())
            }
            .accessibilityLabel(L10n.studyClose)
            .accessibilityIdentifier(AccessibilityIdentifier.studyClose)
        }
    }
}

/// The shape content will take, shown before the content arrives.
///
/// The spec names the spinner over content as the thing not to build: a screen
/// that already knows its own shape takes it, and what loads arrives into the
/// shape instead of replacing it.
struct SkeletonBlock: View {
    var height: CGFloat = DesignTokens.Layout.actionHeight
    var radius: CGFloat = DesignTokens.Radius.large

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .skeleton()
            .frame(height: height)
    }
}

extension Shape {
    /// This shape as something that has not arrived yet: a soft fill, lighter
    /// at the top, that the screen's one sheen crosses.
    ///
    /// No outline. The placeholders used to be boxes with a drawn edge, and an
    /// edge is what makes a box look like a thing: a screen of them read as a
    /// wireframe of empty frames rather than as content on its way.
    func skeleton() -> some View {
        fill(
            LinearGradient(
                colors: [.white.opacity(0.11), .white.opacity(0.06)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .modifier(Sheen(shape: self))
    }
}

/// Light crossing the screen, for the moment before content arrives.
///
/// One band for the whole screen, not one per placeholder. Each placeholder
/// draws the part of the band that lies over it, placed by where the
/// placeholder is on the screen, so a line of text, a tile and a button are
/// lit by the same light as it passes: it enters at the top leading corner,
/// leans, and leaves at the bottom trailing one. It used to run across every
/// block separately, a wide block's quickly and a narrow one's slowly, and a
/// screen of blocks flickered out of step.
///
/// It travels one way, so it reads as progress rather than as a heartbeat,
/// and it rests off the screen between passes.
private struct Sheen<S: Shape>: ViewModifier {
    let shape: S
    @State private var phase: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                // Still with reduced motion: the fill alone is enough to read
                // as "not content yet".
                if !reduceMotion {
                    GeometryReader { proxy in
                        let frame = proxy.frame(in: .global)
                        LinearGradient(
                            stops: [
                                Gradient.Stop(color: .white.opacity(0), location: 0),
                                Gradient.Stop(color: .white.opacity(0.04), location: 0.25),
                                Gradient.Stop(color: .white.opacity(0.13), location: 0.5),
                                Gradient.Stop(color: .white.opacity(0.04), location: 0.75),
                                Gradient.Stop(color: .white.opacity(0), location: 1),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        // Tall enough to cover the placeholder once it leans.
                        .frame(width: Self.width, height: proxy.size.height * 1.2 + Self.width)
                        .rotationEffect(.degrees(Self.lean))
                        .position(
                            // Where the band is on the screen, less where this
                            // placeholder is: lower rows are reached later, by
                            // as much as the band leans.
                            x: phase * Self.travel - Self.width
                                - frame.minX - frame.midY * Self.slope,
                            y: proxy.size.height / 2
                        )
                    }
                    .clipShape(shape)
                    .allowsHitTesting(false)
                }
            }
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: Self.period).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }

    private static var width: CGFloat { 200 }
    /// How far the band leans from upright, in degrees, and the same as a
    /// slope: points sideways per point down.
    private static var lean: Double { 18 }
    private static var slope: CGFloat { 0.325 }
    /// From before the leading edge at the top of the screen to past the
    /// trailing edge at the bottom of the tallest phone.
    private static var travel: CGFloat { 1200 }
    private static var period: TimeInterval { 2 }
}

extension View {
    /// Puts a screen on the app's ground.
    ///
    /// The scene is drawn per screen rather than once behind the whole stack:
    /// a navigation stack paints its own opaque background over anything
    /// underneath it, so a single scene held at the root is simply covered up.
    /// Every screen draws the same one, which is what makes them look like one
    /// surface anyway.
    ///
    /// The navigation bar keeps its buttons and its back gesture and loses only
    /// its background, so the scene runs under it too.
    func sceneChrome() -> some View {
        background { AppScene() }
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

/// A screen that scrolls on the app's ground.
///
/// Every browsing screen uses it, which is what keeps their margins, their
/// maximum width and their spacing identical without any of them saying so.
struct SceneScrollView<Content: View>: View {
    /// Between blocks. Home's tile grid sets its own gap (#518); every other
    /// screen keeps the large step.
    var spacing: CGFloat = DesignTokens.Spacing.large
    /// Told whether the screen's own large title has scrolled under the bar
    /// (#524). A screen that names itself in its content passes this and
    /// puts the name in the bar only then, so the name is on screen once.
    var onPassesHeader: ((Bool) -> Void)?
    /// The screen's large title, drawn as the first row. A tab root whose bar
    /// holds the status chip passes it and keeps its bar inline: the system
    /// hides a bar's centre item while it shows a large title, so the chip
    /// was never on screen above one.
    var title: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                if let title {
                    Text(title)
                        .font(DesignTokens.Typography.screenTitle)
                        .foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
            .frame(maxWidth: DesignTokens.Layout.maximumContentWidth)
            .frame(maxWidth: .infinity)
            .padding(DesignTokens.Spacing.large)
        }
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y + geometry.contentInsets.top > Self.headerHeight
        } action: { _, passed in
            onPassesHeader?(passed)
        }
        .sceneChrome()
    }

    /// Roughly where a screen title in the content leaves the top: the padding
    /// above it and most of a large title's line.
    private static var headerHeight: CGFloat { DesignTokens.Spacing.large + DesignTokens.Layout.minimumTouchTarget }
}
