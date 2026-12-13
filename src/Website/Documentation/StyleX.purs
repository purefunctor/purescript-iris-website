module Website.Documentation.StyleX (component) where

import Prelude

import Data.Maybe (Maybe(..))
import Effect.Unsafe (unsafePerformEffect)
import React.Basic (JSX, ReactComponent)
import React.Basic.Hooks as Hooks
import Website.Components.CodeBlock as CodeBlock
import Website.Components.Documentation as Documentation
import Website.Components.TypeHint as TypeHint
import Website.Documentation.Prose (inlineCode, link, paragraph)
import Yoga.React.DOM as DOM

foreign import hintLines :: String -> TypeHint.Lines

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "StyleX" \_ ->
  pure $ Documentation.documentation
    { page: Documentation.StyleX
    , intro:
        [ paragraph
            [ link "https://stylexjs.com/" "StyleX"
            , DOM.text
                " lets you define styles next to the components that use them. Iris compiles those definitions to JavaScript, and the StyleX plugin turns them into CSS classes at build time."
            ]
        ]
    , sections
    }

example :: CodeBlock.Language -> String -> String -> JSX
example language filename code = render
  { code
  , filename
  , highlight: []
  , language
  , lineNumbers: false
  , note: Nothing
  , surface: CodeBlock.Flat
  }
  where
  render = case language of
    CodeBlock.PureScript -> CodeBlock.codeBlockWith (TypeHint.render (hintLines code)) Nothing
    _ -> CodeBlock.codeBlock

source :: String -> JSX
source = example CodeBlock.PureScript "src/Label.purs"

