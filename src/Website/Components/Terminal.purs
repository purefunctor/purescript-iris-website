module Website.Components.Terminal (Entry, terminal) where

import Prelude

import Data.String (joinWith)
import Iris.StyleX as StyleX
import React.Basic (JSX, element)
import Website.Components.CopyButton as CopyButton
import Website.Components.Icon as Icon
import Yoga.React.DOM as DOM

type Entry = { command :: String, output :: String }

styles = StyleX.create
  { root:
      { backgroundColor: "var(--syn-bg)"
      , borderColor: "var(--border-subtle)"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , minWidth: 0
      , overflow: "hidden"
      }
  , head:
      { display: "flex"
      , alignItems: "center"
      , gap: 8
      , height: "calc(29px + 2 * var(--code-inset))"
      , paddingInlineStart: 14
      , paddingInlineEnd: "var(--code-inset)"
      , borderBlockEndColor: "var(--border-subtle)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      }
  , icon: { display: "inline-flex", color: "var(--text-tertiary)", fontSize: 12 }
  , title:
      { flexGrow: 1, fontFamily: "var(--font-mono)", fontSize: 12, color: "var(--text-secondary)" }
  , pre:
      { fontFamily: "var(--font-mono)"
      , fontSize: 13
      , lineHeight: 1.62
      , paddingBlock: 14
      , paddingInline: 18
      , margin: 0
      , whiteSpace: "pre-wrap"
      , overflowWrap: "anywhere"
      }
  , entries: { display: "grid", gap: 8 }
  , command: { display: "flex", gap: 10, color: "var(--syn-text)" }
  , prompt: { color: "var(--accent-text)", flexShrink: 0, userSelect: "none" }
  , input: { minWidth: 0 }
  , output: { display: "block", color: "var(--text-tertiary)", paddingBlockStart: 2 }
  }

styleProps = StyleX.recordProps styles

terminal :: Array Entry -> JSX
terminal entries = DOM.figure styleProps.root
  [ DOM.figcaption styleProps.head
      [ DOM.span styleProps.icon
          (element Icon.squareTerminal { "aria-hidden": true, focusable: false })
      , DOM.span styleProps.title "Terminal"
      , CopyButton.copyButton
          { label: "Copy terminal commands"
          , size: CopyButton.Small
          , text: joinWith "\n" (map _.command entries)
          }
      ]
  , DOM.pre styleProps.pre (DOM.code styleProps.entries (map entry entries))
  ]
  where
  entry { command, output } = DOM.span {}
    [ DOM.span styleProps.command
        [ DOM.span { className: styleProps.prompt.className, "aria-hidden": true } "$"
        , DOM.span styleProps.input command
        ]
    , if output == "" then mempty else DOM.span styleProps.output output
    ]
