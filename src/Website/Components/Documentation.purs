module Website.Components.Documentation
  ( Page(..)
  , Section
  , documentationPage
  , pageHref
  , pageTitle
  , pages
  )
  where

import Prelude

import Data.Array (findIndex, index, length)
import Data.Foldable (foldMap)
import Data.Maybe (fromMaybe)
import Effect.Unsafe (unsafePerformEffect)
import Iris.StyleX as StyleX
import Iris.StyleX.When as When
import React.Basic (JSX, ReactComponent, element, fragment)
import React.Basic.Hooks as Hooks
import Website.Breakpoints (breakpoints)
import Website.Components.Icon as Icon
import Website.Components.NavigationLink as NavigationLink
import Yoga.React.DOM as DOM

data Page
  = GettingStarted
  | Installation
  | LanguageServer
  | MCP
  | Formatting
  | ModuleMetadata
  | StyleX

derive instance Eq Page

pages :: Array Page
pages = [ GettingStarted, Installation, LanguageServer, MCP, Formatting, ModuleMetadata, StyleX ]

pageHref :: Page -> String
pageHref = case _ of
  GettingStarted -> "/docs/getting-started/"
  Installation -> "/docs/installation/"
  LanguageServer -> "/docs/language-server/"
  MCP -> "/docs/mcp/"
  Formatting -> "/docs/formatting/"
  ModuleMetadata -> "/docs/module-metadata/"
  StyleX -> "/docs/stylex/"

pageNumber :: Page -> String
pageNumber entry = case fromMaybe 0 (findIndex (_ == entry) pages) + 1 of
  number
    | number < 10 -> "0" <> show number
  number -> show number

pageTitle :: Page -> String
pageTitle = case _ of
  GettingStarted -> "Getting started"
  Installation -> "Installation"
  LanguageServer -> "Language server"
  MCP -> "MCP"
  Formatting -> "Formatting"
  ModuleMetadata -> "Module metadata"
  StyleX -> "StyleX"

type Section = { id :: String, title :: String, body :: Array JSX }

type SectionLink = { id :: String, title :: String }

type Links =
  { listClassName :: String
  , className :: String
  , currentClassName :: String
  , canvasClassName :: String
  , contentClassName :: String
  }

foreign import sectionNavigationImpl ::
  ReactComponent { sections :: Array SectionLink, links :: Links }

foreign import navigationBarImpl ::
  ReactComponent
    { sections :: Array SectionLink
    , links :: Links
    , pages :: JSX
    , classes ::
        { bar :: String
        , pagesTrigger :: String
        , pagesIcon :: String
        , sectionsTrigger :: String
        , label :: String
        , current :: String
        , chevron :: String
        , popover :: String
        , pagesPopover :: String
        , dialog :: String
        }
    }

articleGutter :: String
articleGutter = "max(clamp(24px, 4vw, 48px), (100% - 42rem) / 2)"

fadeIn = StyleX.keyframes { from: { opacity: 0 }, to: { opacity: 1 } }
fadeOut = StyleX.keyframes { from: { opacity: 1 }, to: { opacity: 0 } }

