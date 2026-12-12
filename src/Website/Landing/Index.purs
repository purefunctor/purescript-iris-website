module Website.Landing.Index (component) where

import Prelude

import Effect (Effect)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (ReactComponent, element)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.ContentShell as ContentShell
import Website.Components.Icon as Icon
import Website.Landing.Benchmarks (benchmarks)
import Website.Landing.Hero as Hero
import Website.Landing.Output (output)
import Website.Landing.Specs as Specs
import Website.Landing.Toolchain (toolchain)
import Yoga.React.DOM as DOM

foreign import enableCopyEditing :: Effect (Effect Unit)

styles = StyleX.create
  { page:
      { display: "grid"
      , gridTemplateColumns: "minmax(0, 1fr)"
      , "--section-gap": "clamp(24px, 3vw, 40px)"
      , gap: "var(--section-gap)"
      , paddingBlockStart: "clamp(14px, 3vw, 40px)"
      , paddingBlockEnd: "var(--section-gap)"
      , color: "var(--text-primary)"
      , fontSize: "clamp(16px, 1.45vw, 19px)"
      , lineHeight: 1.5
      }
  , rule: { borderStyle: "none", height: 1, backgroundColor: "var(--border-default)" }
  , section: { display: "grid", gridTemplateColumns: "minmax(0, 1fr)", gap: 22 }
  , title:
      { fontSize: "clamp(32px, 3.7vw, 48px)"
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , fontWeight: 580
      , lineHeight: 1.05
      }
  , body: { color: "var(--text-secondary)", maxWidth: "60ch", textWrap: "pretty" }
  , copy: { display: "grid", alignContent: "start", gap: 18 }
  , project:
      { display: "grid"
      , gridTemplateColumns: StyleX.conditionalValue "1fr 2fr auto"
          [ StyleX.conditionalCase breakpoints.upTo720 "1fr auto" ]
      , gap: 14
      , alignItems: "center"
      , paddingBlockStart: 22
      , color: { default: "var(--text-primary)", ":hover": "var(--accent-text)" }
      , textDecoration: "none"
      }
  , description:
      { gridColumn:
          StyleX.conditionalValue "2" [ StyleX.conditionalCase breakpoints.upTo720 "1 / -1" ]
      }
  , arrow: { gridArea: "1 / -2" }
  , projectTitle: { fontSize: 23, fontWeight: 600, letterSpacing: "-0.03em" }
  }

styleProps = StyleX.recordProps styles

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "LandingPage" \_ -> Hooks.do
  Hooks.useEffectOnce enableCopyEditing
  let
    rule = DOM.hr styleProps.rule
    content = { className: ContentShell.contentShell.className, id: "content", tabIndex: -1 }
  pure $ DOM.main content $ DOM.div styleProps.page
    [ Hero.hero
    , element Specs.component {}
    , output
    , toolchain
    , benchmarks
    , rule
    , DOM.section styleProps.section
        [ DOM.h2 styleProps.title "Built with Iris"
        , DOM.div styleProps.copy
            [ project "Iris Playground" "/playground/"
                "Edit PureScript in the browser and see the JavaScript it produces. Select a line in either pane to trace it back to the other."
            , project "iris-lang.com" "https://github.com/purefunctor/purescript-iris-website"
                "This site uses PureScript for its React components and StyleX for their styles. The same build compiles the examples above."
            ]
        ]
    , rule
    ]
  where
  project title href body = DOM.a { href, className: styleProps.project.className }
    [ DOM.h3 styleProps.projectTitle title
    , DOM.p (StyleX.props [ styles.body, styles.description ]) body
    , DOM.span styleProps.arrow (element Icon.arrowRight { "aria-hidden": true, focusable: false })
    ]
