module Website.Components.CodeBlock
  ( CodeBlock
  , Language(..)
  , Surface(..)
  , codeBlock
  , codeBlockSize
  , codeBlockWith
  , codeTab
  )
  where

import Prelude

import Data.Array (elem, insertAt, mapWithIndex, null)
import Data.Foldable (foldMap)
import Data.Maybe (Maybe(..), fromMaybe)
import Iris.StyleX as StyleX
import React.Basic (JSX, element, fragment)
import Website.Breakpoints (breakpoints)
import Website.Components.CopyButton as CopyButton
import Website.Components.Icon as Icon
import Website.Components.InfoButton as InfoButton
import Website.Components.Tabs as Tabs
import Yoga.React.DOM as DOM

type Token = { kind :: String, text :: String }

type RenderToken = Int -> Int -> String -> JSX

type Annotation = { line :: Int, content :: JSX }

foreign import tokenizeImpl :: String -> String -> Array (Array Token)

data Language = PureScript | JavaScript | JSON | Nix | Shell

data Surface = Flat | Glass

type CodeBlock =
  { code :: String
  , filename :: String
  , highlight :: Array Int
  , language :: Language
  , lineNumbers :: Boolean
  , note :: Maybe String
  , surface :: Surface
  }

overflowCue = StyleX.keyframes
  { from: { maskImage: "linear-gradient(to right, black calc(100% - 56px), transparent)" }
  , to: { maskImage: "linear-gradient(to right, black, black)" }
  }

styles = StyleX.create
  { root:
      { borderStyle: "solid"
      , borderWidth: 1
      , borderRadius: "var(--window-radius, 0px)"
      , cornerShape: "squircle"
      , display: "flex"
      , flexDirection: "column"
      , minWidth: 0
      , overflow: "hidden"
      , position: "relative"
      }
  , flat: { backgroundColor: "var(--syn-bg)", borderColor: "var(--border-subtle)" }
  , glass:
      { "WebkitBackdropFilter": "blur(18px) saturate(1.25)"
      , backdropFilter: "blur(18px) saturate(1.25)"
      , backgroundColor: "var(--glass-fill)"
      , borderColor: "var(--glass-border)"
      , boxShadow: "var(--shadow-glass)"
      }
  , head:
      { alignItems: "center"
      , borderBlockEndColor: "var(--border-subtle)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      , display: "flex"
      , flexShrink: 0
      , gap: 8
      , height: "calc(29px + 2 * var(--code-inset, 4.5px))"
      , justifyContent: "flex-end"
      , paddingInlineStart: 14
      , paddingInlineEnd: "var(--code-inset, 8px)"
      }
  , fileIcon: { color: "var(--text-tertiary)", display: "inline-flex", fontSize: 12 }
  , filename:
      { color: "var(--text-secondary)"
      , flexGrow: 1
      , fontFamily: "var(--font-mono)"
      , fontSize: 12
      , lineHeight: 1
      , minWidth: 0
      , overflow: "hidden"
      , textOverflow: "ellipsis"
      , whiteSpace: "nowrap"
      }
  , pre:
      { color: "var(--syn-text)"
      , fontFamily: "var(--font-mono)"
      , flexGrow: 1
      , fontSize: 13
      , lineHeight: 1.62
      , margin: 0
      , overflowX: "auto"
      , scrollbarColor: "var(--granite-700) transparent"
      , scrollbarWidth: "thin"
      , animationName: overflowCue
      , animationTimeline: "scroll(self inline)"
      , animationTimingFunction: "linear"
      , animationFillMode: "both"
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: -2
      , outlineStyle: { default: "none", ":focus-visible": "solid" }
      , outlineWidth: 2
      , paddingBlock: 14
      , tabSize: 2
      }
  , code: { display: "block", minWidth: "100%" }
  , numberedCode: { width: "max-content" }
  , line:
      { display: "flex"
      , paddingInline: 18
      , transitionProperty: "background-color, box-shadow"
      , transitionDuration:
          { default: "var(--highlight-duration, 0ms)"
          , "@media (prefers-reduced-motion: reduce)": "0ms"
          }
      }
  , highlighted:
      { backgroundColor: "var(--syn-highlight)", boxShadow: "inset 2px 0 0 var(--accent)" }
  , lineNumber:
      { color: "var(--syn-line-number)"
      , flexShrink: 0
      , marginInlineEnd:
          StyleX.conditionalValue 16 [ StyleX.conditionalCase breakpoints.upTo480 12 ]
      , textAlign: "right"
      , userSelect: "none"
      , width: StyleX.conditionalValue 28 [ StyleX.conditionalCase breakpoints.upTo480 18 ]
      }
  , content: { whiteSpace: "pre" }
  , wrapped: { minWidth: 0, overflowWrap: "anywhere", whiteSpace: "pre-wrap" }
  , sizing: { visibility: "hidden", gridArea: "1 / 1" }
  , keyword: { color: "var(--syn-keyword)" }
  , type: { color: "var(--syn-type)" }
  , string: { color: "var(--syn-string)" }
  , number: { color: "var(--syn-number)" }
  , comment: { color: "var(--syn-comment)", fontStyle: "italic" }
  , function: { color: "var(--syn-function)" }
  , operator: { color: "var(--syn-operator)" }
  , punct: { color: "var(--syn-punct)" }
  , text: { color: "var(--syn-text)" }
  }

