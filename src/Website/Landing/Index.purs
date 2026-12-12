module Website.Landing.Index (component) where

import Prelude

import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (ReactComponent, element)
import React.Basic.Events (handler_)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.ContentShell as ContentShell
import Website.Components.Icon as Icon
import Website.Landing.Benchmarks as Benchmarks
import Website.Landing.Hero as Hero
import Website.Landing.Output (output)
import Website.Landing.QueryGraph as QueryGraph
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
  , bar:
      { display: "flex"
      , alignItems: "center"
      , justifyContent: "space-between"
      , flexWrap: "wrap"
      , gap: 18
      }
  , buttons:
      { display: "flex"
      , padding: 4
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , gap: 3
      , backgroundColor: "var(--surface-2)"
      , boxShadow: "var(--pressed)"
      }
  , button:
      { cursor: "default"
      , fontSize: "clamp(12px, 1.2vw, 15px)"
      , fontWeight: 550
      , borderRadius: 999
      , cornerShape: "squircle"
      , paddingBlock: 7
      , paddingInline: "clamp(6px, 1.2vw, 16px)"
      , color: "var(--text-primary)"
      , backgroundColor:
          { default: "transparent", ":hover": "#ffffff88", "[aria-pressed=true]": "white" }
      , boxShadow:
          { default: "none", "[aria-pressed=true]": "var(--raised)", ":active": "var(--pressed)" }
      }
  , copy: { display: "grid", alignContent: "start", gap: 18 }
  , window:
      { backgroundColor: "white"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderColor: "var(--border-default)"
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , overflow: "hidden"
      , boxShadow: "0 1px 2px #38163212, 0 8px 20px #38163208"
      , fontSize: "clamp(14px, 1.2vw, 16px)"
      }
  , windowBar:
      { display: "flex"
      , alignItems: "center"
      , gap: 10
      , minHeight: 50
      , padding: "8px 8px 8px 12px"
      , backgroundImage: "linear-gradient(white, #faf5f8)"
      , borderBlockEnd: "1px solid var(--border-default)"
      , fontWeight: 600
      }
  , comparison:
      { marginInlineStart: "auto"
      , paddingInlineEnd: 6
      , color: "var(--accent-text)"
      , fontSize: "clamp(12px, 1.1vw, 14px)"
      }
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
  edited /\ setEdited <- Hooks.useState true
  Hooks.useEffectOnce enableCopyEditing
  let
    icon glyph = element glyph { "aria-hidden": true, focusable: false }
    button pressed action label = DOM.button
      { type: "button"
      , className: styleProps.button.className
      , "aria-pressed": pressed
      , onClick: handler_ action
      }
      label
    benchmark id glyph title comparison chart =
      DOM.figure { id, className: styleProps.window.className }
        [ DOM.figcaption styleProps.windowBar
            [ icon glyph, DOM.text title, DOM.span styleProps.comparison comparison ]
        , chart
        ]
    rule = DOM.hr styleProps.rule
    content = { className: ContentShell.contentShell.className, id: "content", tabIndex: -1 }
  pure $ DOM.main content $ DOM.div styleProps.page
    [ Hero.hero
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
    , rule
    , DOM.section { id: "benchmarks", className: styleProps.section.className }
        [ DOM.h2 styleProps.title "Build times"
        , DOM.p {}
            "Iris is built for speed. It compiles independent modules in parallel and reuses work across edits."
        , DOM.div styleProps.columns
            [ benchmark "benchmarks-cold" Icon.snowflake "Cold build" "12.8× faster than purs"
                Benchmarks.cold
            , benchmark "benchmarks-hot" Icon.flame "Hot build" "6.9× faster than purs"
                Benchmarks.hot
            ]
        , Benchmarks.methodology
        ]
    , rule
    , DOM.section styleProps.section
        [ DOM.h2 styleProps.title "Inside an incremental build"
        , DOM.div styleProps.bar
            [ DOM.p styleProps.body
                [ DOM.text "Changing "
                , DOM.code styleProps.inlineCode "pageSize"
                , DOM.text
                    " from 10 to 100 leaves the module outline unchanged, so Iris can reuse the resolved names and exports."
                ]
            , DOM.div
                { className: styleProps.buttons.className
                , role: "group"
                , "aria-label": "Build to inspect"
                }
                [ button (not edited) (setEdited (const false)) "First build"
                , button edited (setEdited (const true)) "After edit"
                ]
            ]
        , QueryGraph.graph edited
        ]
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
