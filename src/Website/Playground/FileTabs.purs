module Website.Playground.FileTabs (displayPath, fileTabs) where

import Prelude

import Data.Array (find)
import Data.Maybe (Maybe(..), fromMaybe, isNothing, maybe)
import Data.Nullable (Nullable, toMaybe)
import Data.String (Pattern(..), stripPrefix)
import Effect (Effect)
import Iris.StyleX as StyleX
import Iris.StyleX.When as When
import React.Basic (JSX, ReactComponent, element)
import React.Basic.Events (handler_)
import Website.Playground.Button.Styles (buttonStyles)
import Website.Playground.FileTree (problemBadge)
import Website.Playground.Types (Actions, File, Viewer)
import Yoga.React.DOM as DOM

foreign import lockIcon :: ReactComponent { "aria-label" :: String }

foreign import closeIcon :: ReactComponent { "aria-hidden" :: Boolean }

tabIn = StyleX.keyframes
  { from: { opacity: 0, transform: "translateY(4px)" }, to: { opacity: 1, transform: "none" } }

styles = StyleX.create
  { root:
      { alignItems: "stretch"
      , alignSelf: "stretch"
      , display: "flex"
      , flexGrow: 1
      , gap: 2
      , minWidth: 0
      , overflowX: "auto"
      , padding: 6
      , scrollbarWidth: "none"
      }
  , tab:
      { alignItems: "center"
      , backgroundColor: { default: "transparent", ":hover": "var(--surface-2)" }
      , borderRadius: 999
      , cornerShape: "squircle"
      , color: { default: "var(--text-tertiary)", ":hover": "var(--text-primary)" }
      , display: "flex"
      , flexShrink: 0
      , gap: 2
      , paddingInlineEnd: 6
      , position: "relative"
      , transitionDuration: "140ms"
      , transitionProperty: "background-color, color"
      , transitionTimingFunction: "var(--ease-out)"
      , animationDuration: "180ms"
      , animationName: { default: tabIn, "@media (prefers-reduced-motion: reduce)": "none" }
      , animationTimingFunction: "var(--ease-out)"
      }
  , activeTab:
      { backgroundColor: "var(--syn-highlight)"
      , color: { default: "var(--text-primary)", ":hover": "var(--text-primary)" }
      }
  , name:
      { alignItems: "center"
      , alignSelf: "stretch"
      , backgroundColor: "transparent"
      , borderStyle: "none"
      , color: "inherit"
      , cursor: "default"
      , display: "inline-flex"
      , fontFamily: "var(--font-mono)"
      , fontSize: 13
      , gap: 7
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: -2
      , outlineStyle: { default: "none", ":focus-visible": "solid" }
      , outlineWidth: 2
      , paddingInlineStart: 12
      , paddingInlineEnd: 6
      , whiteSpace: "nowrap"
      }
  , close:
      { height: 22
      , opacity: StyleX.conditionalValue 0.0
          [ When.ancestor ":hover" 1.0
          , When.ancestor ":focus-within" 1.0
          , StyleX.conditionalCase "@media (hover: none)" 1.0
          ]
      , width: 22
      }
  , activeClose: { opacity: 1 }
  }

styleProps = StyleX.recordProps styles

type FileTabsProps =
  { files :: Array File
  , open :: Array String
  , active :: Nullable String
  , viewing :: Nullable Viewer
  , actions :: Actions
  }

fileTabs :: FileTabsProps -> JSX
fileTabs props =
  DOM.div { className: styleProps.root.className, role: "group", "aria-label": "Open files" }
    ( map (openFileTab props) props.open
        <> [ maybe mempty (viewerTab props.actions) (toMaybe props.viewing) ]
    )

openFileTab :: FileTabsProps -> String -> JSX
openFileTab props path =
  let
    selected :: Boolean
    selected = isNothing (toMaybe props.viewing) && toMaybe props.active == Just path
  in
    DOM.div { className: tabClassName selected, key: path }
      [ DOM.button
          { "aria-current": if selected then "true" else "false"
          , className: styleProps.name.className
          , onClick: handler_ (props.actions.openFile path)
          , title: path
          , type: "button"
          }
          [ DOM.text (displayPath path)
          , maybe mempty problemBadge (find (\file -> file.path == path) props.files)
          ]
      , closeButton selected ("Close " <> displayPath path) (props.actions.closeFile path)
      ]

viewerTab :: Actions -> Viewer -> JSX
viewerTab actions viewer = DOM.div { className: tabClassName true }
  [ DOM.span
      { "aria-current": "true"
      , className: styleProps.name.className
      , title: viewer.uri <> " (read-only)"
      }
      [ element lockIcon { "aria-label": "Read-only" }, DOM.text viewer.label ]
  , closeButton true ("Close " <> viewer.label) actions.closeViewer
  ]

tabClassName :: Boolean -> String
tabClassName selected =
  ( StyleX.props [ styles.tab, StyleX.conditional selected styles.activeTab, StyleX.defaultMarker ]
  ).className

closeButton :: Boolean -> String -> Effect Unit -> JSX
closeButton selected accessibleLabel onClose = DOM.button
  { "aria-label": accessibleLabel
  , className:
      ( StyleX.props
          [ buttonStyles.ghost, styles.close, StyleX.conditional selected styles.activeClose ]
      ).className
  , onClick: handler_ onClose
  , title: "Close"
  , type: "button"
  }
  (element closeIcon { "aria-hidden": true })

displayPath :: String -> String
displayPath path = fromMaybe path (stripPrefix (Pattern "src/") path)