styleProps = StyleX.recordProps styles

surfaceStyle :: Surface -> StyleX.Style
surfaceStyle = case _ of
  Flat -> styles.flat
  Glass -> styles.glass

tokenStyle :: String -> StyleX.Style
tokenStyle = case _ of
  "keyword" -> styles.keyword
  "type" -> styles.type
  "string" -> styles.string
  "number" -> styles.number
  "comment" -> styles.comment
  "function" -> styles.function
  "operator" -> styles.operator
  "punct" -> styles.punct
  _ -> styles.text

tokenizerLanguage :: Language -> String
tokenizerLanguage = case _ of
  PureScript -> "purescript"
  JavaScript -> "javascript"
  JSON -> "javascript"
  Nix -> "nix"
  Shell -> "shell"

codeBlock :: CodeBlock -> JSX
codeBlock = codeBlockWith (\_ _ -> DOM.text) Nothing

codeBlockSize :: StyleX.Style -> String -> JSX
codeBlockSize sizing code = DOM.div (StyleX.props [ styles.root, styles.sizing ])
  [ DOM.div styleProps.head []
  , DOM.div (StyleX.props [ styles.pre, sizing ])
      (DOM.div styleProps.line (DOM.span styleProps.wrapped code))
  ]

codeBlockWith :: RenderToken -> Maybe Annotation -> CodeBlock -> JSX
codeBlockWith render annotation block = renderBlock (title block) render annotation block

title :: CodeBlock -> JSX
title block = fragment
  [ DOM.span styleProps.fileIcon (element icon { "aria-hidden": true, focusable: false })
  , DOM.span styleProps.filename block.filename
  ]
  where
  icon = case block.language of
    Shell -> Icon.squareTerminal
    _ -> Icon.fileCode

codeTab :: RenderToken -> Maybe Annotation -> CodeBlock -> Tabs.Item
codeTab render annotation block =
  { id: block.filename
  , tab: DOM.text block.filename
  , panel: renderBlock mempty render annotation block
  }

renderBlock :: JSX -> RenderToken -> Maybe Annotation -> CodeBlock -> JSX
renderBlock heading
  render
  annotation
  { code, filename, highlight, language, lineNumbers, note, surface } =
  DOM.figure (StyleX.props [ styles.root, surfaceStyle surface ])
    [ DOM.figcaption styleProps.head
        [ heading
        , foldMap InfoButton.infoButton note
        , CopyButton.copyButton { label: "Copy " <> filename, size: CopyButton.Small, text: code }
        ]
    , if lineNumbers
      then DOM.pre
        { className: styleProps.pre.className, tabIndex: 0, role: "region", "aria-label": filename }
        lines
      else DOM.pre styleProps.pre lines
    ]
  where
  rows = mapWithIndex renderLine (tokenizeImpl (tokenizerLanguage language) code)
  lines =
    DOM.code (StyleX.props [ styles.code, StyleX.conditional lineNumbers styles.numberedCode ])
      case annotation of
        Nothing -> rows
        Just { line, content } -> fromMaybe rows (insertAt line content rows)

  renderLine index tokens = DOM.span
    ( StyleX.props
        [ styles.line, StyleX.conditional (elem (index + 1) highlight) styles.highlighted ]
    )
    ( ( if lineNumbers
        then
          [ DOM.span { className: styleProps.lineNumber.className, "aria-hidden": true }
              (show (index + 1))
          ]
        else []
      )
        <> [ DOM.span
               ( StyleX.props
                   [ styles.content, StyleX.conditional (not lineNumbers) styles.wrapped ]
               )
               if null tokens then [ DOM.text " " ] else mapWithIndex (renderToken index) tokens
           ]
    )

  renderToken line index { kind, text } =
    DOM.span (StyleX.props (tokenStyle kind)) (render line index text)
