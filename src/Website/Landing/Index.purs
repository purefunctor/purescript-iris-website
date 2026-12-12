module Website.Landing.Index (component) where

import Prelude

import Data.Array (index, length)
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (JSX, ReactComponent, element)
import React.Basic.Events (handler_)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.ButtonStyles (buttons)
import Website.Components.CodeBlock as CodeBlock
import Website.Components.ContentShell as ContentShell
import Website.Components.Icon as Icon
import Website.Landing.Benchmarks as Benchmarks
import Website.Landing.Hero as Hero
import Website.Landing.QueryGraph as QueryGraph
import Website.Landing.Terminal as Terminal
import Yoga.React.DOM as DOM

type Compiled = { source :: String, output :: String }

foreign import examples ::
  { point :: Compiled, hello :: Compiled, nonZero :: Compiled, factorial :: Compiled }
foreign import logSource :: String
foreign import intDivSource :: String
foreign import enableCopyEditing :: Effect (Effect Unit)
foreign import healthSource :: String
foreign import renderHint :: String -> String -> String -> String -> Int -> Int -> String -> JSX

data Example = Hello | Equality | Recursion | Newtypes

derive instance Eq Example

exampleLabel :: Example -> String
exampleLabel = case _ of
  Hello -> "Hello World"
  Equality -> "Deriving Eq"
  Newtypes -> "Newtypes"
  Recursion -> "Tail calls"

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
  , stack: { display: "grid", gridTemplateColumns: "minmax(0, 1fr)" }
  , layer: { gridArea: "1 / 1" }
  , inactive: { visibility: "hidden" }
  , sourceSize:
      { marginBlockEnd:
          StyleX.conditionalValue "0" [ StyleX.conditionalCase breakpoints.upTo400 "1lh" ]
      }
  , outputSize:
      { maxHeight:
          StyleX.conditionalValue "none" [ StyleX.conditionalCase breakpoints.upTo800 "50svh" ]
      }
  , helloOutput: { display: "grid", gap: 18 }
  , slideTitle: { fontSize: "clamp(18px, 2.1vw, 23px)", fontWeight: 600, letterSpacing: "-0.03em" }
  , galleryNav:
      { display: "flex"
      , alignItems: "center"
      , gap: 8
      , fontVariantNumeric: "tabular-nums"
      , fontSize: 14
      }
  , step: { width: 40, height: 40, paddingInline: 0, justifyContent: "center", fontSize: 18 }
  , previous: { display: "flex", transform: "rotate(180deg)" }
  , squiggle:
      { textDecoration: "underline wavy #dc3048 1px"
      , textDecorationSkipInk: "none"
      , textUnderlineOffset: 3
      }
  , debugTitle:
      { fontSize: StyleX.conditionalValue "min(3.7vw, 48px)"
          [ StyleX.conditionalCase breakpoints.upTo800 "min(7.8vw, 40px)" ]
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
  , binding:
      { font: "inherit"
      , color: "inherit"
      , textDecoration: "inherit"
      , cursor: "help"
      , textAlign: "inherit"
      , userSelect: "text"
      , backgroundColor:
          { default: "transparent", ":hover": "#ffc1e9", ":focus-visible": "#ffc1e9" }
      }
  , tooltip:
      { backgroundColor: "#30182b"
      , color: "#fff6fb"
      , padding: "7px 10px"
      , fontFamily: "var(--font-mono)"
      , fontSize: 13
      , lineHeight: 1.5
      , borderRadius: 10
      , cornerShape: "squircle"
      , boxShadow: "0 3px 10px #33162e26"
      , whiteSpace: "pre-wrap"
      , overflowWrap: "anywhere"
      , maxWidth: "min(54ch, 90vw)"
      , pointerEvents: "none"
      }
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
  , control:
      { marginInlineStart: "auto"
      , borderRadius: "calc(var(--window-radius) - 9px)"
      , fontSize: 12
      , paddingInline: 10
      , minWidth: "6.5em"
      , justifyContent: "center"
      , height: 34
      , flexShrink: 0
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
  position /\ select <- Hooks.useState 0
  runtime /\ setRuntime <- Hooks.useState false
  edited /\ setEdited <- Hooks.useState true
  Hooks.useEffectOnce enableCopyEditing
  let
    icon glyph = element glyph { "aria-hidden": true, focusable: false }
    options = [ Hello, Equality, Recursion, Newtypes ]
    selected = fromMaybe Hello (index options position)
    step label delta icon = DOM.button
      { type: "button"
      , "aria-label": label
      , className: (StyleX.props [ buttons.base, buttons.white, styles.step ]).className
      , onClick: handler_ do
          setRuntime (const false)
          select (\i -> mod (i + delta) (length options))
      }
      icon
    arrow = element Icon.arrowRight { "aria-hidden": true, focusable: false }
    button pressed action label = DOM.button
      { type: "button"
      , className: styleProps.button.className
      , "aria-pressed": pressed
      , onClick: handler_ action
      }
      label
    exampleFor = case _ of
      Hello ->
        { name: "Hello"
        , code: examples.hello
        , caption:
            "Iris exports the function that log returns as main. Importing the module prints nothing. Calling main() prints “Hello, world!”"
        }
      Equality ->
        { name: "Point"
        , code: examples.point
        , caption:
            "Derive Eq and Iris compares the coordinates with JavaScript’s === operator. If the first pair differs, it skips the second comparison."
        }
      Newtypes ->
        { name: "NonZero"
        , code: examples.nonZero
        , caption:
            "The type checker requires a NonZero divisor. Iris erases the wrapper, so divide takes a plain integer without allocating a NonZero object."
        }
      Recursion ->
        { name: "Factorial"
        , code: examples.factorial
        , caption:
            "The recursive call comes last, so Iris turns it into a while loop. Each iteration updates the running product without growing the call stack."
        }
    example = exampleFor selected
    exampleFile = example.name <> ".purs"
    output = block CodeBlock.JavaScript "index.js" example.code.output []
    switchFile = DOM.button
      { type: "button"
      , className: (StyleX.props [ buttons.base, buttons.white, styles.control ]).className
      , onClick: handler_ (setRuntime not)
      }
      (if runtime then "Back to index.js" else "View runtime.js")
    sourceSize option = CodeBlock.codeBlockSize styles.sourceSize (exampleFor option).code.source
    outputSize option =
      CodeBlock.codeBlockSize (StyleX.conditional (option /= Newtypes) styles.outputSize)
        (exampleFor option).code.output
    caption option = layer (option == selected) (DOM.p styleProps.body (exampleFor option).caption)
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
    , rule
    , DOM.section
        { id: "output"
        , className: styleProps.section.className
        , "aria-labelledby": "gallery-title"
        , "aria-roledescription": "carousel"
        }
        [ DOM.h2 { id: "gallery-title", className: styleProps.title.className }
            "JavaScript for the browser and the server"
        , DOM.div styleProps.columns
            [ DOM.p styleProps.body
                "Iris emits idiomatic JavaScript as ES modules. You can see the optimisations right in the output: Iris turns tail recursion into loops and makes newtypes transparent at runtime."
            ]
        , DOM.div styleProps.bar
            [ DOM.h3 { className: styleProps.slideTitle.className, "aria-live": "polite" }
                (exampleLabel selected)
            , DOM.div styleProps.galleryNav
                [ step "Previous example" (-1) (DOM.span styleProps.previous arrow)
                , DOM.text (show (position + 1) <> " / " <> show (length options))
                , step "Next example" 1 arrow
                ]
            ]
        , DOM.div styleProps.columns
            [ DOM.div styleProps.copy
                [ stableBlock (map sourceSize options)
                    $ CodeBlock.codeBlockWith (hints exampleFile example.code.source) Nothing
                        (block CodeBlock.PureScript exampleFile example.code.source [])
                , DOM.div styleProps.stack (map caption options)
                ]
            , stableBlock (map outputSize options) case selected of
                Hello -> DOM.div styleProps.helloOutput
                  [ CodeBlock.codeBlock output
                  , CodeBlock.codeBlock
                      (block CodeBlock.JavaScript "Effect.Console/foreign.js" logSource [])
                  ]
                Newtypes -> CodeBlock.codeBlockWithAction switchFile
                  if runtime
                  then block CodeBlock.JavaScript "runtime.js" intDivSource []
                  else output
                _ -> CodeBlock.codeBlock output
            ]
        ]
    , rule
    , DOM.section styleProps.columns
        [ DOM.div styleProps.copy
            [ DOM.h2 (StyleX.props [ styles.title, styles.debugTitle ]) "Debug with confidence"
            , DOM.p styleProps.body
                "Iris generates source maps so you can set breakpoints in PureScript and read stack traces in terms of the functions you wrote."
            , DOM.p styleProps.body
                "Both assertions call the same helper. With source maps enabled, Node.js shows exactly which one failed: the response body check on line 12 of Health.purs."
            , CodeBlock.codeBlockWith (underline 9 (\_ _ -> DOM.text)) Nothing
                { filename: "test.log"
                , code:
                    "Error: Expected \"OK\", got \"Ready\"\n\nWithout source maps\n    at index.js:17:47\n    at index.js:9:81\n\nWith source maps\n    at expect (Health.purs:16:3)\n    at checkHealth (Health.purs:12:3)"
                , language: CodeBlock.Shell
                , highlight: []
                , lineNumbers: false
                , note: Nothing
                , surface: CodeBlock.Flat
                }
            ]
        , CodeBlock.codeBlockWith
            ( underline 12
                ( renderHint styleProps.binding.className styleProps.tooltip.className "Health.purs"
                    healthSource
                )
            )
            Nothing
            { code: healthSource
            , filename: "Health.purs"
            , highlight: []
            , language: CodeBlock.PureScript
            , lineNumbers: true
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        ]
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
  underline target render line index text =
    let
      token = render line index text
    in
      if line + 1 == target && index > 0 then DOM.span styleProps.squiggle token else token
  layer active =
    DOM.div (StyleX.props [ styles.layer, StyleX.conditional (not active) styles.inactive ])
  stableBlock sizes active = DOM.div styleProps.stack
    ([ DOM.div (StyleX.props [ styles.layer, styles.stack ]) active ] <> sizes)
  project title href body = DOM.a { href, className: styleProps.project.className }
    [ DOM.h3 styleProps.projectTitle title
    , DOM.p (StyleX.props [ styles.body, styles.description ]) body
    , DOM.span styleProps.arrow (element Icon.arrowRight { "aria-hidden": true, focusable: false })
    ]
  hints = renderHint styleProps.binding.className styleProps.tooltip.className
  block language filename code highlight =
    { code
    , filename
    , highlight
    , language
    , lineNumbers: false
    , note: Nothing
    , surface: CodeBlock.Flat
    }
