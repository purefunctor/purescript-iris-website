module Website.Landing.Replay (Entry(..), events, finish) where

import Prelude

import Data.Maybe (Maybe(..))
import Website.Landing.Example.Agent (CallId(..), Event(..), Outcome(..))

data Entry = Reply String | Tool CallId String (Maybe Outcome)

finish :: CallId -> Outcome -> Entry -> Entry
finish (CallId id) result (Tool (CallId other) name Nothing)
  | id == other = Tool (CallId id) name (Just result)
finish _ _ entry = entry

events :: Array Event
events =
  [ Message "I’ll find the handler and check its return type."
  , ToolStarted definition "Find route"
  , ToolStarted signature "Check the type of route"
  , ToolFinished signature
      ( Success
          "$ iris watch query signature Website.Landing.Example.Route.route\nroute :: Request -> Response"
      )
  , ToolFinished definition
      ( Success
          "$ iris watch query definition Website.Landing.Example.Route.route\nsrc/Website/Landing/Example/Route.purs:6:1"
      )
  , ToolStarted edit "Edit Route.purs"
  , ToolFinished edit (Success "− body: \"OK\"\n+ body: \"Ready\"")
  , Message "I changed the response body and kept the 200 status. I’ll run the tests."
  , ToolStarted tests "Run tests"
  , ToolFinished tests
      ( Failure
          "$ iris build && node --test route.test.mjs\n✖ GET /health\n  'Ready' !== 'OK'\n✔ Unknown route"
      )
  , Message "The test still expects “OK”. I’ll update it to match the new response."
  , ToolStarted fix "Edit route.test.mjs"
  , ToolFinished fix
      (Success "− assert.equal(response.body, 'OK');\n+ assert.equal(response.body, 'Ready');")
  , ToolStarted retry "Run tests"
  , ToolFinished retry (Success "$ node --test route.test.mjs\n✔ GET /health\n✔ Unknown route")
  , Message "GET /health now returns “Ready”. Both tests pass."
  ]
  where
  definition = CallId "definition"
  signature = CallId "signature"
  edit = CallId "edit"
  tests = CallId "tests"
  fix = CallId "fix"
  retry = CallId "retry"
