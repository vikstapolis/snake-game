module Snake.InputHandler where

import Snake.Common

inputHandler :: Event -> World -> World
inputHandler _ w@World{gameState = Ended} = w
inputHandler (EventKey (SpecialKey spk) Down _ _) w 
    = case spk of
        KeyUp    -> w { turnTo = Just U }
        KeyDown  -> w { turnTo = Just D }
        KeyLeft  -> w { turnTo = Just L }
        KeyRight -> w { turnTo = Just R }
        _        -> w
inputHandler _ w = w