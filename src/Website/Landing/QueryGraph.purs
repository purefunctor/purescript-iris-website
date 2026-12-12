module Website.Landing.QueryGraph (graph) where

import Prelude

import Iris.StyleX as StyleX
import React.Basic (JSX, fragment)
import Website.Breakpoints (breakpoints)
import Yoga.React.DOM as DOM

flow = StyleX.keyframes { from: { strokeDashoffset: 36 }, to: { strokeDashoffset: 0 } }

styles = StyleX.create
  { sheet:
      { width: "100%"
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , backgroundColor: "#fffafd"
      , backgroundImage: "radial-gradient(#d1a7c566 0.8px, transparent 1px)"
      , backgroundSize: "14px 14px"
      , boxShadow: "var(--pressed)"
      , fontFamily: "var(--font-mono)"
      }
  , horizontal:
      { display:
          StyleX.conditionalValue "block" [ StyleX.conditionalCase breakpoints.upTo960 "none" ]
      }
  , vertical:
      { display:
          StyleX.conditionalValue "none" [ StyleX.conditionalCase breakpoints.upTo960 "block" ]
      , maxWidth: 530
      , justifySelf: "center"
      }
  , wire:
      { strokeDasharray: "6 3"
      , animationName: flow
      , animationDuration: { default: "1.1s", "@media (prefers-reduced-motion: reduce)": "0s" }
      , animationTimingFunction: "ease-out"
      }
  }

graph :: Boolean -> JSX
graph edited = fragment
  [ sheet styles.horizontal "0 0 1160 216"
      [ wire active "M188 108 H196 Q208 108 208 96 V68 Q208 56 220 56 H223"
          "M218 51 L223 56 L218 61"
      , wire active "M188 108 H196 Q208 108 208 120 V148 Q208 160 220 160 H223"
          "M218 155 L223 160 L218 165"
      , wire cached "M388 56 H423" "M418 51 L423 56 L418 61"
      , wire cached "M588 56 H623" "M618 51 L623 56 L618 61"
      , wire active "M388 160 H423" "M418 155 L423 160 L418 165"
      , wire active "M588 160 H623" "M618 155 L623 160 L618 165"
      , wire cached "M708 80 V131" "M703 126 L708 131 L713 126"
      , wire active "M788 160 H796 Q808 160 808 148 V120 Q808 108 820 108 H823"
          "M818 103 L823 108 L818 113"
      ]
      [ syntax 28 84
      , outline 228 32
      , names 428 32
      , exports 628 32
      , expressions 228 136
      , types 428 136
      , core 628 136
      , javascript 828 84
      ]
  , sheet styles.vertical "0 0 420 436"
      [ wire active "M210 66 V74 Q210 86 198 86 H121 Q109 86 109 98 V105"
          "M104 100 L109 105 L114 100"
      , wire active "M210 66 V74 Q210 86 222 86 H299 Q311 86 311 98 V105"
          "M306 100 L311 105 L316 100"
      , wire cached "M109 158 V189" "M104 184 L109 189 L114 184"
      , wire cached "M109 242 V273" "M104 268 L109 273 L114 268"
      , wire active "M311 158 V189" "M306 184 L311 189 L316 184"
      , wire active "M311 242 V273" "M306 268 L311 273 L316 268"
      , wire cached "M189 302 H225" "M219 297 L225 302 L219 307"
      , wire active "M311 326 V336 Q311 348 299 348 H222 Q210 348 210 360 V365"
          "M205 360 L210 365 L215 360"
      ]
      [ syntax 130 18
      , outline 29 110
      , names 29 194
      , exports 29 278
      , expressions 231 110
      , types 231 194
      , core 231 278
      , javascript 58 370
      ]
  ]
  where
  active = "#ab2476"
  cached = if edited then "#746476" else active
  value = if edited then "100" else "10"
  sheet layout viewBox wires nodes = DOM.createBuiltinElement "svg"
    { className: (StyleX.props [ styles.sheet, layout ]).className
    , viewBox
    , role: "img"
    , "aria-live": "polite"
    , "aria-label":
        if edited
        then
          "The module outline is unchanged, so Iris reuses the resolved names and module exports. pageSize is still an Int. The generated JavaScript now exports 100."
        else
          "The module defines and exports pageSize. Its type is Int and the generated JavaScript exports 10."
    }
    ([ DOM.createBuiltinElement "g" { key: show edited } wires ] <> nodes)
  syntax = node "Syntax tree" active ("pageSize = " <> value)
  outline = node "Module outline" (if edited then "#93577b" else active)
    (if edited then "is the same result" else "defines pageSize")
  names = node "Name resolution" cached (if edited then "therefore reused" else "Main.pageSize")
  exports = node "Module exports" cached (if edited then "therefore reused" else "pageSize")
  expressions = node "Expressions" active ("literal " <> value)
  types = node "Module types" active "pageSize :: Int"
  core = node "Functional core" active ("pageSize ↦ " <> value)
  javascript x y = DOM.createBuiltinElement "g" {}
    [ DOM.createBuiltinElement "rect" { x, y, width: 304, height: 48, rx: 6, fill: "#37182f" } []
    , label (x + 152) (y + 29) "#fff5fb" 14 ("export const pageSize = " <> value <> " | 0;")
    ]
  label x y fill fontSize text =
    DOM.createBuiltinElement "text" { x, y, fill, fontSize, textAnchor: "middle" } [ DOM.text text ]
  node title color result x y =
    DOM.createBuiltinElement "g" { transform: "translate(" <> show x <> " " <> show y <> ")" }
      [ DOM.createBuiltinElement "rect"
          { width: 160
          , height: 48
          , rx: 6
          , fill: if color == active then "#ffe4f5" else "#fffafd"
          , stroke: color
          }
          []
      , label 80 20 "#36172e" 16 title
      , label 80 38 color 13 result
      ]
  wire stroke d arrow = DOM.createBuiltinElement "g" { stroke, strokeWidth: 2, fill: "none" }
    [ DOM.createBuiltinElement "path"
        { d, className: if stroke == active then (StyleX.props styles.wire).className else "" } []
    , DOM.createBuiltinElement "path" { d: arrow } []
    ]
