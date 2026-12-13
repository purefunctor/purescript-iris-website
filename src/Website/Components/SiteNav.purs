module Website.Components.SiteNav (component) where

import Prelude

import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (ReactComponent, element)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.ButtonStyles (buttons)
import Website.Components.ContentShell as ContentShell
import Website.Components.Icon as Icon
import Yoga.React.DOM as DOM

styles = StyleX.create
  { header:
      { borderBlockEndColor: "var(--border-default)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      }
  , skip:
      { position: "fixed"
      , top: { default: "-100px", ":focus": "12px" }
      , insetInlineStart: "50%"
      , transform: "translateX(-50%)"
      , zIndex: 20
      , outlineColor: "var(--focus-ring)"
      }
  , nav: { display: "flex", alignItems: "center", paddingBlock: 14, gap: 8 }
  , link:
      { height: 36
      , paddingInline: StyleX.conditionalValue 14 [ StyleX.conditionalCase breakpoints.upTo400 10 ]
      , cursor: "pointer"
      , outlineColor: "var(--focus-ring)"
      }
  , current:
      { color: "var(--accent-text)"
      , backgroundColor: "var(--syn-highlight)"
      , backgroundImage: "none"
      , boxShadow: "var(--pressed)"
      }
  , brand:
      { display: "flex"
      , alignItems: "center"
      , marginInlineEnd: "auto"
      , textDecoration: "none"
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: 3
      , minHeight: 36
      , fontSize: "clamp(14px, 4.4vw, 24px)"
      , fontVariationSettings: "'opsz' 32"
      , fontWeight: 650
      , letterSpacing: "-0.03em"
      , lineHeight: 1.1
      , color: { default: "var(--text-primary)", ":hover": "var(--accent-text)" }
      }
  , wide:
      { display:
          StyleX.conditionalValue "block" [ StyleX.conditionalCase breakpoints.upTo600 "none" ]
      }
  , narrow:
      { display:
          StyleX.conditionalValue "none" [ StyleX.conditionalCase breakpoints.upTo600 "block" ]
      }
  , github: { fontSize: 18, width: 36, paddingInline: 0, justifyContent: "center" }
  }

styleProps = StyleX.recordProps styles

component :: ReactComponent { documentation :: Boolean }
component = unsafePerformEffect $ Hooks.reactComponent "SiteNav" \{ documentation } -> do
  let link = [ buttons.base, buttons.white, styles.link ]
  pure $ DOM.header styleProps.header $ DOM.div ContentShell.contentShell
    [ DOM.a { className: (StyleX.props (link <> [ styles.skip ])).className, href: "#content" }
        "Skip to content"
    , DOM.nav { className: styleProps.nav.className, "aria-label": "Site" }
        [ DOM.a
            { className: styleProps.brand.className
            , href: if documentation then "/" else "#top"
            , "aria-label": "PureScript IRIS home"
            }
            "PureScript IRIS"
        , DOM.a
            { className:
                ( StyleX.props (link <> [ StyleX.conditional documentation styles.current ])
                ).className
            , href: "/docs/getting-started/"
            , "aria-current": if documentation then "true" else "false"
            }
            [ DOM.span styleProps.wide "Documentation", DOM.span styleProps.narrow "Docs" ]
        , DOM.a { className: (StyleX.props link).className, href: "/playground/" } "Playground"
        , DOM.a
            { className: (StyleX.props (link <> [ styles.github ])).className
            , href: "https://github.com/purefunctor/purescript-iris"
            , "aria-label": "Iris on GitHub"
            }
            (element Icon.gitHub { "aria-hidden": true, focusable: false })
        ]
    ]
