module Website.Playground.Button.Styles (buttonStyles) where

import Iris.StyleX as StyleX

buttonStyles = StyleX.create
  { action:
      { alignItems: "center"
      , backgroundColor: { default: "transparent", ":hover": "var(--surface-2)" }
      , borderRadius: 999
      , cornerShape: "squircle"
      , borderStyle: "none"
      , color: "var(--text-primary)"
      , cursor: "default"
      , display: "inline-flex"
      , fontFamily: "var(--font-sans)"
      , fontSize: 13
      , fontWeight: 550
      , gap: 6
      , height: 34
      , opacity: { default: 1, ":disabled": 0.6 }
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: 2
      , paddingInline: 14
      , transform: { default: "none", ":active": "translateY(1px)" }
      , transitionDuration: "140ms"
      , transitionProperty: "background-color, box-shadow, opacity"
      , transitionTimingFunction: "var(--ease-out)"
      , whiteSpace: "nowrap"
      }
  , raised:
      { backgroundColor: { default: "white", ":hover": "var(--surface-2)" }
      , backgroundImage: "linear-gradient(#ffffff47, transparent 55%, #38163208)"
      , borderColor: "var(--granite-700)"
      , borderStyle: "solid"
      , borderWidth: 1
      , boxShadow: { default: "var(--raised)", ":active": "var(--pressed)" }
      }
  , accent:
      { backgroundColor:
          { default: "var(--accent)"
          , ":hover": "var(--accent-hover)"
          , ":active": "var(--accent-press)"
          }
      , borderColor: "var(--accent-press)"
      , color: "var(--text-on-accent)"
      }
  }
