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
import Website.Landing.Terminal as Terminal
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
  , columns:
      { display: "grid"
      , gap: 20
      , gridTemplateColumns: StyleX.conditionalValue "repeat(2, minmax(0, 1fr))"
          [ StyleX.conditionalCase breakpoints.upTo800 "minmax(0, 1fr)" ]
      }
  , title:
      { fontSize: "clamp(32px, 3.7vw, 48px)"
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , fontWeight: 580
      , lineHeight: 1.05
      }
  , body: { color: "var(--text-secondary)", maxWidth: "60ch", textWrap: "pretty" }
  , inlineCode:
      { fontSize: "0.88em"
      , fontWeight: 500
      , letterSpacing: "-0.025em"
      , color: "var(--text-primary)"
      }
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
    , rule
    , DOM.section styleProps.columns
        [ DOM.div styleProps.copy
            [ DOM.h2 styleProps.title "Built for coding agents"
            , DOM.p styleProps.body
                [ DOM.code styleProps.inlineCode "iris watch"
                , DOM.text
                    " starts a local build server. It keeps your project and its dependencies in memory and rebuilds as you edit."
                ]
            , DOM.p styleProps.body
                [ DOM.text "Your agent can query the same server from the command line with "
                , DOM.code styleProps.inlineCode "iris watch query"
                , DOM.text " or over MCP with "
                , DOM.code styleProps.inlineCode "iris watch mcp"
                , DOM.text
                    ". Either way, it can look up types, find definitions and check for errors."
                ]
            ]
        , element Terminal.component {}
        ]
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
