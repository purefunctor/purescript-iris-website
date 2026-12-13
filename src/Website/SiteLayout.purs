module Website.SiteLayout (html, application) where

import Iris.StyleX as StyleX
import Website.Breakpoints (breakpoints)

styles = StyleX.create
  { application:
      { scrollbarGutter: "auto"
      , "--red-300": "#b02c41"
      , "--yellow-300": "#864306"
      , "--yellow-400": "#864306"
      }
  , html:
      { scrollbarGutter:
          StyleX.conditionalValue "stable" [ StyleX.conditionalCase breakpoints.upTo800 "auto" ]
      , colorScheme: "light"
      , overscrollBehaviorY: "none"
      , scrollPaddingTop: 0
      , "--icon-button-radius": "999px"
      , "--window-radius": "22px"
      , "--code-inset": "7px"
      , "--font-sans": "InterVariable, sans-serif"
      , "--font-mono": "'JetBrains Mono Variable', monospace"
      , "--container-wide": "1248px"
      , "--canvas-texture": "none"
      , "--granite-950": "#fff8fc"
      , "--granite-900": "#fff8fc"
      , "--granite-850": "#ffffff"
      , "--granite-800": "#f5e9f1"
      , "--granite-700": "#dbc8d5"
      , "--granite-500": "#805c74"
      , "--granite-400": "#73546a"
      , "--granite-300": "#69455d"
      , "--granite-100": "#56394f"
      , "--granite-50": "#381632"
      , "--text-tertiary": "#73546a"
      , "--signal-500": "#e484be"
      , "--signal-400": "#f6a4d9"
      , "--signal-300": "#ffbde7"
      , "--accent-text": "#8c265f"
      , "--text-on-accent": "#381632"
      , "--focus-ring": "#a22874"
      , "--glass-fill": "#f5e9f1"
      , "--glass-fill-strong": "white"
      , "--shadow-glass": "none"
      , "--syn-bg": "#fffdfe"
      , "--syn-highlight": "#fce0f2"
      , "--syn-comment": "#73546a"
      , "--raised":
          "inset 0 1px 0 #ffffff99, inset 0 -1px 0 #3816320a, 0 1px 2px #38163212, 0 3px 7px #38163206"
      , "--pressed": "inset 0 1px 4px #3816321a, 0 1px 0 #ffffffbb"
      , "--syn-keyword": "#8d276e"
      , "--syn-type": "#1252aa"
      , "--syn-string": "#a23711"
      , "--syn-number": "#9a360e"
      , "--syn-function": "#006352"
      , "--syn-declaration": "#006352"
      , "--syn-parameter": "#563899"
      , "--syn-namespace": "#1252aa"
      , "--syn-label": "#864306"
      , "--success": "#006352"
      }
  }

html = StyleX.attrs styles.html

application = StyleX.attrs [ styles.html, styles.application ]
