{-# LANGUAGE MultiWayIf #-}

module Snake.Update where

import Snake.Common

import Data.Tuple.Extra (both, first3)

updateFunc :: Float -> World -> World
updateFunc dt w@World{gameState = Ended} = w
updateFunc dt w = let (newSnake, mDir, snkHead) = move (snake w) (turnTo w)
                  in if | any (overlaps snkHead) 
                              (init newSnake)
                          || outOfBoard snkHead     -> w{gameState = Ended}
                        | segPos snkHead /= apple w -> w { snake = newSnake, turnTo = mDir }
                        | otherwise                 -> let (apple', gen') = randomLoc (gen w)
                                                       in w { snake  = addSegment newSnake
                                                            , turnTo = mDir 
                                                            , apple  = locationToRPoint apple' 
                                                            , gen    = gen'
                                                            , score  = score w + 1
                                                            }
    where
        move :: Snake -> Maybe Direction -> (Snake, Maybe Direction, SnakeSegment)
        move []  mDir = error "Empty snake"
        move [x] mDir = case mDir of
          Nothing -> let x' = moveSeg x
                     in ([x'], Nothing, x')
          Just di -> if atCenterOfCell x
                        then let x' = moveSeg (x{ segDir = di})
                             in ([x'], Nothing, x')
                        else let x' = moveSeg x
                             in ([x'], Just di, x')
        move (x:y:xs) mDir
            | segDir x == segDir y ||
              not (atCenterOfCell x) = appendFirst (moveSeg x)
            | otherwise              = appendFirst (moveSeg (x { segDir = segDir y }))
            where
                appendFirst x = first3 (x:) (move (y:xs) mDir)

        atCenterOfCell :: SnakeSegment -> Bool
        atCenterOfCell SnakeSegment{segPos = pos} = let
                          scaledPos = scaleRPointToLocation pos
                          approxPos = both fromIntegral
                                          (pointToApprxLocation pos)
                         in scaledPos == approxPos

        moveSeg :: SnakeSegment -> SnakeSegment
        moveSeg (SnakeSegment (x, y) d)
            = let newPos = case d of
                    U -> (x, y + dist)
                    D -> (x, y - dist)
                    L -> (x - dist, y)
                    R -> (x + dist, y)
              in  SnakeSegment newPos d
            where
                dist = globalCellSizeR / 4

        overlaps :: SnakeSegment -> SnakeSegment -> Bool
        overlaps (SnakeSegment p1 _) (SnakeSegment p2 _) 
            = distanceR p1 p2 < globalCellSizeF / 2

        outOfBoard :: SnakeSegment -> Bool
        outOfBoard s = let r     = globalCellSizeR / 2
                           (x,y) = scaleRPointToLocation $ both (+r) (segPos s)
                       in x < 0 || y < 0 || x >= globalBoardSizeR || y >= globalBoardSizeR 