styles = StyleX.create
  { layout:
      { color: "var(--text-secondary)"
      , display: "grid"
      , marginInline: "auto"
      , maxWidth: "var(--container-wide)"
      , gridTemplateColumns:
          StyleX.conditionalValue "var(--rail-width) minmax(0, 1fr) var(--rail-width)"
            [ StyleX.conditionalCase breakpoints.above720To1160 "var(--rail-width) minmax(0, 1fr)"
            , StyleX.conditionalCase breakpoints.upTo720 "minmax(0, 1fr)"
            ]
      , alignItems: "start"
      }
  , rail:
      { display:
          StyleX.conditionalValue "block" [ StyleX.conditionalCase breakpoints.upTo720 "none" ]
      , position: "sticky"
      , top: 0
      , height: "100dvh"
      , overflowY: "auto"
      , scrollbarWidth: "thin"
      , paddingInline: "calc(var(--gutter) - 12px)"
      , paddingBlockStart: 48
      , paddingBlockEnd: 32
      }
  , sectionRail:
      { display:
          StyleX.conditionalValue "block" [ StyleX.conditionalCase breakpoints.upTo1160 "none" ]
      }
  , column:
      { minWidth: 0
      , borderInlineColor: "var(--border-default)"
      , borderInlineStyle: "solid"
      , borderInlineStartWidth:
          StyleX.conditionalValue 1 [ StyleX.conditionalCase breakpoints.upTo720 0 ]
      , borderInlineEndWidth:
          StyleX.conditionalValue 1 [ StyleX.conditionalCase breakpoints.upTo1160 0 ]
      }
  , bar:
      { display:
          StyleX.conditionalValue "none" [ StyleX.conditionalCase breakpoints.upTo1160 "flex" ]
      , position: "sticky"
      , top: 0
      , zIndex: 15
      , height: 48
      , backgroundColor: "var(--granite-900)"
      , borderBlockEndColor: "var(--border-default)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      }
  , trigger:
      { alignItems: "center"
      , gap: 12
      , height: "100%"
      , paddingInline: 16
      , backgroundColor:
          { default: "transparent"
          , ":hover": "var(--surface-2)"
          , "[aria-expanded=true]": "var(--surface-2)"
          }
      , color: "var(--text-primary)"
      , cursor: "pointer"
      , fontSize: 14
      , textAlign: "start"
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: -2
      }
  , pagesTrigger:
      { display:
          StyleX.conditionalValue "none" [ StyleX.conditionalCase breakpoints.upTo720 "flex" ]
      , flexShrink: 0
      , gap: 8
      , paddingInlineStart: articleGutter
      , borderInlineEndColor: "var(--border-default)"
      , borderInlineEndStyle: "solid"
      , borderInlineEndWidth: 1
      }
  , sectionsTrigger:
      { display: "grid"
      , gridTemplateColumns: StyleX.conditionalValue "auto minmax(0, 1fr) auto"
          [ StyleX.conditionalCase breakpoints.upTo480 "minmax(0, 1fr) auto" ]
      , alignContent: "center"
      , rowGap: 0
      , flexGrow: 1
      , minWidth: 0
      , paddingInlineStart: StyleX.conditionalValue articleGutter
          [ StyleX.conditionalCase breakpoints.upTo720 "16px" ]
      , paddingInlineEnd: articleGutter
      }
  , barLabel: { flexShrink: 0, fontWeight: 600 }
  , barCurrent:
      { minWidth: 0
      , fontSize: StyleX.conditionalValue 14 [ StyleX.conditionalCase breakpoints.upTo480 12 ]
      , overflow: "hidden"
      , textOverflow: "ellipsis"
      , whiteSpace: "nowrap"
      , color: "var(--text-tertiary)"
      }
  , barIcon: { flexShrink: 0, fontSize: 16, color: "var(--text-tertiary)" }
  , chevron: { gridColumnStart: -2, gridRowStart: 1, gridRowEnd: 3 }
  , popover:
      { width: "var(--trigger-width)"
      , overflowY: "auto"
      , backgroundColor: "var(--granite-900)"
      , borderBlockEndColor: "var(--border-default)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      , boxShadow: "0 8px 20px #38163212"
      , outline: "none"
      , animationName: { default: "none", "[data-entering]": fadeIn, "[data-exiting]": fadeOut }
      , animationDuration: { default: "140ms", "@media (prefers-reduced-motion: reduce)": "0ms" }
      }
  , pagesPopover: { height: "calc(100dvh - 48px)" }
  , popoverDialog:
      { paddingInline: "calc(" <> articleGutter <> " - 12px)", paddingBlock: 20, outline: "none" }
  , label:
      { fontSize: 15
      , fontWeight: 650
      , letterSpacing: "-0.015em"
      , color: "var(--text-primary)"
      , paddingInline: 12
      , marginBlockEnd: 10
      }
  , pagesLabel:
      { display:
          StyleX.conditionalValue "block" [ StyleX.conditionalCase breakpoints.upTo720 "none" ]
      }
  , links: { display: "flex", flexDirection: "column", gap: 2 }
  , resources:
      { marginInline: 12
      , paddingInline: 0
      , marginBlockStart: 24
      , paddingBlockStart: 24
      , borderBlockStartColor: "var(--border-default)"
      , borderBlockStartStyle: "solid"
      , borderBlockStartWidth: 1
      }
  , link:
      { position: "relative"
      , isolation: "isolate"
      , overflow: "hidden"
      , borderRadius: 14
      , cornerShape: "squircle"
      , backgroundColor: { default: "transparent", ":hover": "var(--surface-2)" }
      , color: { default: "var(--text-secondary)", ":hover": "var(--text-primary)" }
      , cursor: "pointer"
      , display: "flex"
      , paddingBlock: StyleX.conditionalValue 8 [ StyleX.conditionalCase breakpoints.upTo720 12 ]
      , paddingInline: 12
      , fontSize: 14
      , lineHeight: 1.4
      , textDecoration: "none"
      , outlineColor: "var(--focus-ring)"
      }
  , current:
      { backgroundColor: "var(--syn-highlight)", color: "var(--accent-text)", fontWeight: 600 }
  , pageLabel: { alignItems: "baseline", display: "flex", gap: 12 }
  , pageNumber:
      { color: "var(--text-tertiary)"
      , fontFamily: "var(--font-mono)"
      , fontSize: 11
      , fontVariantNumeric: "tabular-nums"
      }
  , currentNumber: { color: "inherit" }
  , anchorMark:
      { color: "var(--accent-text)"
      , fontWeight: 400
      , marginInlineStart: "0.35em"
      , opacity: StyleX.conditionalValue 0.0
          [ When.ancestor ":hover" 1.0
          , StyleX.conditionalCase "@media (hover: none)" 0.6
          , StyleX.conditionalCase ":focus-visible" 1.0
          ]
      , outlineColor: "var(--focus-ring)"
      , outlineOffset: 2
      , textDecoration: "none"
      , transitionDuration: "120ms"
      , transitionProperty: "opacity"
      }
  , pager:
      { borderBlockStartColor: "var(--border-default)"
      , borderBlockStartStyle: "solid"
      , borderBlockStartWidth: 1
      , display: "grid"
      , gap: 16
      , gridTemplateColumns: StyleX.conditionalValue "repeat(2, minmax(0, 1fr))"
          [ StyleX.conditionalCase breakpoints.upTo480 "minmax(0, 1fr)" ]
      , paddingBlockStart: 24
      }
  , pagerLink:
      { backgroundColor: { default: "var(--surface-1)", ":hover": "var(--surface-2)" }
      , borderColor: "var(--border-default)"
      , borderStyle: "solid"
      , borderWidth: 1
      , borderRadius: "var(--window-radius)"
      , cornerShape: "squircle"
      , boxShadow: { default: "var(--raised)", ":active": "var(--pressed)" }
      , color: "var(--text-primary)"
      , display: "flex"
      , flexDirection: "column"
      , gap: 4
      , outlineColor: "var(--focus-ring)"
      , paddingBlock: 18
      , paddingInline: 20
      , textDecoration: "none"
      , transitionDuration: "140ms"
      , transitionProperty: "background-color"
      }
  , nextLink:
      { alignItems: "flex-end"
      , gridColumnStart:
          StyleX.conditionalValue "2" [ StyleX.conditionalCase breakpoints.upTo480 "auto" ]
      , textAlign: "end"
      }
  , onlyLink: { gridColumnEnd: -1, gridColumnStart: 1 }
  , pagerLabel:
      { alignItems: "center"
      , color: "var(--accent-text)"
      , display: "flex"
      , gap: 8
      , fontSize: 14
      , fontWeight: 500
      }
  , pagerArrow: { display: "inline-flex", fontSize: 15 }
  , backArrow: { transform: "rotate(180deg)" }
  , pagerTitle: { fontSize: "1.125em", fontWeight: 600, letterSpacing: "-0.02em" }
  , resourceIcon:
      { display: "inline-flex", flexShrink: 0, fontSize: 11, color: "var(--text-tertiary)" }
  , article:
      { paddingInline: articleGutter
      , fontSize: "clamp(16px, 1.35vw, 17px)"
      , lineHeight: 1.65
      , textWrap: "pretty"
      , paddingBlockStart:
          StyleX.conditionalValue 40 [ StyleX.conditionalCase breakpoints.upTo720 32 ]
      , paddingBlockEnd: 80
      , scrollMarginTop:
          StyleX.conditionalValue 0 [ StyleX.conditionalCase breakpoints.upTo1160 48 ]
      }
  , title:
      { fontSize: "clamp(34px, 4.4vw, 54px)"
      , color: "var(--text-primary)"
      , fontWeight: 600
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , lineHeight: 1.1
      , marginBlockEnd: 20
      }
  , intro:
      { borderBlockEndColor: "var(--border-default)"
      , borderBlockEndStyle: "solid"
      , borderBlockEndWidth: 1
      , display: "flex"
      , flexDirection: "column"
      , gap: 16
      , marginBlockEnd: 32
      , paddingBlockEnd: 32
      }
  , section:
      { marginBlockEnd: 40
      , scrollMarginTop:
          StyleX.conditionalValue 32 [ StyleX.conditionalCase breakpoints.upTo1160 80 ]
      }
  , heading:
      { fontSize: "clamp(24px, 2.4vw, 30px)"
      , color: "var(--text-primary)"
      , fontWeight: 600
      , fontVariationSettings: "'opsz' 32"
      , letterSpacing: "-0.025em"
      , lineHeight: 1.2
      , marginBlockEnd: 16
      }
  , body: { display: "flex", flexDirection: "column", gap: 16 }
  }

styleProps = StyleX.recordProps styles

documentationPage ::
  String -> { page :: Page, intro :: Array JSX, sections :: Array Section } -> ReactComponent {}
documentationPage name content = unsafePerformEffect $ Hooks.reactComponent name \_ ->
  pure $ documentation content

documentation :: { page :: Page, intro :: Array JSX, sections :: Array Section } -> JSX
documentation { page, intro, sections } = DOM.div styleProps.layout
  [ DOM.aside styleProps.rail pageNavigation
  , DOM.div styleProps.column
      [ element navigationBarImpl
          { sections: sectionLinks
          , links
          , pages: pageNavigation
          , classes:
              { bar: styleProps.bar.className
              , pagesTrigger: (StyleX.props [ styles.trigger, styles.pagesTrigger ]).className
              , pagesIcon: styleProps.barIcon.className
              , sectionsTrigger: (StyleX.props [ styles.trigger, styles.sectionsTrigger ]).className
              , label: styleProps.barLabel.className
              , current: styleProps.barCurrent.className
              , chevron: (StyleX.props [ styles.barIcon, styles.chevron ]).className
              , popover: styleProps.popover.className
              , pagesPopover: (StyleX.props [ styles.popover, styles.pagesPopover ]).className
              , dialog: styleProps.popoverDialog.className
              }
          }
      , DOM.main { className: styleProps.article.className, id: "content", tabIndex: -1 }
          [ DOM.h1 styleProps.title (pageTitle page)
          , DOM.div styleProps.intro intro
          , DOM.div {} (map section sections)
          , pager
          ]
      ]
  , DOM.aside (StyleX.props [ styles.rail, styles.sectionRail ])
      [ DOM.nav { "aria-label": "On this page" }
          [ DOM.p styleProps.label "On this page"
          , element sectionNavigationImpl { sections: sectionLinks, links }
          ]
      ]
  ]
  where
  sectionLinks = map (\{ id, title } -> { id, title }) sections
  links =
    { listClassName: styleProps.links.className
    , className: styleProps.link.className
    , currentClassName: (StyleX.props [ styles.link, styles.current ]).className
    , canvasClassName: NavigationLink.classNames.canvas
    , contentClassName: NavigationLink.classNames.content
    }
  pageNavigation = DOM.nav { "aria-label": "Documentation" }
    [ DOM.p (StyleX.props [ styles.label, styles.pagesLabel ]) "Pages"
    , DOM.div styleProps.links (map pageLink pages)
    , DOM.p (StyleX.props [ styles.label, styles.resources ]) "Resources"
    , resources
    ]
  pageLink entry = NavigationLink.navigationLink
    { href: pageHref entry
    , className:
        (StyleX.props [ styles.link, StyleX.conditional (entry == page) styles.current ]).className
    , current: entry == page
    , content: DOM.span styleProps.pageLabel
        [ DOM.span
            ( StyleX.props
                [ styles.pageNumber, StyleX.conditional (entry == page) styles.currentNumber ]
            )
            (pageNumber entry)
        , DOM.text (pageTitle entry)
        ]
    }
  position = fromMaybe 0 (findIndex (_ == page) pages)
  pager = DOM.nav { className: styleProps.pager.className, "aria-label": "Previous and next pages" }
    [ foldMap (pagerLink "Previous" false) (index pages (position - 1))
    , foldMap (pagerLink "Next" true) (index pages (position + 1))
    ]
  pagerLink label next entry = DOM.a
    { className:
        ( StyleX.props
            [ styles.pagerLink
            , StyleX.conditional next styles.nextLink
            , StyleX.conditional (position == 0 || position == length pages - 1) styles.onlyLink
            ]
        ).className
    , href: pageHref entry
    }
    [ DOM.span styleProps.pagerLabel
        [ if next then mempty else arrow [ styles.backArrow ]
        , DOM.text label
        , if next then arrow [] else mempty
        ]
    , DOM.span styleProps.pagerTitle (pageTitle entry)
    ]
  arrow extra = DOM.span (StyleX.props ([ styles.pagerArrow ] <> extra))
    (element Icon.arrowRight { "aria-hidden": true, focusable: false })
  resources = DOM.div styleProps.links
    [ resource "https://github.com/purefunctor/purescript-iris" "Compiler source"
    , resource "https://github.com/purefunctor/purescript-iris/releases" "Releases"
    , resource "https://pursuit.purescript.org" "Library documentation"
    ]
  resource href label = NavigationLink.navigationLink
    { href
    , className: styleProps.link.className
    , current: false
    , content: fragment
        [ DOM.text label
        , DOM.span styleProps.resourceIcon
            (element Icon.externalLink { "aria-hidden": true, focusable: false })
        ]
    }
  section { id, title: heading, body } = DOM.section { className: styleProps.section.className, id }
    [ DOM.h2 (StyleX.props [ styles.heading, StyleX.defaultMarker ])
        [ DOM.text heading
        , DOM.a
            { className: styleProps.anchorMark.className
            , href: "#" <> id
            , "aria-label": "Link to " <> heading
            }
            "#"
        ]
    , DOM.div styleProps.body body
    ]
