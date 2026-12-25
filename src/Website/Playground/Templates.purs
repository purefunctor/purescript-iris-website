module Website.Playground.Templates (templateList) where

import Prelude

import Iris.StyleX as StyleX
import React.Basic (JSX)
import React.Basic.Events (handler_)
import Website.Playground.Button.Styles (buttonStyles)
import Website.Playground.Scroll (scroll)
import Website.Playground.Types (Actions, Template)
import Yoga.React.DOM as DOM

styles = StyleX.create
  { root:
      { "--sidebar-width": "initial"
      , backgroundColor: "var(--granite-950)"
      , borderBlockStartColor: "var(--border-subtle)"
      , borderBlockStartStyle: "solid"
      , borderBlockStartWidth: 1
      , display: "flex"
      , flexBasis: "auto"
      , flexDirection: "column"
      , flexGrow: 0
      , flexShrink: 1
      , maxHeight: "65%"
      , minHeight: 0
      }
  , scroll: { flexGrow: 1, minHeight: 0 }
  , header: { alignItems: "center", display: "flex", height: 44, paddingInlineStart: 14 }
  , title: { fontSize: 13, fontWeight: 650 }
  , list:
      { listStyle: "none", margin: 0, paddingBlockEnd: 8, paddingBlockStart: 0, paddingInline: 6 }
  , row:
      { borderRadius: 999
      , cornerShape: "squircle"
      , fontFamily: "var(--font-sans)"
      , fontSize: 13
      , fontWeight: 500
      , paddingBlock: 7
      , paddingInline: 10
      }
  }

styleProps = StyleX.recordProps styles

templateList :: { templates :: Array Template, actions :: Actions } -> JSX
templateList { templates, actions } =
  DOM.nav { className: styleProps.root.className, "aria-labelledby": "playground-templates" }
    [ DOM.div styleProps.header
        [ DOM.h2 { className: styleProps.title.className, id: "playground-templates" } "Templates" ]
    , scroll styleProps.scroll.className [ DOM.ul styleProps.list (map item templates) ]
    ]
  where
  item template = DOM.li {}
    [ DOM.button
        { className: (StyleX.props [ buttonStyles.listRow, styles.row ]).className
        , onClick: handler_ (actions.loadTemplate template.id)
        , title: "Replace the project with " <> template.name <> ": " <> template.description
        , type: "button"
        }
        template.name
    ]
