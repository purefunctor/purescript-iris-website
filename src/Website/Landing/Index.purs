module Website.Landing.Index (component) where

import Prelude

import Data.Array (index, length, snoc)
import Data.Maybe (Maybe(..), fromMaybe)
import Data.Nullable (Nullable, null)
import Data.String (Pattern(..), split, stripPrefix)
import Data.Tuple.Nested ((/\))
import Effect (Effect)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (JSX, ReactComponent, Ref, element, fragment)
import React.Basic.Events (handler_)
import React.Basic.Hooks as Hooks
import Web.DOM.Element (Element)
import Website.Breakpoints (breakpoints)
import Website.Components.ButtonStyles (buttons)
import Website.Components.CodeBlock as CodeBlock
import Website.Components.ContentShell as ContentShell
import Website.Components.Icon as Icon
import Website.Components.Tabs as Tabs
import Website.Components.TypeHint as TypeHint
import Website.Landing.Benchmarks as Benchmarks
import Website.Landing.Example.Agent as Agent
import Website.Landing.Example.Handler as Handler
import Website.Landing.Hero as Hero
import Website.Landing.QueryGraph as QueryGraph
import Website.Landing.Replay as Replay
import Website.Landing.Terminal as Terminal
import Yoga.React.DOM as DOM

type Compiled = { source :: String, output :: String }

foreign import examples ::
  { point :: Compiled, hello :: Compiled, nonZero :: Compiled, factorial :: Compiled }
foreign import logSource :: String
foreign import intDivSource :: String
foreign import enableCopyEditing :: Effect (Effect Unit)
foreign import healthSource :: String
foreign import agentSource :: String
foreign import handlerExample ::
  { source :: String
  , incomplete :: String
  , branches :: { reply :: Int, start :: Int, succeed :: Int, fail :: Int }
  , warning :: { message :: String, line :: Int, token :: Int }
  }
foreign import chatScroll ::
  ReactComponent
    { className :: String
    , ariaLabel :: String
    , scrollableNodeProps :: { className :: String }
    , children :: Array JSX
    }
foreign import observeChat :: Ref (Nullable Element) -> Effect (Effect Unit)
foreign import followChat :: Ref (Nullable Element) -> Effect Unit
foreign import autoplay ::
  Ref (Nullable Element) ->
  Array (Effect Unit) ->
  { comment :: Effect Unit, warn :: Effect Unit, restore :: Effect Unit } ->
  Effect (Effect Unit)
foreign import hintLines :: String -> String -> TypeHint.Lines

data Preview = Complete | Commented | Warned

derive instance Eq Preview

data Example = Hello | Equality | Recursion | Newtypes

derive instance Eq Example

exampleLabel :: Example -> String
exampleLabel = case _ of
  Hello -> "Hello World"
  Equality -> "Deriving Eq"
  Newtypes -> "Newtypes"
  Recursion -> "Tail calls"

spin = StyleX.keyframes { from: { transform: "rotate(0deg)" }, to: { transform: "rotate(360deg)" } }

