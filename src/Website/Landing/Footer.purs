module Website.Landing.Footer (component) where

import Prelude

import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (ReactComponent)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.ContentShell as ContentShell
import Yoga.React.DOM as DOM

styles = StyleX.create
  { columns:
      { display: "grid"
      , gridTemplateColumns: StyleX.conditionalValue "repeat(4, minmax(0, 1fr))"
          [ StyleX.conditionalCase breakpoints.upTo720 "repeat(2, minmax(0, 1fr))" ]
      , columnGap: 20
      , rowGap: 32
      , paddingBlockEnd: "clamp(40px, 5vw, 80px)"
      , fontSize: "clamp(14px, 1.2vw, 16px)"
      }
  , wordmark:
      { fontSize: StyleX.conditionalValue "min(4.6vw, 60px)"
          [ StyleX.conditionalCase breakpoints.upTo720 "min(8.5vw, 54px)" ]
      , width: "min-content"
      , fontWeight: 650
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.05em"
      , lineHeight: 0.9
      , placeSelf: "start"
      , textDecoration: "none"
      , color: { default: "var(--text-primary)", ":hover": "var(--accent-text)" }
      }
  , column: { display: "grid", justifyItems: "start", alignContent: "start", gap: 8 }
  , heading: { fontSize: "inherit", fontWeight: 620, marginBlockEnd: 6 }
  , credit: { gridColumn: "1 / -1", fontSize: 14, color: "var(--text-tertiary)" }
  , creditLink: { textDecoration: "underline" }
  , link:
      { color: { default: "var(--text-secondary)", ":hover": "var(--accent-text)" }
      , textDecoration: { default: "none", ":hover": "underline" }
      , textUnderlineOffset: 3
      , outlineOffset: 3
      }
  }

styleProps = StyleX.recordProps styles

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "LandingFooter" \_ ->
  pure $ DOM.footer ContentShell.contentShell $ DOM.div styleProps.columns
    [ DOM.a
        { className: styleProps.wordmark.className
        , href: "#top"
        , "aria-label": "PureScript :: IRIS, back to top"
        }
        "PureScript :: IRIS"
    , column "Documentation"
        [ link "Get started" "/docs/getting-started/"
        , link "Installation" "/docs/installation/"
        , link "Language server" "/docs/language-server/"
        , link "Formatting" "/docs/formatting/"
        ]
    , column "Project"
        [ link "Playground" "/playground/"
        , link "Compiler source" "https://github.com/purefunctor/purescript-iris"
        , link "Releases" "https://github.com/purefunctor/purescript-iris/releases"
        , link "VS Code extension" "https://github.com/purefunctor/purescript-iris-vscode"
        ]
    , column "PureScript"
        [ link "PureScript.org" "https://www.purescript.org/"
        , link "Pursuit" "https://pursuit.purescript.org/"
        , link "Registry" "https://github.com/purescript/registry"
        , link "Spago" "https://github.com/purescript/spago"
        ]
    , DOM.p styleProps.credit
        [ DOM.text "Artwork adapted from the "
        , creditLink "PureScript logo" "https://github.com/purescript/logo"
        , DOM.text " by Gareth Hughes (2014), licensed under "
        , creditLink "CC BY 4.0" "https://creativecommons.org/licenses/by/4.0/"
        , DOM.text "."
        ]
    ]
  where
  column heading links = DOM.nav { className: styleProps.column.className, "aria-label": heading }
    ([ DOM.h2 styleProps.heading heading ] <> links)
  link label href = DOM.a { className: styleProps.link.className, href } label
  creditLink label href =
    DOM.a { className: (StyleX.props [ styles.link, styles.creditLink ]).className, href } label