sections :: Array Documentation.Section
sections =
  [ { id: "defining-styles"
    , title: "Defining styles"
    , body:
        [ paragraph
            [ DOM.text
                "Consider a label that’s normally gray. To highlight it, we want to change its color to purple without changing its size. We can describe both styles in one call to "
            , inlineCode "StyleX.create"
            , DOM.text ":"
            ]
        , source """module Label where

import Iris.StyleX as StyleX
import Iris.StyleX.Types as Types
import Iris.StyleX.When as When

styles = StyleX.create
  { base: { color: "gray", fontSize: 16 }
  , highlighted: { color: "purple" }
  }"""
        , paragraph
            [ DOM.text
                "StyleX calls each named group of properties a namespace. We chose the names "
            , inlineCode "base"
            , DOM.text " and "
            , inlineCode "highlighted"
            , DOM.text ". Iris infers a record with those two fields, each of type "
            , inlineCode "StyleX.Style"
            , DOM.text ". A typo like "
            , inlineCode "styles.highlight"
            , DOM.text " is a type error. The StyleX plugin checks the CSS properties themselves."
            ]
        ]
    }
  , { id: "using-styles"
    , title: "Using styles"
    , body:
        [ paragraph
            [ inlineCode "StyleX.props"
            , DOM.text
                " takes a style or an array of styles. For these static styles it returns a record with a "
            , inlineCode "className"
            , DOM.text " field that you can pass to a React element."
            ]
        , source """plain = StyleX.props styles.base

important = StyleX.props [ styles.base, styles.highlighted ]"""
        , paragraph
            [ DOM.text
                "Both labels have a font size of 16px. When two styles set the same property, the last one in the array wins. That makes "
            , inlineCode "important"
            , DOM.text
                " purple. Reversing the array would make it gray. Changing the order of the fields in "
            , inlineCode "StyleX.create"
            , DOM.text " has no effect."
            ]
        , paragraph
            [ DOM.text "For a renderer that expects a "
            , inlineCode "class"
            , DOM.text " attribute, use "
            , inlineCode "StyleX.attrs"
            , DOM.text " instead."
            ]
        ]
    }
  , { id: "compiled-output"
    , title: "From PureScript to CSS"
    , body:
        [ paragraph [ DOM.text "Here’s the JavaScript Iris emits for those definitions:" ]
        , example CodeBlock.JavaScript "output/Label/index.js"
            """import * as $stylex from "@stylexjs/stylex";
export const styles = $stylex.create({
  base: {
    color: "gray",
    fontSize: 16 | 0
  },
  highlighted: { color: "purple" }
});
export const plain = $stylex.props(styles.base);
export const important = $stylex.props([styles.base, styles.highlighted]);"""
        , paragraph
            [ DOM.text "Notice the import. Iris provides "
            , inlineCode "Iris.StyleX"
            , DOM.text " at compile time and emits calls directly to "
            , inlineCode "@stylexjs/stylex"
            , DOM.text
                ". The StyleX plugin looks for calls to that package. If Iris hid the call to "
            , inlineCode "create"
            , DOM.text
                " behind a wrapper, the plugin would see a function parameter where it needs to read the actual colors and sizes."
            ]
        , paragraph
            [ DOM.text
                "That’s why Iris requires a direct, fully applied call and checks that the style definitions are statically known. Your bundler’s "
            , link "https://stylexjs.com/docs/learn/installation/" "StyleX plugin"
            , DOM.text " can then replace both calls to "
            , inlineCode "props"
            , DOM.text " with ordinary objects. Here’s the output from StyleX 0.19.0:"
            ]
        , example CodeBlock.JavaScript "Label after StyleX" """export const plain = {
  className: "xkn7p67 x1j61zf2"
};
export const important = {
  className: "x1j61zf2 x125ip1n"
};"""
        , paragraph
            [ DOM.text "Both strings contain "
            , inlineCode "x1j61zf2"
            , DOM.text ". That’s the class for "
            , inlineCode ".x1j61zf2{font-size:16px}"
            , DOM.text
                ". StyleX generates that rule once. Only the color class changes between the two labels."
            ]
        ]
    }
  , { id: "conditional-styles"
    , title: "Conditional styles"
    , body:
        [ paragraph
            [ DOM.text
                "What if the label should only be purple when it’s selected? The colors are still known at build time. Only the choice between them depends on the application."
            ]
        , source """label selected = StyleX.props
  [ styles.base
  , StyleX.conditional selected styles.highlighted
  ]"""
        , paragraph
            [ DOM.text "In JavaScript, StyleX accepts "
            , inlineCode "false"
            , DOM.text
                " in a list of styles and ignores it. In PureScript, every element of an array must have the same type. "
            , inlineCode "StyleX.conditional"
            , DOM.text " has type "
            , inlineCode "Boolean -> StyleX.Style -> StyleX.Style"
            , DOM.text
                ", so the array still contains only styles. Iris translates the condition to JavaScript’s "
            , inlineCode "&&"
            , DOM.text " operator:"
            ]
        , example CodeBlock.JavaScript "output/Label/index.js" """export function label(selected) {
  return $stylex.props([styles.base, selected && styles.highlighted]);
}"""
        ]
    }
  , { id: "pseudo-classes-and-media-queries"
    , title: "Pseudo-classes and media queries"
    , body:
        [ paragraph
            [ DOM.text
                "The browser can decide whether a link is under the pointer or the viewport is wide enough for larger text. Put these conditions on the property they change:"
            ]
        , source """links = StyleX.create
  { title:
      { color: { default: "purple", ":hover": "indigo" }
      , fontSize: { default: 16, "@media (min-width: 800px)": 20 }
      }
  }"""
        , paragraph
            [ DOM.text
                "The link turns indigo on hover at any width. At 800px and above, the text grows from 16px to 20px. The quotes around "
            , inlineCode ":hover"
            , DOM.text " and the media query let us use them as PureScript record labels."
            ]
        ]
    }
  , { id: "dynamic-styles"
    , title: "Dynamic styles"
    , body:
        [ paragraph
            [ DOM.text
                "Sometimes the value itself is unknown until render time. A bar next to the label might need to match a width measured in the browser. In that case, the namespace can be a function:"
            ]
        , source """bars = StyleX.create
  { fill: \(width :: Int) -> { width: width } }

bar width = StyleX.props (bars.fill width)"""
        , paragraph
            [ DOM.text "All widths share a single CSS rule: "
            , inlineCode ".x5lhr3w{width:var(--x-width)}"
            , DOM.text ". This time "
            , inlineCode "StyleX.props"
            , DOM.text " returns two fields. "
            , inlineCode "className"
            , DOM.text " selects the rule and "
            , inlineCode "style"
            , DOM.text " supplies the CSS variable. Pass both to the element. For "
            , inlineCode "bar 120"
            , DOM.text ", the variable holds "
            , inlineCode "120px"
            , DOM.text "."
            ]
        ]
    }
  , { id: "style-records"
    , title: "Style records"
    , body:
        [ paragraph
            [ DOM.text
                "When several elements each need a single style, you can convert the whole record at once. Iris expands "
            , inlineCode "StyleX.recordProps"
            , DOM.text " into a call to "
            , inlineCode "StyleX.props"
            , DOM.text " for each field."
            ]
        , source """labelProps = StyleX.recordProps styles
labelAttrs = StyleX.recordAttrs styles
htmlLabel = StyleX.attrs [ styles.base, styles.highlighted ]

meter width = StyleX.props
  [ StyleX.dynamicStyle styles.base, bars.fill width ]"""
        , paragraph
            [ inlineCode "labelProps.base"
            , DOM.text " gives the same result as "
            , inlineCode "StyleX.props styles.base"
            , DOM.text ". To combine a static style with the bar’s dynamic width, "
            , inlineCode "StyleX.dynamicStyle"
            , DOM.text
                " gives both entries the same type. Iris removes the conversion from the JavaScript."
            ]
        ]
    }
  , { id: "themes"
    , title: "Constants, variables, and themes"
    , body:
        [ paragraph
            [ DOM.text
                "A media query can be a constant because it stays the same across themes. A text color can be a CSS variable so that a theme can override it."
            ]
        , source """screens = StyleX.defineConsts { wide: "@media (min-width: 800px)" }
palette = StyleX.defineVars { ink: Types.color "black" }
inverse = StyleX.createTheme palette { ink: Types.color "white" }

text = StyleX.create { body: { color: palette.ink } }
inverseText = StyleX.props [ text.body, inverse ]"""
        , paragraph
            [ DOM.text "Here "
            , inlineCode "Types"
            , DOM.text " is "
            , inlineCode "Iris.StyleX.Types"
            , DOM.text ". Its helpers produce a "
            , inlineCode "TypedValue"
            , DOM.text " so StyleX can register the CSS type of a "
            , inlineCode "Variable"
            , DOM.text
                ". The same text style reads black by default and white under the inverse theme."
            ]
        , paragraph
            [ DOM.text
                "Export constants, variables, and named markers as top-level bindings. Iris writes them to "
            , inlineCode "index.stylex.js"
            , DOM.text " and re-exports them from "
            , inlineCode "index.js"
            , DOM.text " so the plugin can resolve them across modules."
            ]
        ]
    }
  , { id: "conditions-and-markers"
    , title: "Conditions and markers"
    , body:
        [ paragraph
            [ DOM.text "PureScript record labels must be literal. To use the media query in "
            , inlineCode "screens.wide"
            , DOM.text " as a condition, pass it to "
            , inlineCode "StyleX.conditionalCase"
            , DOM.text ". A marker lets the caption respond to a state on another element."
            ]
        , source """parentProps = StyleX.props StyleX.defaultMarker

row = StyleX.defineMarker
rowProps = StyleX.props [ styles.base, StyleX.markerStyle row ]

details = StyleX.create
  { caption:
      { fontSize: StyleX.conditionalValue 14
          [ StyleX.conditionalCase screens.wide 16 ]
      , color: StyleX.conditionalValue "gray"
          [ When.ancestorMarker ":hover" row "purple" ]
      }
  }"""
        , paragraph
            [ DOM.text "Apply "
            , inlineCode "rowProps"
            , DOM.text " to the parent and "
            , inlineCode "StyleX.props details.caption"
            , DOM.text
                " to the child. Hovering over the row turns the caption purple. The helpers in "
            , inlineCode "Iris.StyleX.When"
            , DOM.text " produce a "
            , inlineCode "ConditionalCase"
            , DOM.text " just like "
            , inlineCode "conditionalCase"
            , DOM.text "."
            ]
        ]
    }
  , { id: "animation-and-fallbacks"
    , title: "Animation and fallbacks"
    , body:
        [ paragraph
            [ DOM.text
                "Consider a popup anchored below a button. It fades in over 200ms. If there isn’t enough room below the button, the browser can try placing it above instead."
            ]
        , source """fade = StyleX.keyframes { from: { opacity: 0 }, to: { opacity: 1 } }
transition = StyleX.viewTransitionClass
  { old: { animationDuration: "120ms" } }
above = StyleX.positionTry { positionArea: "block-start" }

popup = StyleX.create
  { panel:
      { animationName: fade
      , animationDuration: "200ms"
      , viewTransitionClass: transition
      , positionArea: "block-end"
      , positionTryFallbacks: above
      , width: StyleX.firstThatWorks [ "fit-content", "auto" ]
      }
  }"""
        , paragraph
            [ inlineCode "firstThatWorks"
            , DOM.text " lists widths in order of preference. StyleX emits "
            , inlineCode "width:auto;width:fit-content"
            , DOM.text " so a browser that understands both uses the last declaration."
            ]
        ]
    }
  , { id: "api-reference"
    , title: "Iris.StyleX API reference"
    , body: [ example CodeBlock.PureScript "Iris.StyleX" reference ]
    }
  ]

