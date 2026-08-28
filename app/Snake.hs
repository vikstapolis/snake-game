module Snake where

import Snake.Common

import Snake.Draw         (drawingFunc)
import Snake.Update       (updateFunc)
import Snake.InputHandler (inputHandler)

defaultMain :: IO ()
defaultMain = do
    g <- newStdGen
    play 
        FullScreen
        white 
        20
        (initialWorld g)
        drawingFunc
        inputHandler
        updateFunc

initialWorld :: StdGen -> World
initialWorld g
    = World
        { gen       = g
        , apple     = locationToRPoint (13, 9)
        , score     = 0
        , snake     = addSegment $ addSegment [ SnakeSegment (locationToRPoint (2, 9)) R ]
        , turnTo    = Nothing
        , gameState = InProgress
        }