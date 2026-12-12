module Website.Landing.Terminal (component) where

import Prelude

import Data.Nullable (Nullable, null)
import Data.String (Pattern(..), split)
import Effect (Effect)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (ReactComponent, Ref, element)
import React.Basic.Events (handler_)
import React.Basic.Hooks as Hooks
import Web.DOM.Element (Element)
import Website.Components.Icon as Icon
import Yoga.React.DOM as DOM

foreign import observe :: Ref (Nullable Element) -> Effect (Effect Unit)
foreign import replay :: Ref (Nullable Element) -> Effect Unit

styles = StyleX.create
  { window:
      { borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , overflow: "hidden"
      , alignSelf: "center"
      , backgroundColor: "#291324"
      , boxShadow: "0 1px 2px #38163222, 0 8px 20px #3816320c"
      , color: "#fff8fc"
      , fontFamily: "var(--font-mono)"
      , fontSize: "clamp(12px, 1.1vw, 14px)"
      }
  , bar:
      { display: "flex"
      , alignItems: "center"
      , gap: 10
      , backgroundImage: "linear-gradient(#53374a, #42283b)"
      , boxShadow: "inset 0 1px #ffffff33, 0 1px #150813"
      , paddingInlineStart: 16
      , paddingInlineEnd: 7
      , height: 44
      }
  , replay:
      { display: { default: "flex", "@media (prefers-reduced-motion: reduce)": "none" }
      , fontFamily: "var(--font-sans)"
      , fontWeight: 550
      , alignItems: "center"
      , gap: 6
      , marginInlineStart: "auto"
      , cursor: "default"
      , padding: "5px 8px"
      , height: 30
      , borderRadius: 999
      , cornerShape: "squircle"
      , color: "inherit"
      , backgroundColor: { default: "transparent", ":hover": "#ffffff20", ":active": "#0002" }
      }
  , screen:
      { padding: "clamp(16px, 2vw, 28px)"
      , display: "grid"
      , gap: 18
      , overflowWrap: "anywhere"
      , whiteSpace: "pre-wrap"
      }
  , prompt: { color: "#ff97ce", userSelect: "none" }
  , answer: { color: "#f7bfe0", marginBlockStart: 5 }
  }

props = StyleX.recordProps styles

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "Terminal" \_ -> Hooks.do
  screen <- Hooks.useRef null
  Hooks.useEffectOnce (observe screen)
  pure $ DOM.div props.window
    [ DOM.div props.bar
        [ element Icon.squareTerminal { "aria-hidden": true, focusable: false }
        , DOM.text "~/iris-lang.com"
        , DOM.button
            { type: "button", className: props.replay.className, onClick: handler_ (replay screen) }
            [ element Icon.rotateCcw { "aria-hidden": true, focusable: false }, DOM.text "Replay" ]
        ]
    , DOM.div { className: props.screen.className, ref: DOM.reactRef screen }
        [ query "signature" "hero :: JSX"
        , query "definition" "src/Website/Landing/Hero.purs:62:1"
        , DOM.div props.prompt "$ ▋"
        ]
    ]
  where
  query kind answer = DOM.div {}
    [ DOM.div {}
        [ DOM.span props.prompt "$ "
        , DOM.span {}
            ( map (DOM.span {})
                (split (Pattern "") ("iris watch query " <> kind <> " Website.Landing.Hero.hero"))
            )
        ]
    , DOM.div props.answer answer
    ]
