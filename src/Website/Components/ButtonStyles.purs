module Website.Components.ButtonStyles (buttons) where

import Iris.StyleX as StyleX
import Website.Breakpoints (breakpoints)

buttons = StyleX.create
  { base:
      { alignItems: "center"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderRadius: 999
      , cornerShape: "squircle"
      , backgroundImage: "linear-gradient(#ffffff47, transparent 55%, #38163208)"
      , boxShadow: { default: "var(--raised)", ":active": "var(--pressed)" }
      , transform: { default: "none", ":active": "translateY(1px)" }
      , cursor: "default"
      , display: "inline-flex"
      , fontFamily: "var(--font-sans)"
      , fontSize: StyleX.conditionalValue "14px"
          [ StyleX.conditionalCase breakpoints.upTo400 "13px"
          , StyleX.conditionalCase breakpoints.above800To1160 "13px"
          ]
      , fontWeight: 550
      , gap: 6
      , height: 42
      , letterSpacing: "-0.01em"
      , outlineOffset: 3
      , paddingInline: StyleX.conditionalValue "16px"
          [ StyleX.conditionalCase breakpoints.upTo400 "12px"
          , StyleX.conditionalCase breakpoints.above800To1160 "9px"
          ]
      , textDecoration: "none"
      , transitionDuration: "140ms"
      , transitionProperty: "background-color, border-color, color, box-shadow"
      , transitionTimingFunction: "var(--ease-out)"
      }
  , white:
      { backgroundColor: { default: "white", ":hover": "var(--surface-2)" }
      , borderColor: "var(--granite-700)"
      , color: "var(--text-primary)"
      }
  }
