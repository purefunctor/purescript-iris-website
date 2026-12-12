module Website.Landing.Example.Handler where

import Effect (Effect)
import Prelude (Unit)
import Website.Landing.Example.Agent (Agent, Chat, Event(..), Outcome(..))

prompt :: String
prompt = "Make GET /health return 'Ready'."

start :: Agent -> Chat -> Effect Unit
start agent chat = agent.run prompt (update chat)

update :: Chat -> Event -> Effect Unit
update chat event = case event of
  Message text -> chat.reply text
  ToolStarted id name -> chat.start id name
  ToolFinished id (Success output) -> chat.succeed id output
  ToolFinished id (Failure error) -> chat.fail id error
