module Website.Landing.Benchmarks (cold, hot, methodology) where

import Prelude

import Iris.StyleX as StyleX
import React.Basic (JSX)
import Website.Breakpoints (breakpoints)
import Yoga.React.DOM as DOM

styles = StyleX.create
  { chart:
      { display: "grid"
      , gridTemplateColumns: "auto minmax(0, 1fr) auto"
      , columnGap: StyleX.conditionalValue 20 [ StyleX.conditionalCase breakpoints.upTo480 12 ]
      , padding: "clamp(14px, 2vw, 24px)"
      , fontSize: "clamp(12px, 1.1vw, 14px)"
      , fontVariantNumeric: "tabular-nums"
      , color: "var(--text-secondary)"
      }
  , row:
      { gridColumn: "1 / -1"
      , display: "grid"
      , gridTemplateColumns: "subgrid"
      , alignItems: "center"
      }
  , primary: { color: "var(--accent-text)", fontWeight: 650 }
  , value: { textAlign: "end", whiteSpace: "nowrap" }
  , plot:
      { width: "100%"
      , height: 52
      , backgroundImage: "linear-gradient(to right, var(--border-default) 1px, transparent 1px)"
      , backgroundSize: "25% 100%"
      , borderInlineEnd: "1px solid var(--border-default)"
      }
  , scale:
      { display: "flex"
      , gridColumn: 2
      , justifyContent: "space-between"
      , paddingBlockStart: 7
      , color: "var(--text-tertiary)"
      , fontSize: 12
      }
  , tick: { width: 0, display: "flex", justifyContent: "center", whiteSpace: "nowrap" }
  , note: { color: "var(--text-secondary)", fontSize: 14, lineHeight: 1.6, textWrap: "pretty" }
  , link: { color: "var(--accent-text)", textUnderlineOffset: 3 }
  }

props = StyleX.recordProps styles

cold :: JSX
cold =
  chart "iris build" 60.0 [ "0", "15", "30", "45", "60 s" ] { iris: 3.5, purs: 44.7, spago: 54.8 }

hot :: JSX
hot = chart "iris watch" 4.0 [ "0", "1", "2", "3", "4 s" ] { iris: 0.37, purs: 2.55, spago: 3.77 }

chart ::
  String -> Number -> Array String -> { iris :: Number, purs :: Number, spago :: Number } -> JSX
chart command limit ticks { iris, purs, spago } = DOM.div props.chart
  [ row true command iris
  , row false "purs compile" purs
  , row false "spago build" spago
  , DOM.div { className: props.scale.className, "aria-hidden": true }
      (map (DOM.span props.tick) ticks)
  ]
  where
  row primary tool seconds =
    DOM.div (StyleX.props [ styles.row, StyleX.conditional primary styles.primary ])
      [ DOM.code {} tool
      , DOM.createBuiltinElement "svg" { className: props.plot.className, "aria-hidden": true }
          [ DOM.createBuiltinElement "rect"
              { width: show (seconds / limit * 100.0) <> "%"
              , height: 18
              , y: "50%"
              , transform: "translate(0 -9)"
              , rx: 5
              , fill: if primary then "#ab2476" else "#bca4b5"
              }
              []
          ]
      , DOM.span props.value (show seconds <> " s")
      ]

methodology :: JSX
methodology = DOM.p props.note
  [ DOM.text
      "We built a 7,540-module project that depends on all 648 packages in Registry set 81.1.0, then changed one string and rebuilt. Times are medians of five runs on an Apple M3 Pro (12 cores, 36 GB) with Iris 0.1.19, purs 0.15.16 and Spago 1.0.4. For iris watch, we timed 20 edits from save to completed rebuild. The purs compile times exclude Spago’s overhead. "
  , DOM.a
      { className: props.link.className
      , href:
          "https://github.com/purefunctor/purescript-iris-website/blob/main/scripts/benchmark-builds.ts"
      }
      "Run the benchmark"
  ]
