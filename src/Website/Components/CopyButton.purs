module Website.Components.CopyButton (Size(..), copyButton, installCopy) where

import Iris.StyleX as StyleX
import React.Basic (JSX, ReactComponent, element)
import Website.Components.ButtonStyles (buttons)
import Website.Components.IconButton.Styles (iconButtonStyles)

foreign import copyButtonImpl ::
  ReactComponent
    { className :: String
    , copiedClassName :: String
    , fallbackClassName :: String
    , label :: String
    , placement :: String
    , text :: String
    , tooltipClassName :: String
    }

data Size = Small | Medium

styles = StyleX.create
  { copied: { color: "var(--success)" }
  , fallback: { opacity: 0, position: "fixed" }
  , install:
      { width: 36
      , height: 36
      , flexShrink: 0
      , paddingInline: 0
      , justifyContent: "center"
      , fontSize: 16
      }
  , confirmation:
      { backgroundColor: "#30182b"
      , color: "#fff6fb"
      , fontFamily: "InterVariable, sans-serif"
      , fontSize: 13
      , borderRadius: 10
      , cornerShape: "squircle"
      , padding: "6px 10px"
      , boxShadow: "0 3px 10px #33162e26"
      }
  }

installCopy :: String -> JSX
installCopy text = element copyButtonImpl
  { className: (StyleX.props [ buttons.base, buttons.white, styles.install ]).className
  , copiedClassName:
      (StyleX.props [ buttons.base, buttons.white, styles.install, styles.copied ]).className
  , fallbackClassName: (StyleX.props styles.fallback).className
  , label: "Copy installation command"
  , placement: "right"
  , text
  , tooltipClassName: (StyleX.props styles.confirmation).className
  }

sizeStyle :: Size -> StyleX.Style
sizeStyle = case _ of
  Small -> iconButtonStyles.small
  Medium -> iconButtonStyles.medium

copyButton :: { label :: String, size :: Size, text :: String } -> JSX
copyButton { label, size, text } = element copyButtonImpl
  { className: (StyleX.props [ iconButtonStyles.button, sizeStyle size ]).className
  , copiedClassName:
      (StyleX.props [ iconButtonStyles.button, sizeStyle size, styles.copied ]).className
  , fallbackClassName: (StyleX.props styles.fallback).className
  , label
  , placement: "top end"
  , text
  , tooltipClassName: (StyleX.props iconButtonStyles.tooltip).className
  }
