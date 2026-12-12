module Website.Landing.Example.Agent where

import Effect (Effect)
import Prelude (Unit)

newtype CallId = CallId String

data Outcome = Success String | Failure String

data Event = Message String | ToolStarted CallId String | ToolFinished CallId Outcome

type Agent = { run :: String -> (Event -> Effect Unit) -> Effect Unit }

type Chat =
  { reply :: String -> Effect Unit
  , start :: CallId -> String -> Effect Unit
  , succeed :: CallId -> String -> Effect Unit
  , fail :: CallId -> String -> Effect Unit
  }
