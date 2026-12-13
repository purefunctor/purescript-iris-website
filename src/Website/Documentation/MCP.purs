module Website.Documentation.MCP (component) where

import Prelude

import Data.Maybe (Maybe(..))
import Effect.Unsafe (unsafePerformEffect)
import React.Basic (JSX, ReactComponent)
import React.Basic.Hooks as Hooks
import Website.Components.CodeBlock as CodeBlock
import Website.Components.Documentation as Documentation
import Website.Documentation.Prose (inlineCode, item, link, list, paragraph)
import Yoga.React.DOM as DOM

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "MCP" \_ ->
  pure $ Documentation.documentation
    { page: Documentation.MCP
    , intro:
        [ paragraph
            [ DOM.text
                "Iris includes a Model Context Protocol (MCP) server. It lets your coding agent query the compiler about your project and its dependencies, using the same build that "
            , inlineCode "iris watch"
            , DOM.text " keeps in memory."
            ]
        ]
    , sections
    }

query :: String -> Array JSX -> JSX
query name description = item ([ inlineCode name, DOM.text " " ] <> description)

sections :: Array Documentation.Section
sections =
  [ { id: "setup"
    , title: "Setup"
    , body:
        [ paragraph
            [ DOM.text "Install Iris and Spago as described in "
            , link "/docs/getting-started/" "Getting started"
            , DOM.text ". Run "
            , inlineCode "iris watch"
            , DOM.text
                " in your project root and leave it running. If your development server already runs the watcher, use that one."
            ]
        , paragraph
            [ DOM.text "Configure your agent to launch "
            , inlineCode "iris watch mcp"
            , DOM.text
                " in the same directory over standard input and output. For clients that use "
            , inlineCode "mcpServers"
            , DOM.text ", add this entry:"
            ]
        , CodeBlock.codeBlock
            { code: """{
  "mcpServers": {
    "iris": {
      "command": "iris",
      "args": ["watch", "mcp"]
    }
  }
}"""
            , filename: "MCP configuration"
            , highlight: []
            , language: CodeBlock.JSON
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , paragraph
            [ DOM.text "If you started the watcher with "
            , inlineCode "iris watch --output generated"
            , DOM.text ", set "
            , inlineCode "args"
            , DOM.text " to "
            , inlineCode "[\"watch\", \"mcp\", \"--output\", \"generated\"]"
            , DOM.text
                ". If a tool reports that it can't find the watcher, start it and retry the call. The MCP server can stay running."
            ]
        ]
    }
  , { id: "queries"
    , title: "Queries"
    , body:
        [ paragraph
            [ DOM.text "In a project that depends on "
            , inlineCode "arrays"
            , DOM.text ", ask your agent to look up the type of "
            , inlineCode "Data.Array.take"
            , DOM.text ". The "
            , inlineCode "signature"
            , DOM.text " tool returns the function's documentation and type:"
            ]
        , CodeBlock.codeBlock
            { code: "take :: forall a. Int -> Array a -> Array a"
            , filename: "Data.Array"
            , highlight: []
            , language: CodeBlock.PureScript
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , DOM.h3 {} "Find a declaration"
        , list
            [ query "search"
                [ DOM.text "matches names against a "
                , inlineCode "pattern"
                , DOM.text " such as "
                , inlineCode "foldl"
                , DOM.text ". You can skip letters."
                ]
            , query "search_type"
                [ DOM.text "finds values by type. Pass a "
                , inlineCode "signature"
                , DOM.text " such as "
                , inlineCode "Int -> String"
                , DOM.text "."
                ]
            ]
        , DOM.h3 {} "Inspect a declaration"
        , paragraph
            [ DOM.text "Pass the qualified "
            , inlineCode "name"
            , DOM.text ", such as "
            , inlineCode "Data.Array.take"
            , DOM.text ". If a value and a type share a name, set "
            , inlineCode "namespace"
            , DOM.text " to "
            , inlineCode "value"
            , DOM.text " or "
            , inlineCode "type"
            , DOM.text " to select one in the first three queries."
            ]
        , list
            [ query "signature"
                [ DOM.text
                    "returns documentation and the type of a value or the kind of a type or class."
                ]
            , query "definition" [ DOM.text "locates the declaration in the source." ]
            , query "references" [ DOM.text "lists the places that use the declaration." ]
            , query "instances"
                [ DOM.text "lists instances of a class with "
                , inlineCode "\"search\": \"class\""
                , DOM.text " or instances whose heads mention a type with "
                , inlineCode "\"search\": \"type\""
                , DOM.text "."
                ]
            ]
        , DOM.h3 {} "Explore a module"
        , paragraph
            [ DOM.text "Pass the module name as "
            , inlineCode "{ \"module\": \"Data.Array\" }"
            , DOM.text "."
            ]
        , list
            [ query "module" [ DOM.text "lists every export with its signature and documentation." ]
            , query "dependents"
                [ DOM.text "lists modules that import this one, directly or indirectly." ]
            , query "javascript"
                [ DOM.text "returns the generated JavaScript. It fails if any module has errors." ]
            ]
        , DOM.h3 {} "Check the build"
        , list
            [ query "wait"
                [ DOM.text
                    "takes no arguments. Call it after edits to rebuild changed files before running other queries."
                ]
            , query "diagnostics"
                [ DOM.text "lists errors and warnings across the project. Pass "
                , inlineCode "module"
                , DOM.text " to check just one module."
                ]
            ]
        ]
    }
  , { id: "refactoring"
    , title: "Refactoring"
    , body:
        [ DOM.h3 {} "Add local type signatures"
        , paragraph
            [ inlineCode "refactor_let_signatures"
            , DOM.text " adds signatures to monomorphic local bindings and imports missing types. "
            , DOM.strong {} "It writes files by default."
            ]
        , list
            [ item
                [ inlineCode "module"
                , DOM.text
                    " limits the changes to one module. Omit it to include every editable module. Iris skips and reports modules with errors."
                ]
            , item
                [ inlineCode "preview"
                , DOM.text " returns a unified diff without writing files when set to "
                , inlineCode "true"
                , DOM.text "."
                ]
            ]
        , DOM.h3 {} "Preview and apply changes"
        , list
            [ item
                [ DOM.text "Preview changes to "
                , inlineCode "Main"
                , DOM.text " with "
                , inlineCode "{ \"module\": \"Main\", \"preview\": true }"
                , DOM.text "."
                ]
            , item
                [ DOM.text "Review the diff, then apply changes with "
                , inlineCode "{ \"module\": \"Main\" }"
                , DOM.text "."
                ]
            , item
                [ DOM.text "Call "
                , inlineCode "wait"
                , DOM.text " to rebuild, then "
                , inlineCode "diagnostics"
                , DOM.text " to check for errors and warnings."
                ]
            ]
        ]
    }
  ]
