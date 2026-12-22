# Home tiles and loading placeholders

Rendered: 22 December 2026, from the Mock build on a 402 pt wide simulator.

Each image is the same state twice: the app before the redraw on the left, after
it on the right. The counts are made up for the picture; the Mock backend
reports no learned cards.

| Image                   | State                                                    |
| ----------------------- | -------------------------------------------------------- |
| `known-and-learned.png` | The two figure tiles and the first region cards          |
| `regions.png`           | Every region card, one of them learned through           |
| `first-flags.png`       | Three countries known and none learned                   |
| `loading-home.png`      | Home before the backend's counts have arrived            |
| `loading-content.png`   | The placeholder shared by the catalogue and deck screens |

The rules the right-hand side follows are in
[16-ios-design-language.md](../../16-ios-design-language.md), sections 4.5, 4.8
and 5. The images are a reference for those rules, not a pixel-perfect
specification: spacing, type and colour come from `DesignTokens`.
