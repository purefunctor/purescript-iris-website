module Website.Playground.Loading (loading, serverNotice) where

import Prelude

import Data.Maybe (fromMaybe)
import Data.Nullable (toMaybe)
import Effect (Effect)
import Iris.StyleX as StyleX
import React.Basic (JSX)
import React.Basic.Events (handler_)
import Website.Playground.Button.Styles (buttonStyles)
import Website.Playground.Types (State)
import Yoga.React.DOM as DOM

scan =
  StyleX.keyframes { from: { backgroundPosition: "100% 0" }, to: { backgroundPosition: "0% 0" } }

styles = StyleX.create
  { root:
      { backgroundColor: "var(--bg-canvas)"
      , display: "flex"
      , inset: 0
      , overflowY: "auto"
      , padding: "var(--gutter)"
      , position: "absolute"
      , zIndex: 1
      , "::before":
          { content: "''"
          , position: "absolute"
          , inset: 0
          , backgroundImage: "radial-gradient(#8c265f59 1px, transparent 1.25px)"
          , backgroundPosition: "center"
          , backgroundSize: "14px 14px"
          , maskImage:
              "radial-gradient(ellipse 480px 200px at 50% calc(50% - 60px), black 25%, transparent)"
          }
      }
  , panel:
      { alignItems: "center"
      , display: "flex"
      , flexDirection: "column"
      , gap: 22
      , margin: "auto"
      , maxWidth: 340
      , minWidth: 0
      , position: "relative"
      , textAlign: "center"
      , width: "100%"
      }
  , art:
      { width: "min(236px, 45svh, 68vw)"
      , aspectRatio: "1.8"
      , maskImage: "url(/purescript-scan.svg)"
      , maskSize: "100% auto"
      , maskPosition: "center"
      , backgroundColor: "var(--text-primary)"
      }
  , scanning:
      { backgroundImage: "linear-gradient(110deg, transparent 40%, #df4ca5 50%, transparent 60%)"
      , backgroundSize: "300% 100%"
      , animationName: { default: scan, "@media (prefers-reduced-motion: reduce)": "none" }
      , animationDuration: "2.2s"
      , animationIterationCount: "infinite"
      , animationTimingFunction: "linear"
      }
  , heading:
      { fontSize: "clamp(21px, 5.5vw, 26px)"
      , fontWeight: 600
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , lineHeight: 1.15
      , textWrap: "balance"
      }
  , meter:
      { backgroundColor: "var(--granite-700)"
      , color: "var(--accent-text)"
      , height: 3
      , width: "100%"
      }
  , details:
      { color: "var(--text-secondary)"
      , display: "flex"
      , flexWrap: "wrap"
      , fontFamily: "var(--font-mono)"
      , fontSize: 12
      , gap: 10
      , justifyContent: "space-between"
      , minHeight: 31
      , width: "100%"
      }
  , notice:
      { display: "flex"
      , flexDirection: "column"
      , fontFamily: "var(--font-sans)"
      , gap: 12
      , margin: "auto"
      , maxWidth: 372
      , minHeight: 0
      , overflowY: "auto"
      , padding: 16
      , textAlign: "center"
      , width: "100%"
      }
  , noticeHeading: { fontSize: 13, fontWeight: 600 }
  , error:
      { color: "var(--red-300)"
      , fontFamily: "var(--font-mono)"
      , fontSize: 13
      , overflowWrap: "anywhere"
      , whiteSpace: "pre-wrap"
      }
  }

styleProps = StyleX.recordProps styles

loading :: State -> Effect Unit -> JSX
loading state retry =
  DOM.section { className: styleProps.root.className, "aria-labelledby": "playground-loading" }
    [ DOM.div styleProps.panel
        [ DOM.div
            ( StyleX.props
                [ styles.art, StyleX.conditional (not (hasFailed state)) styles.scanning ]
            )
            []
        , DOM.h1 { className: styleProps.heading.className, id: "playground-loading" }
            (DOM.span { role: "status" } (heading state "The playground could not start"))
        , details state retry
        ]
    ]

serverNotice :: State -> Effect Unit -> JSX
serverNotice state retry = DOM.div styleProps.notice
  [ DOM.p styleProps.noticeHeading (DOM.span { role: "status" } (heading state failureHeading))
  , details state retry
  ]
  where
  failureHeading
    | state.phase == "preview" = "The playground could not start"
    | otherwise = "The language server could not start"

hasFailed :: State -> Boolean
hasFailed state = state.phase == "failed" || state.server.status == "failed"

heading :: State -> String -> String
heading state failureHeading
  | hasFailed state = failureHeading
  | state.server.status == "restarting" = "Restarting the language server"
  | state.packages.total == 0 = "Starting the playground"
  | state.packages.loaded < state.packages.total = "Loading packages"
  | otherwise = "Starting the language server"

details :: State -> Effect Unit -> JSX
details state retry = if hasFailed state then failure else DOM.div styleProps.details progress
  where
  packages = state.packages

  count = show packages.loaded <> " of " <> show packages.total <> " packages"

  progress
    | packages.total == 0 = []
    | otherwise =
      [ DOM.createBuiltinElement "svg"
          { className: styleProps.meter.className
          , role: "progressbar"
          , "aria-label": "Packages loaded"
          , "aria-valuetext": count
          , "aria-valuemax": packages.total
          , "aria-valuenow": packages.loaded
          , viewBox: "0 0 " <> show packages.total <> " 1"
          , preserveAspectRatio: "none"
          }
          [ DOM.createBuiltinElement "rect"
              { fill: "currentColor", width: packages.loaded, height: 1 } []
          ]
      , DOM.span {} count
      , if packages.totalBytes == 0
        then mempty
        else
          DOM.span {} (megabytes packages.bytes <> " of " <> megabytes packages.totalBytes <> " MB")
      ]

  failure = DOM.div styleProps.panel
    [ DOM.pre { className: styleProps.error.className, role: "alert" }
        (fromMaybe "Something went wrong." (toMaybe state.server.message))
    , DOM.button
        { className:
            ( StyleX.props [ buttonStyles.action, buttonStyles.raised, buttonStyles.accent ]
            ).className
        , onClick: handler_ retry
        , type: "button"
        }
        "Try again"
    ]

megabytes :: Int -> String
megabytes bytes = show (tenths / 10) <> "." <> show (tenths `mod` 10)
  where
  bytesPerTenth = 100000
  tenths = (bytes + bytesPerTenth / 2) / bytesPerTenth
