module Website.Landing.Example.Health where

import Prelude

import Effect (Effect)
import Effect.Exception (throw)
import Website.Landing.Example.Route (Response)

checkHealth :: Response -> Effect Unit
checkHealth response = do
  expect 200 response.status
  expect "OK" response.body

expect :: forall a. Eq a => Show a => a -> a -> Effect Unit
expect expected actual = unless (actual == expected) do
  throw ("Expected " <> show expected <> ", got " <> show actual)
