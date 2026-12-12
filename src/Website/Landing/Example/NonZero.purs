module Website.Landing.Example.NonZero (NonZero, nonZero, divide) where

import Prelude

import Data.Maybe (Maybe(..))

newtype NonZero = NonZero Int

nonZero :: Int -> Maybe NonZero
nonZero 0 = Nothing
nonZero n = Just (NonZero n)

divide :: Int -> NonZero -> Int
divide n (NonZero d) = n / d
