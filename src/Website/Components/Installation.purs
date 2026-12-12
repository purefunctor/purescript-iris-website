module Website.Components.Installation (installation) where

import Iris.StyleX as StyleX
import React.Basic (JSX, ReactComponent, element)
import Website.Components.CopyButton as CopyButton
import Website.Components.Tabs.Styles (tabStyles)

foreign import installationImpl ::
  ReactComponent
    { commandClassName :: String
    , copyButton :: String -> JSX
    , headerClassName :: String
    , iconClassName :: String
    , panelClassName :: String
    , promptClassName :: String
    , rootClassName :: String
    , sourceClassName :: String
    , sourceIconClassName :: String
    , systemClassName :: String
    , tabClassName :: String
    , tabListClassName :: String
    }

styles = StyleX.create
  { root:
      { display: "grid"
      , gridTemplateColumns: "minmax(0, 1fr)"
      , gap: 8
      , width: "100%"
      , containerType: "inline-size"
      , containerName: "install"
      }
  , switcher:
      { padding: 3
      , boxShadow: "var(--pressed)"
      , backgroundColor: "var(--surface-2)"
      , borderRadius: 999
      , cornerShape: "squircle"
      }
  , choice:
      { borderRadius: 999
      , cornerShape: "squircle"
      , paddingInline: { default: 8, "@container install (max-width: 312px)": 5 }
      , fontSize: { default: 13, "@container install (max-width: 312px)": 12 }
      , boxShadow:
          { default: "none"
          , "[data-selected]": "var(--raised)"
          , ":focus-visible": "var(--shadow-focus)"
          }
      }
  , header:
      { alignItems: "center"
      , display: "flex"
      , flexWrap: "wrap"
      , gap: 8
      , justifyContent: "space-between"
      }
  , source:
      { alignItems: "center"
      , color: { default: "var(--text-tertiary)", ":hover": "var(--text-primary)" }
      , cursor: "pointer"
      , display: "inline-flex"
      , flexShrink: 0
      , fontFamily: "var(--font-sans)"
      , fontSize: 13
      , fontWeight: 500
      , gap: 6
      , lineHeight: 1
      , marginInlineStart: "auto"
      , boxShadow: { default: "none", ":focus-visible": "var(--shadow-focus)" }
      , outline: { default: "revert", ":focus-visible": "none" }
      , paddingBlock: 7
      , paddingInline: 2
      , textDecoration: "underline"
      , textUnderlineOffset: 3
      , transitionDuration: "140ms"
      , transitionProperty: "color"
      , transitionTimingFunction: "var(--ease-out)"
      , whiteSpace: "nowrap"
      }
  , sourceIcon:
      { flexShrink: 0, fontSize: 11, display: { "@container install (max-width: 312px)": "none" } }
  , system: { alignItems: "center", display: "inline-flex", gap: 6 }
  , icon:
      { flexShrink: 0, fontSize: 11, display: { "@container install (max-width: 364px)": "none" } }
  , panel:
      { alignItems: "center"
      , backgroundColor: "#faeff6"
      , borderColor: "var(--granite-700)"
      , borderRadius: 25
      , cornerShape: "squircle"
      , borderStyle: "solid"
      , borderWidth: 1
      , display: "flex"
      , fontFamily: "var(--font-mono)"
      , fontSize: 14
      , gap: 12
      , gridArea: "2 / 1"
      , visibility: { default: "visible", "[data-inert]": "hidden" }
      , maxWidth: "100%"
      , minHeight: 50
      , boxShadow: { default: "var(--pressed)", ":focus-visible": "var(--shadow-focus)" }
      , outline: { default: "revert", ":focus-visible": "none" }
      , paddingBlock: 3
      , paddingInlineStart: 16
      , paddingInlineEnd: 6
      , width: "100%"
      }
  , command:
      { color: "var(--text-primary)"
      , flexGrow: 1
      , fontFamily: "var(--font-mono)"
      , fontSize: 14
      , lineHeight: 1.45
      , minWidth: 0
      , overflowWrap: "anywhere"
      }
  , prompt: { color: "var(--text-tertiary)", userSelect: "none" }
  }

styleProps = StyleX.recordProps styles

installation :: JSX
installation = element installationImpl
  { commandClassName: styleProps.command.className
  , copyButton: CopyButton.installCopy
  , headerClassName: styleProps.header.className
  , iconClassName: styleProps.icon.className
  , panelClassName: styleProps.panel.className
  , promptClassName: styleProps.prompt.className
  , rootClassName: styleProps.root.className
  , sourceClassName: styleProps.source.className
  , sourceIconClassName: styleProps.sourceIcon.className
  , systemClassName: styleProps.system.className
  , tabClassName: (StyleX.props [ tabStyles.tab, styles.choice ]).className
  , tabListClassName: (StyleX.props [ tabStyles.tabList, styles.switcher ]).className
  }
