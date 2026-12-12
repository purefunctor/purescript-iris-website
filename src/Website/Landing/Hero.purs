module Website.Landing.Hero (hero) where

import Iris.StyleX as StyleX
import React.Basic (JSX)
import Website.Breakpoints (breakpoints)
import Website.Components.Installation as Installation
import Website.Landing.Actions (actions)
import Yoga.React.DOM as DOM

styles = StyleX.create
  { hero:
      { display: "grid"
      , gridTemplateColumns: StyleX.conditionalValue "repeat(2, minmax(0, 1fr))"
          [ StyleX.conditionalCase breakpoints.upTo800 "minmax(0, 1fr)" ]
      , gap: "clamp(32px, 5vw, 72px)"
      }
  , copy:
      { display: "flex"
      , flexDirection: "column"
      , alignItems: "flex-start"
      , justifyContent: "center"
      , gap: "clamp(16px, 2vw, 24px)"
      }
  , heading:
      { fontSize: StyleX.conditionalValue "min(6.9vw, 86px)"
          [ StyleX.conditionalCase breakpoints.upTo800 "min(12.6vw, 78px)" ]
      , fontWeight: 600
      , lineHeight: 0.96
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , maxWidth: "6em"
      }
  , lead:
      { color: "var(--text-secondary)"
      , fontSize: "clamp(16px, 1.6vw, 20px)"
      , lineHeight: 1.4
      , maxWidth: "40ch"
      , textWrap: "pretty"
      }
  , field:
      { backgroundImage: "linear-gradient(165deg, #ffe5f5, #f399d2)"
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , position: "relative"
      , height: StyleX.conditionalValue "auto"
          [ StyleX.conditionalCase breakpoints.upTo800 "min(60vw, 340px)" ]
      }
  , art:
      { position: "absolute"
      , inset: 0
      , width: "100%"
      , height: "100%"
      , objectFit: "contain"
      , pointerEvents: "none"
      }
  , install: { width: "100%", display: "grid", gap: 10, gridTemplateColumns: "minmax(0, 1fr)" }
  , label: { fontSize: 17, fontWeight: 650 }
  }

styleProps = StyleX.recordProps styles

hero :: JSX
hero = DOM.section { className: styleProps.hero.className, "aria-labelledby": "hero-title" }
  [ DOM.div styleProps.copy
      [ DOM.h1 { className: styleProps.heading.className, id: "hero-title" }
          "The fastest PureScript compiler"
      , DOM.p styleProps.lead
          "Iris compiles PureScript to JavaScript for the web and your favourite runtime. A compiler, formatter, LSP and MCP server all in a single binary."
      , DOM.div { id: "install", className: styleProps.install.className }
          [ DOM.h2 styleProps.label "Install Iris", Installation.installation ]
      , actions
      ]
  , DOM.div styleProps.field
      [ DOM.img { className: styleProps.art.className, src: "/purescript-scan.svg", alt: "" } ]
  ]
