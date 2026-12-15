module Website.Documentation.Installation (component) where

import Prelude

import Data.Maybe (Maybe(..))
import Effect.Unsafe (unsafePerformEffect)
import React.Basic (ReactComponent)
import React.Basic.Hooks as Hooks
import Website.Components.CodeBlock as CodeBlock
import Website.Components.Documentation as Documentation
import Website.Components.Installation as Installation
import Website.Components.Terminal as Terminal
import Website.Documentation.Prose (inlineCode, item, link, list, paragraph)
import Yoga.React.DOM as DOM

component :: ReactComponent {}
component = unsafePerformEffect $ Hooks.reactComponent "Installation" \_ ->
  pure $ Documentation.documentation
    { page: Documentation.Installation
    , intro:
        [ paragraph
            [ DOM.text
                "The official installer is the easiest way to install Iris on macOS, Linux, and Windows. This page covers how to choose a version or installation directory, verify releases, and keep Iris up to date."
            ]
        ]
    , sections
    }

sections :: Array Documentation.Section
sections =
  [ { id: "install-the-latest-release"
    , title: "Install Iris"
    , body:
        [ paragraph
            [ DOM.text
                "Iris is available for Linux on x86-64 and ARM64, macOS on Intel and Apple silicon, and 64-bit Windows. The install scripts download the latest stable release. The "
            , link "#install-with-nix" "Nix flake"
            , DOM.text " installs Iris from the "
            , inlineCode "main"
            , DOM.text " branch in your Nix profile."
            ]
        , Installation.installation
        , paragraph
            [ DOM.text "The installer downloads Iris from GitHub and places the "
            , inlineCode "iris"
            , DOM.text " executable in "
            , inlineCode "~/.local/bin"
            , DOM.text " on macOS and Linux, or in "
            , inlineCode "%LOCALAPPDATA%\\Iris\\bin"
            , DOM.text " on Windows. The installer does not modify your PATH."
            ]
        ]
    }
  , { id: "installer-options"
    , title: "Choose a release or directory"
    , body:
        [ paragraph
            [ DOM.text "You can configure the installer with the following environment variables:" ]
        , list
            [ item
                [ inlineCode "IRIS_VERSION"
                , DOM.text
                    " selects a release by its tag. The installer selects the latest stable release otherwise."
                ]
            , item [ inlineCode "IRIS_INSTALL_DIR", DOM.text " sets the installation directory." ]
            , item
                [ inlineCode "IRIS_SKIP_ATTESTATION"
                , DOM.text " disables release verification when set to "
                , inlineCode "1"
                , DOM.text ". See "
                , link "#verify-releases" "Verify releases"
                , DOM.text "."
                ]
            ]
        , paragraph [ DOM.text "On macOS and Linux:" ]
        , CodeBlock.codeBlock
            { code:
                "export IRIS_VERSION=v0.2.0\ncurl -fsSL https://iris-lang.com/install.sh | sh\n# optional: unset IRIS_VERSION"
            , filename: "Shell"
            , highlight: []
            , language: CodeBlock.Shell
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , paragraph [ DOM.text "On Windows PowerShell:" ]
        , CodeBlock.codeBlock
            { code: "$env:IRIS_VERSION = \"v0.2.0\"\nirm https://iris-lang.com/install.ps1 | iex"
            , filename: "PowerShell"
            , highlight: []
            , language: CodeBlock.Shell
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        ]
    }
  , { id: "verify-releases"
    , title: "Verify releases"
    , body:
        [ paragraph
            [ DOM.text
                "Iris releases are built with GitHub Actions. GitHub signs a record of the repository and workflow that built each release archive; this is called a build provenance attestation. The installer verifies this record before installation to confirm that the download came from the Iris repository and was not modified."
            ]
        , paragraph
            [ DOM.text "Verification requires the "
            , link "https://cli.github.com/" "GitHub CLI"
            , DOM.text " ("
            , inlineCode "gh"
            , DOM.text ") with the "
            , inlineCode "gh attestation"
            , DOM.text ". Without "
            , inlineCode "gh"
            , DOM.text
                ", the installer warns you and continues without verification. If verification fails, the installer stops. If "
            , inlineCode "gh"
            , DOM.text " cannot access the attestations, use "
            , inlineCode "IRIS_SKIP_ATTESTATION=1"
            , DOM.text " or "
            , inlineCode "$env:IRIS_SKIP_ATTESTATION = \"1\""
            , DOM.text " in PowerShell to skip verification."
            ]
        ]
    }
  , { id: "install-with-nix"
    , title: "Install with Nix"
    , body:
        [ paragraph
            [ DOM.text
                "The Iris flake supports Linux and macOS on x86-64 and ARM64. To try the latest revision of "
            , inlineCode "main"
            , DOM.text " without installing Iris, run:"
            ]
        , Terminal.terminal
            [ { command: "nix run github:purefunctor/purescript-iris -- --version", output: "" } ]
        , paragraph
            [ DOM.text
                "If you trust the Iris flake, accept the Cachix URL and public key below at the prompts or pass "
            , inlineCode "--accept-flake-config"
            , DOM.text
                " when running the flake directly. Nix downloads Iris when the cache has a matching store path. Otherwise, it builds Iris from source."
            ]
        , paragraph
            [ DOM.text "CI builds Iris for Cachix on "
            , inlineCode "x86_64-linux"
            , DOM.text " and "
            , inlineCode "aarch64-darwin"
            , DOM.text " for pushes to "
            , inlineCode "main"
            , DOM.text " and for releases."
            ]
        , paragraph [ DOM.text "To install Iris in your Nix profile, run:" ]
        , Terminal.terminal
            [ { command: "nix profile install github:purefunctor/purescript-iris", output: "" } ]
        , paragraph
            [ DOM.text "To pin a release, append its tag to the URL, as in "
            , inlineCode "github:purefunctor/purescript-iris/v0.2.0"
            , DOM.text ". The "
            , inlineCode "v0.2.0"
            , DOM.text " flake predates the cache settings, so it won’t prompt you to trust Cachix."
            ]
        , paragraph
            [ DOM.text "When Iris is an input to another flake, Nix ignores the input’s "
            , inlineCode "nixConfig"
            , DOM.text ". On NixOS, add these settings to your system configuration and run "
            , inlineCode "sudo nixos-rebuild switch"
            , DOM.text " to trust the cache system-wide:"
            ]
        , CodeBlock.codeBlock
            { code:
                "{\n  nix.settings = {\n    extra-substituters = [ \"https://purescript-iris.cachix.org\" ];\n    extra-trusted-public-keys = [\n      \"purescript-iris.cachix.org-1:ncKYJ/ktZcmgsvkCjlnNBZgMH5oivq1t5yEbtSZXt+U=\"\n    ];\n  };\n}"
            , filename: "configuration.nix"
            , highlight: []
            , language: CodeBlock.Nix
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , paragraph
            [ DOM.text "The first rebuild uses the old "
            , inlineCode "nix.conf"
            , DOM.text
                " until NixOS activates the new configuration. To avoid compiling Iris during that rebuild, activate the cache settings before adding Iris."
            ]
        , paragraph
            [ DOM.text "To use Iris in another flake, add it as an input and use "
            , inlineCode "iris.packages.${system}.default"
            , DOM.text ", which is also available as "
            , inlineCode "iris.packages.${system}.iris"
            , DOM.text ". The flake does not provide an overlay."
            ]
        , CodeBlock.codeBlock
            { code:
                "{\n  inputs = {\n    nixpkgs.url = \"github:NixOS/nixpkgs/nixpkgs-unstable\";\n    iris.url = \"github:purefunctor/purescript-iris\";\n  };\n\n  outputs = { nixpkgs, iris, ... }:\n    let\n      system = \"x86_64-linux\";\n      pkgs = nixpkgs.legacyPackages.${system};\n    in\n    {\n      devShells.${system}.default = pkgs.mkShell {\n        packages = [ iris.packages.${system}.default ];\n      };\n    };\n}"
            , filename: "flake.nix"
            , highlight: [ 4, 14 ]
            , language: CodeBlock.Nix
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , paragraph
            [ DOM.text "Keep the "
            , inlineCode "nixpkgs"
            , DOM.text " revision pinned by Iris. Setting "
            , inlineCode "iris.inputs.nixpkgs.follows = \"nixpkgs\";"
            , DOM.text
                " can change the store path and force a local build even when the cache has that Iris revision."
            ]
        , paragraph
            [ DOM.text "Removing "
            , inlineCode "follows"
            , DOM.text " can leave a different revision in "
            , inlineCode "flake.lock"
            , DOM.text
                ". From your flake’s root, compare the Iris package paths for your system at the same Iris revision:"
            ]
        , CodeBlock.codeBlock
            { code:
                "nix eval --impure --json --expr '\n  let\n    iris = (builtins.getFlake (toString ./.)).inputs.iris;\n    upstream = builtins.getFlake \"github:purefunctor/purescript-iris/${iris.rev}\";\n    path = flake: flake.packages.${builtins.currentSystem}.default.outPath;\n  in { project = path iris; upstream = path upstream; }'"
            , filename: "Shell"
            , highlight: []
            , language: CodeBlock.Shell
            , lineNumbers: false
            , note: Nothing
            , surface: CodeBlock.Flat
            }
        , paragraph
            [ DOM.text
                "If the paths differ, pin the Iris URL to the tag or revision you want to keep. Run "
            , inlineCode "nix flake update iris"
            , DOM.text " to refresh Iris and its nested inputs, then compare again. Running "
            , inlineCode "nix flake lock"
            , DOM.text " alone can select a newer nixpkgs than Iris uses."
            ]
        , paragraph
            [ DOM.text "Unlike "
            , link "#canary-builds" "canary builds"
            , DOM.text ", Nix builds from "
            , inlineCode "main"
            , DOM.text " report the package version without a "
            , inlineCode "-dev.<revision>"
            , DOM.text " suffix."
            ]
        , paragraph
            [ DOM.text "The package contains only "
            , inlineCode "iris"
            , DOM.text ". Commands such as "
            , inlineCode "iris build"
            , DOM.text ", "
            , inlineCode "iris run"
            , DOM.text ", and "
            , inlineCode "iris test"
            , DOM.text " also need "
            , link "/docs/getting-started/#before-you-begin" "Spago and Node.js"
            , DOM.text ", which you install separately. When Spago comes from Nix, set "
            , inlineCode "IRIS_SPAGO"
            , DOM.text " to the path of the "
            , inlineCode "spago"
            , DOM.text " executable, because Iris prefers "
            , inlineCode "node_modules/.bin/spago"
            , DOM.text " in the workspace root over Spago on your PATH."
            ]
        , paragraph
            [ DOM.text "Iris from the flake cannot update itself. "
            , inlineCode "iris self update"
            , DOM.text " and "
            , inlineCode "iris self update --check"
            , DOM.text " exit with status 1:"
            ]
        , Terminal.terminal
            [ { command: "iris self update"
              , output: "this Iris was packaged by Nix; update it with Nix"
              }
            ]
        , paragraph
            [ DOM.text "Update a profile installation with "
            , inlineCode "nix profile upgrade purescript-iris"
            , DOM.text ", or a flake input with "
            , inlineCode "nix flake update iris"
            , DOM.text "."
            ]
        ]
    }
  , { id: "update-iris"
    , title: "Update Iris"
    , body:
        [ paragraph
            [ DOM.text "If you installed Iris with a tool such as Cargo, mise, or the "
            , link "#install-with-nix" "Nix flake"
            , DOM.text ", use that tool to update it. Otherwise, run:"
            ]
        , Terminal.terminal [ { command: "iris self update", output: "" } ]
        , paragraph
            [ DOM.text "The command replaces the running "
            , inlineCode "iris"
            , DOM.text
                " executable with the latest release on its channel. If you have a stable release, this gives you the latest stable release. A "
            , link "#canary-builds" "canary build"
            , DOM.text ", whose version ends in "
            , inlineCode "-dev.<revision>"
            , DOM.text ", updates to the latest canary build."
            ]
        , paragraph
            [ DOM.text "Builds that set "
            , inlineCode "IRIS_PACKAGE_MANAGER"
            , DOM.text ", including the "
            , link "#install-with-nix" "Nix flake"
            , DOM.text ", refuse to run "
            , inlineCode "iris self update"
            , DOM.text " and name the tool to update with. See "
            , link "#packaging" "Packaging Iris"
            , DOM.text "."
            ]
        , paragraph
            [ DOM.text "To see the available options, including how to choose a release, run:" ]
        , Terminal.terminal [ { command: "iris self update --help", output: "" } ]
        , paragraph
            [ link "https://github.com/purefunctor/purescript-iris/releases/tag/v0.2.0" "Iris 0.2.0"
            , DOM.text " changes the order of the type arguments in "
            , inlineCode "iris-effect"
            , DOM.text ". The services row now comes first: "
            , inlineCode "Eff services error value"
            , DOM.text
                ". Swap the first two arguments in signatures, type aliases, and instance heads. For example, change "
            , inlineCode "Eff String () Unit"
            , DOM.text " to "
            , inlineCode "Eff () String Unit"
            , DOM.text ". A single argument now fixes the services row instead of the error type."
            ]
        ]
    }
  , { id: "canary-builds"
    , title: "Canary builds"
    , body:
        [ paragraph
            [ DOM.text
                "You can use canary builds to try changes before they are released. Every successful build of the "
            , inlineCode "main"
            , DOM.text " branch is published on GitHub as a prerelease, tagged "
            , inlineCode "v<version>-dev.<revision>"
            , DOM.text "."
            ]
        , paragraph
            [ DOM.text "To install a canary build, find the newest prerelease on the "
            , link "https://github.com/purefunctor/purescript-iris/releases" "releases page"
            , DOM.text " and pass its tag in "
            , inlineCode "IRIS_VERSION"
            , DOM.text ". The install scripts do not select canary builds automatically. Without "
            , inlineCode "IRIS_VERSION"
            , DOM.text ", they install the latest stable release."
            ]
        , paragraph
            [ inlineCode "iris self update --canary"
            , DOM.text " switches to the latest canary build, and "
            , inlineCode "iris self update --stable"
            , DOM.text " switches back to stable releases. See "
            , link "#update-iris" "Update Iris"
            , DOM.text "."
            ]
        ]
    }
  , { id: "packaging"
    , title: "Packaging Iris"
    , body:
        [ paragraph
            [ DOM.text "When building Iris with Cargo, set "
            , inlineCode "IRIS_BUILD_REVISION"
            , DOM.text
                " to include a Git revision in the version reported by the CLI and language server. The revision must be 7 to 64 hexadecimal characters."
            ]
        , paragraph
            [ DOM.text "For example, a 0.2.0 build with the revision "
            , inlineCode "4a09a7e6a36f"
            , DOM.text " reports:"
            ]
        , Terminal.terminal [ { command: "iris --version", output: "iris 0.2.0-dev.4a09a7e6a36f" } ]
        , paragraph
            [ DOM.text "Builds without the variable report only the package version, such as "
            , inlineCode "iris 0.2.0"
            , DOM.text "."
            ]
        , paragraph
            [ DOM.text "If users cannot overwrite the executable that your package installs, set "
            , inlineCode "IRIS_PACKAGE_MANAGER"
            , DOM.text " to the name of your package manager. Iris reads it at compile time, and "
            , inlineCode "iris self update"
            , DOM.text
                " then refuses to run and names the tool to update with. For example, a build with "
            , inlineCode "IRIS_PACKAGE_MANAGER=Homebrew"
            , DOM.text " reports:"
            ]
        , Terminal.terminal
            [ { command: "iris self update"
              , output: "this Iris was packaged by Homebrew; update it with Homebrew"
              }
            ]
        , paragraph
            [ DOM.text "The "
            , link "#install-with-nix" "Nix flake"
            , DOM.text " sets it to "
            , inlineCode "Nix"
            , DOM.text "."
            ]
        ]
    }
  ]
