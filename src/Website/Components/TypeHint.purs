module Website.Components.TypeHint (Lines, render) where

import Iris.StyleX as StyleX
import React.Basic (JSX)

foreign import data Lines :: Type
foreign import renderImpl :: String -> String -> Lines -> Int -> Int -> String -> JSX

styles = StyleX.create
  { binding:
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
  }

styleProps = StyleX.recordProps styles

render :: Lines -> Int -> Int -> String -> JSX
render = renderImpl styleProps.binding.className styleProps.tooltip.className
