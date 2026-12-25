module Website.Playground.Preview (previewArea) where

import Prelude

import Data.Foldable (for_)
import Data.Int (toNumber)
import Data.Nullable (Nullable)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import React.Basic (JSX, ReactComponent, Ref)
import React.Basic.Hooks as Hooks
import Web.DOM.Element (Element, setScrollTop)
import Website.Playground.Types (Preview, PreviewRow, Token)
import Yoga.React.DOM as DOM

styles = StyleX.create
  { root:
      { backgroundColor: "var(--syn-bg)"
      , color: "var(--syn-text)"
      , fontFamily: "var(--font-mono)"
      , fontSize: "var(--preview-font-size)"
      , fontVariantLigatures: "none"
      , inset: 0
      , lineHeight: "var(--preview-line-height)"
      , overflowX: "hidden"
      , overflowY: "auto"
      , paddingBlockEnd: "var(--preview-padding-bottom)"
      , paddingBlockStart: "var(--preview-padding-top)"
      , position: "absolute"
      , tabSize: 2
      , whiteSpace: "pre"
      }
  , line:
      { height: "var(--preview-line-height)"
      , paddingInlineStart: "calc(var(--preview-content-left) + var(--preview-indent, 0) * 1ch)"
      , position: "relative"
      , "::before":
          { color: "var(--syn-line-number)"
          , content: "attr(data-line)"
          , insetInlineStart: 0
          , position: "absolute"
          , textAlign: "end"
          , width: "var(--preview-numbers-width)"
          }
      }
  , current:
      { backgroundImage:
          "linear-gradient(to right, transparent var(--preview-content-left), var(--bg-canvas) 0)"
      , "::before": { color: "var(--text-primary)" }
      }
  , comment: { color: "var(--syn-comment)", fontStyle: "italic" }
  , keyword: { color: "var(--syn-keyword)" }
  , type: { color: "var(--syn-type)" }
  , string: { color: "var(--syn-string)" }
  , number: { color: "var(--syn-number)" }
  , operator: { color: "var(--syn-operator)" }
  , delimiter: { color: "var(--syn-punct)" }
  , text: { color: "var(--syn-text)" }
  , bracket0: { color: "#0431fa" }
  , bracket1: { color: "#319331" }
  , bracket2: { color: "#7b3814" }
  }

styleProps = StyleX.recordProps styles

previewArea :: ReactComponent { preview :: Preview, scroller :: Ref (Nullable Element) }
previewArea = unsafePerformEffect $ Hooks.reactComponent "PlaygroundPreview" \props -> Hooks.do
  let preview = props.preview
  Hooks.useLayoutEffect preview.scrollTop do
    element <- Hooks.readRefMaybe props.scroller
    for_ element (setScrollTop (toNumber preview.scrollTop))
    pure mempty
  pure $ DOM.div
    { className: styleProps.root.className
    , ref: DOM.reactRef props.scroller
    , style: DOM.css
        { "--preview-content-left": pixels preview.contentLeft
        , "--preview-font-size": pixels preview.fontSize
        , "--preview-line-height": pixels preview.lineHeight
        , "--preview-numbers-width": pixels preview.numbersWidth
        , "--preview-padding-bottom": pixels preview.paddingBottom
        , "--preview-padding-top": pixels preview.paddingTop
        }
    }
    (map (line preview.current) preview.rows)
  where
  pixels n = show n <> "px"

line :: String -> PreviewRow -> JSX
line current row = DOM.createBuiltinElement "div"
  { className:
      ( StyleX.props [ styles.line, StyleX.conditional (row.number == current) styles.current ]
      ).className
  , "data-line": row.number
  , style: DOM.css { "--preview-indent": row.indent }
  }
  (map token row.tokens)

token :: Token -> JSX
token { kind, text } = DOM.span (StyleX.props [ tokenStyle kind ]) text

tokenStyle :: String -> StyleX.Style
tokenStyle = case _ of
  "comment" -> styles.comment
  "keyword" -> styles.keyword
  "type" -> styles.type
  "string" -> styles.string
  "number" -> styles.number
  "operator" -> styles.operator
  "delimiter" -> styles.delimiter
  "bracket0" -> styles.bracket0
  "bracket1" -> styles.bracket1
  "bracket2" -> styles.bracket2
  _ -> styles.text
