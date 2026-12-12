module Website.Landing.Actions (actions) where

import Iris.StyleX as StyleX
import React.Basic (JSX, element)
import Website.Breakpoints (breakpoints)
import Website.Components.ButtonStyles (buttons)
import Website.Components.Icon as Icon
import Yoga.React.DOM as DOM

styles = StyleX.create
  { root: { display: "flex", flexWrap: "wrap", gap: 8, alignItems: "center" }
  , link: { cursor: "pointer" }
  , primary:
      { backgroundColor:
          { default: "var(--accent)"
          , ":hover": "var(--accent-hover)"
          , ":active": "var(--accent-press)"
          }
      , borderColor: "#c26aab"
      , color: "var(--text-on-accent)"
      }
  , icon:
      { display: StyleX.conditionalValue "inline-flex"
          [ StyleX.conditionalCase breakpoints.upTo400 "none" ]
      , fontSize: 15
      }
  }

styleProps = StyleX.recordProps styles

actions :: JSX
actions = DOM.div styleProps.root
  [ DOM.a
      { className: (StyleX.props [ buttons.base, styles.link, styles.primary ]).className
      , href: "/docs/getting-started/"
      }
      [ DOM.text "Get started"
      , DOM.span styleProps.icon (element Icon.arrowRight { "aria-hidden": true, focusable: false })
      ]
  , DOM.a
      { className: (StyleX.props [ buttons.base, styles.link, buttons.white ]).className
      , href: "/playground/"
      }
      [ DOM.span styleProps.icon (element Icon.play { "aria-hidden": true, focusable: false })
      , DOM.text "Playground"
      ]
  ]