reveal = StyleX.keyframes
  { "0%": { opacity: 0, transform: "translateY(4px)", color: "transparent" }
  , "4%": { opacity: 1, transform: "none", color: "transparent" }
  , "9%": { color: "#743708" }
  , "91%": { color: "#743708" }
  , "96%": { opacity: 1, transform: "none", color: "transparent" }
  , "100%": { opacity: 0, transform: "translateY(4px)", color: "transparent" }
  }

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
  , outputFiles: { display: "grid", gap: 18 }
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
  , files: { position: "relative", alignContent: "start", "--highlight-duration": "240ms" }
  , filePanel:
      { display: "grid"
      , gridTemplateColumns: "minmax(0, 1fr)"
      , gridTemplateRows: "subgrid"
      , gridRowEnd: "span 2"
      , rowGap: 18
      }
  , fileList:
      { display: "flex"
      , position: "absolute"
      , insetBlockStart: 1
      , insetInlineStart: "calc(1px + var(--code-inset))"
      , height: "calc(29px + 2 * var(--code-inset))"
      , zIndex: 1
      }
  , fileTab:
      { display: "flex"
      , alignItems: "center"
      , paddingInline: StyleX.conditionalValue 12 [ StyleX.conditionalCase breakpoints.upTo400 8 ]
      , fontFamily: "var(--font-mono)"
      , fontSize: 12
      , cursor: "default"
      , color:
          { default: "var(--text-tertiary)"
          , ":hover": "var(--text-primary)"
          , "[data-selected]": "var(--accent-text)"
          }
      , boxShadow: { default: "none", "[data-selected]": "inset 0 -2px var(--accent-text)" }
      , outline: { default: "none", "[data-focus-visible]": "2px solid var(--focus-ring)" }
      , outlineOffset: -4
      }
  , anchor: { display: "block", position: "relative", marginInline: 18 }
  , marker:
      { display: "inline-block"
      , verticalAlign: "bottom"
      , overflow: "hidden"
      , whiteSpace: "pre"
      , color: "var(--syn-comment)"
      , transitionProperty: "width"
      , transitionDuration: { default: "320ms", "@media (prefers-reduced-motion: reduce)": "0ms" }
      , transitionTimingFunction: "ease-in-out"
      }
  , expanded: { width: "3ch" }
  , collapsed: { width: "0ch", "::after": { content: "'-- '" } }
  , diagnostic:
      { display: "grid"
      , position: "absolute"
      , insetBlockEnd: 5
      , insetInlineStart: "clamp(0px, 100% - 38ch, 16ch)"
      , width: "min(38ch, 100%)"
      , animationDelay: "250ms"
      , animationFillMode: "both"
      , animationName: { default: reveal, "@media (prefers-reduced-motion: reduce)": "none" }
      , animationDuration: "2900ms"
      , animationTimingFunction: "ease-out"
      , gridTemplateColumns: "auto minmax(0, 1fr)"
      , gap: 8
      , padding: "7px 10px"
      , color: "#743708"
      , backgroundColor: "#fff5e1"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderColor: "#d68b14"
      , boxShadow: "0 3px 10px #33162e26"
      , borderRadius: 6
      , pointerEvents: "none"
      , fontSize: 12
      , lineHeight: 1.5
      , userSelect: "none"
      , whiteSpace: "pre-wrap"
      , overflowWrap: "anywhere"
      }
  , warningIcon: { display: "flex", marginBlockStart: 2, fontSize: 14 }
  , failed: { color: "#ad2152" }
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
  , scroll: { height: 322 }
  , fades:
      { "--fade-top": { "[data-above]": "transparent" }
      , "--fade-bottom": { "[data-below]": "transparent" }
      , maskImage:
          "linear-gradient(var(--fade-top, black), black 18px, black calc(100% - 18px), var(--fade-bottom, black))"
      , overscrollBehaviorY: "none"
      , outlineOffset: -2
      }
  , messages:
      { display: "grid"
      , alignContent: "start"
      , gap: 12
      , padding: "18px 16px"
      , gridTemplateColumns: "minmax(0, 1fr)"
      }
  , tool:
      { fontSize: 13
      , color: "var(--text-secondary)"
      , overflowWrap: "anywhere"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderColor: "var(--border-subtle)"
      , borderRadius: 11
      , cornerShape: "squircle"
      , "--turn": { "[open]": "0deg" }
      }
  , toolLabel:
      { cursor: "default"
      , display: "flex"
      , alignItems: "center"
      , gap: 9
      , padding: "8px 10px"
      , listStyle: "none"
      , borderRadius: 10
      , cornerShape: "squircle"
      , backgroundColor: { default: "transparent", ":hover": "#fff3fa" }
      , color: { default: "inherit", ":hover": "var(--accent-text)" }
      }
  , spinner:
      { animationDuration: "900ms"
      , animationIterationCount: "infinite"
      , animationName: { default: spin, "@media (prefers-reduced-motion: reduce)": "none" }
      , animationTimingFunction: "linear"
      , display: "inline-flex"
      }
  , disclosure:
      { display: "flex", marginInlineStart: "auto", transform: "rotate(var(--turn, -90deg))" }
  , toolOutput:
      { whiteSpace: "pre-wrap"
      , fontFamily: "var(--font-mono)"
      , fontSize: 12
      , padding: 10
      , borderBlockStart: "1px solid var(--border-default)"
      , backgroundColor: "#faf5f8"
      , borderRadius: "0 0 10px 10px"
      , cornerShape: "squircle"
      }
  , request:
      { justifySelf: "end"
      , padding: "8px 12px"
      , backgroundColor: "#fce6f4"
      , borderRadius: "12px 12px 3px 12px"
      , cornerShape: "squircle"
      }
  , reply:
      { textWrap: "pretty"
      , justifySelf: "start"
      , maxWidth: "92%"
      , padding: "8px 12px"
      , borderRadius: "12px 12px 12px 3px"
      , cornerShape: "squircle"
      , backgroundColor: "#f6f3f6"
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
  edited /\ setEdited <- Hooks.useState true
  preview /\ setPreview <- Hooks.useState' Complete
  panel <- Hooks.useRef null
  session /\ setSession <- Hooks.useState { prompt: Handler.prompt, steps: [] }
  let initial = { position: 0, highlight: [], entries: [] }
  replay /\ setReplay <- Hooks.useState initial
  let
    branches = handlerExample.branches
    apply line change = setReplay \current ->
      { position: current.position + 1, highlight: [ line ], entries: change current.entries }
    chat =
      { reply: \text -> apply branches.reply (_ `snoc` Replay.Reply text)
      , start: \id name -> apply branches.start (_ `snoc` Replay.Tool id name Nothing)
      , succeed: \id output ->
          apply branches.succeed (map (Replay.finish id (Agent.Success output)))
      , fail: \id error -> apply branches.fail (map (Replay.finish id (Agent.Failure error)))
      }
    run prompt handle = setSession (const { prompt, steps: map handle Replay.events })
  Hooks.useEffectOnce do
    Handler.start { run } chat
    pure (pure unit)
  Hooks.useEffect (length session.steps) $ autoplay panel session.steps
    { comment: setPreview Commented, warn: setPreview Warned, restore: setPreview Complete }
  Hooks.useEffectOnce (observeChat panel)
  Hooks.useEffect replay.position do
    followChat panel
    pure (pure unit)
  Hooks.useEffectOnce enableCopyEditing
  let
    icon glyph = element glyph { "aria-hidden": true, focusable: false }
    warning =
      { line: handlerExample.warning.line - 1
      , content: DOM.span styleProps.anchor
          $ if preview /= Warned
            then mempty
            else DOM.span
              { className: styleProps.diagnostic.className
              , role: "status"
              , "aria-label": "Warning"
              }
              [ DOM.span styleProps.warningIcon (icon Icon.triangleAlert)
              , DOM.span styleProps.stack
                  (map (DOM.span {}) (split (Pattern "\n\n") handlerExample.warning.message))
              ]
      }
    tool glyph label result = DOM.details styleProps.tool
      [ DOM.summary styleProps.toolLabel
          [ glyph, DOM.text label, DOM.span styleProps.disclosure (icon Icon.chevronDown) ]
      , DOM.div styleProps.toolOutput result
      ]
    entry = case _ of
      Replay.Reply text -> DOM.p styleProps.reply text
      Replay.Tool _ name Nothing -> DOM.div styleProps.tool $ DOM.div styleProps.toolLabel
        [ DOM.span styleProps.spinner (icon Icon.loaderCircle), DOM.text (name <> "…") ]
      Replay.Tool _ name (Just (Agent.Success output)) -> tool (icon Icon.checkCircle) name output
      Replay.Tool _ name (Just (Agent.Failure error)) ->
        tool (DOM.span styleProps.failed (icon Icon.circleX)) (name <> " · Failed") error
    next = index session.steps replay.position
    control = DOM.button
      { type: "button"
      , className: (StyleX.props [ buttons.base, buttons.white, styles.control ]).className
      , onClick: handler_ (fromMaybe (setReplay (const initial)) next)
      }
      ( if replay.position == 0
        then "Start task"
        else case next of
          Nothing -> "Start over"
          Just _ -> "Next step"
      )
    commented = preview /= Complete
    source = if commented then handlerExample.incomplete else handlerExample.source
    render = hints "Handler.purs" source
    tokens line i text
      | line + 1 == branches.reply && i == 0 = fragment
        [ DOM.text text
        , DOM.span
            { className:
                ( StyleX.props
                    [ styles.marker, if commented then styles.expanded else styles.collapsed ]
                ).className
            , "data-comment-marker": true
            , "aria-hidden": not commented
            }
            (if commented then "-- " else "")
        ]
      | line + 1 == branches.reply && commented =
        DOM.text (fromMaybe text (stripPrefix (Pattern "-- ") text))
      | preview == Warned =
        underline handlerExample.warning.line handlerExample.warning.token render line i text
      | otherwise = render line i text
    handlerTab = CodeBlock.codeTab tokens (Just warning)
      ( block CodeBlock.PureScript "Handler.purs" source
          (if commented then [] else replay.highlight)
      )
    agentTab = CodeBlock.codeTab (hints "Agent.purs" agentSource) Nothing
      (block CodeBlock.PureScript "Agent.purs" agentSource [])
    options = [ Hello, Equality, Recursion, Newtypes ]
    selected = fromMaybe Hello (index options position)
    step label delta icon = DOM.button
      { type: "button"
      , "aria-label": label
      , className: (StyleX.props [ buttons.base, buttons.white, styles.step ]).className
      , onClick: handler_ (select (\i -> mod (i + delta) (length options)))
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
    javascript filename code = CodeBlock.codeBlock (block CodeBlock.JavaScript filename code [])
    output = javascript "index.js" example.code.output
    outputWith filename code = DOM.div styleProps.outputFiles [ output, javascript filename code ]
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
    , DOM.section styleProps.columns
        [ DOM.div styleProps.copy
            [ DOM.h2 styleProps.title "A taste of PureScript"
            , DOM.p styleProps.body
                "Here’s how you might write a coding agent SDK in PureScript. Purely functional programming makes state and effects explicit, so you can follow what changes as the system grows."
            , DOM.p styleProps.body
                [ DOM.text "The agent sends an event for each reply, tool call and result. The "
                , DOM.code styleProps.inlineCode "update"
                , DOM.text " function matches each event to an action in the chat."
                ]
            , DOM.div { className: styleProps.window.className, ref: DOM.reactRef panel }
                [ DOM.div styleProps.windowBar [ icon Icon.bot, DOM.text "Coding agent", control ]
                , element chatScroll
                    { className: styleProps.scroll.className
                    , ariaLabel: "Agent conversation"
                    , scrollableNodeProps: styleProps.fades
                    , children:
                        [ DOM.div
                            { className: styleProps.messages.className
                            , role: "log"
                            , "aria-label": "Agent replay"
                            }
                            ( [ DOM.p styleProps.request session.prompt ]
                                <> map entry replay.entries
                            )
                        ]
                    }
                ]
            ]
        , Tabs.tabs
            { label: "Coding agent files"
            , classes:
                { root: styleProps.files.className
                , list: styleProps.fileList.className
                , tab: styleProps.fileTab.className
                , panel: styleProps.filePanel.className
                }
            , items:
                [ handlerTab
                    { panel = fragment
                        [ handlerTab.panel
                        , DOM.p styleProps.body
                            [ DOM.text "Leave out the "
                            , DOM.code styleProps.inlineCode "Message"
                            , DOM.text
                                " case and the chat loses every reply. Iris flags the missing pattern before you run the code."
                            ]
                        ]
                    }
                , agentTab
                    { panel = fragment
                        [ agentTab.panel
                        , DOM.p styleProps.body
                            [ DOM.text
                                "Two tools can finish in a different order than they started. The "
                            , DOM.code styleProps.inlineCode "CallId"
                            , DOM.text " connects each result to the right tool call."
                            ]
                        ]
                    }
                ]
            }
        ]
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
                Hello -> outputWith "Effect.Console/foreign.js" logSource
                Newtypes -> outputWith "runtime.js" intDivSource
                _ -> output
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
            , CodeBlock.codeBlockWith (underline 9 1 (\_ _ -> DOM.text)) Nothing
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
        , CodeBlock.codeBlockWith (underline 12 1 (hints "Health.purs" healthSource)) Nothing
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
  underline target start render line index text =
    let
      token = render line index text
    in
      if line + 1 == target && index >= start then DOM.span styleProps.squiggle token else token
  layer active =
    DOM.div (StyleX.props [ styles.layer, StyleX.conditional (not active) styles.inactive ])
  stableBlock sizes active = DOM.div styleProps.stack
    ([ DOM.div (StyleX.props [ styles.layer, styles.stack ]) active ] <> sizes)
  project title href body = DOM.a { href, className: styleProps.project.className }
    [ DOM.h3 styleProps.projectTitle title
    , DOM.p (StyleX.props [ styles.body, styles.description ]) body
    , DOM.span styleProps.arrow (element Icon.arrowRight { "aria-hidden": true, focusable: false })
    ]
  hints filename code = TypeHint.render (hintLines filename code)
  block language filename code highlight =
    { code
    , filename
    , highlight
    , language
    , lineNumbers: false
    , note: Nothing
    , surface: CodeBlock.Flat
    }