reference :: String
reference = """-- | Define named styles. Each field becomes a style or a function.
create :: forall input output. CompileStyles input output =>
  { | input } -> { | output }

-- | Combine styles into React props. Later styles win conflicts.
props :: forall input output. PropsInput input output =>
  input -> output

-- | Return HTML attributes with class instead of className.
attrs :: forall input output. PropsInput input output =>
  input -> Attrs

-- | Apply props to each field of a static style record.
recordProps :: forall input output. CompileProps input output =>
  { | input } -> { | output }

-- | Apply attrs to each field of a static style record.
recordAttrs :: forall input output. CompileAttrs input output =>
  { | input } -> { | output }

-- | Include a style only when the condition holds.
conditional :: Boolean -> Style -> Style

-- | Include a static style in an array of dynamic styles.
dynamicStyle :: Style -> DynamicStyle

-- | Define constants that StyleX substitutes at build time.
defineConsts :: forall constants. { | constants } -> { | constants }

-- | Declare CSS variables and their default values.
defineVars :: forall input output. CompileVars input output =>
  { | input } -> { | output }

-- | Override variables on an element and its descendants.
createTheme :: forall variables overrides.
  ThemeOverrides variables overrides =>
  { | variables } -> { | overrides } -> Style

-- | Combine a default property value with its conditional cases.
conditionalValue :: forall value.
  value -> Array (ConditionalCase value) -> ConditionalValue value

-- | Pair a static condition with the value to use when it matches.
conditionalCase :: forall value.
  String -> value -> ConditionalCase value

-- | Mark an element for an unnamed condition such as When.ancestor.
defaultMarker :: Style

-- | Create a named marker for conditions such as When.ancestorMarker.
defineMarker :: Marker

-- | Include a named marker in an array of styles.
markerStyle :: Marker -> Style

-- | Define animation steps for animationName.
keyframes :: forall frames. { | frames } -> Keyframes

-- | Name a set of rules for elements in a view transition.
viewTransitionClass :: forall options. { | options } -> String

-- | Name a fallback position for an anchored element.
positionTry :: forall declarations. { | declarations } -> String

-- | Use the first value the browser supports.
firstThatWorks :: forall value. Array value -> value

-- | Styles and element attributes
Style :: Type
DynamicStyle :: Type
Props :: Type
DynamicProps :: Type
InlineStyle :: Type
Attrs :: Type

-- | Theme variables and typed CSS values
Variable :: Type -> Type
TypedValue :: Type -> Type -> Type

-- | Conditions, markers, and animations
ConditionalValue :: Type -> Type
ConditionalCase :: Type -> Type
Marker :: Type
Keyframes :: Type"""
