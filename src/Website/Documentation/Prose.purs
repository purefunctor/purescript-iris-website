module Website.Documentation.Prose (codeSample, inlineCode, item, link, list, note, paragraph) where

import Iris.StyleX as StyleX
import React.Basic (JSX)
import Website.Components.CodeBlock as CodeBlock
import Yoga.React.DOM as DOM

styles = StyleX.create
  { inlineCode:
      { fontFamily: "var(--font-mono)"
      , fontSize: "0.88em"
      , fontWeight: 500
      , letterSpacing: "-0.025em"
      , color: "var(--text-primary)"
      , backgroundColor: "var(--surface-2)"
      , borderRadius: "0.25em"
      , paddingInline: "0.25em"
      , boxDecorationBreak: "clone"
      , overflowWrap: "anywhere"
      }
  , list: { paddingInlineStart: 22, display: "flex", flexDirection: "column", gap: 10 }
  , link:
      { color: { default: "var(--accent-text)", ":hover": "var(--text-primary)" }
      , textDecorationThickness: 1
      , textUnderlineOffset: 4
      , outlineColor: "var(--focus-ring)"
      }
  , note:
      { backgroundColor: "var(--accent-soft)"
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , display: "flex"
      , flexDirection: "column"
      , gap: 12
      , padding: 20
      , fontSize: "0.94em"
      , lineHeight: 1.6
      , color: "var(--text-secondary)"
      }
  }

styleProps = StyleX.recordProps styles

paragraph :: Array JSX -> JSX
paragraph = DOM.p {}

inlineCode :: String -> JSX
inlineCode = DOM.code styleProps.inlineCode

link :: String -> String -> JSX
link href label = DOM.a { className: styleProps.link.className, href } label

list :: Array JSX -> JSX
list = DOM.ul styleProps.list

item :: Array JSX -> JSX
item = DOM.li {}

note :: Array JSX -> JSX
note = DOM.aside styleProps.note

codeSample :: CodeBlock.Language -> String -> String -> JSX
codeSample language filename code =
  CodeBlock.codeBlock { code, filename, highlight: [], language, lineNumbers: false }
