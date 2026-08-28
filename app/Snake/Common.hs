module Snake.Common (
    module Snake.Common,

    module Graphics.Gloss,
    module Graphics.Gloss.Interface.IO.Game,

    module System.Random
) where

import Graphics.Gloss
import Graphics.Gloss.Interface.IO.Game

import Data.Tuple.Extra ( both ) 
import System.Random ( Random(randomR), StdGen, newStdGen )


type Location = (Int, Int)
type RPoint   = (Rational, Rational)

data Direction = U | D | L | R
    deriving (Show, Eq)

data SnakeSegment = SnakeSegment
    { segPos :: RPoint
    , segDir :: Direction
    }
    deriving (Show, Eq)

type Snake = [SnakeSegment]

data GameState = InProgress | Ended

data World = World
    { score       :: Int             -- Current Score
    , apple       :: RPoint
    , gen         :: StdGen
    , gameState   :: GameState
    , snake       :: Snake           -- Snake
    , turnTo      :: Maybe Direction -- Direction to turn in when snake reaches next block
    }

rat2Float :: Rational -> Float
rat2Float = fromRational

ratP2FloatP :: RPoint -> Point
ratP2FloatP = both fromRational

-- The board is 17 by 17 cells
globalBoardSizeI :: Int
globalBoardSizeI = 17

globalBoardSizeR :: Rational
globalBoardSizeR = fromIntegral globalBoardSizeI

globalBoardSizeF :: Float
globalBoardSizeF = fromIntegral globalBoardSizeI

-- Each cell is of size 50
globalCellSizeR  :: Rational
globalCellSizeR  = 40

globalCellSizeF :: Float
globalCellSizeF  = fromRational globalCellSizeR

globalBoardPic  :: Picture
globalBoardPic 
    = pictures . concat $
        [[line [(x, n), (x, -n)], line [(n, x), (-n, x)]]
        | x' <- [-n', d' - n' .. n'], let x = fromRational x', let n = fromRational n']
    where
        d' = globalCellSizeR
        n' = globalBoardSizeR / 2 * d'

locationToRPoint :: Location -> RPoint
locationToRPoint (x, y) = let offset = globalBoardSizeR / 2.0 - 0.5
                          in ( (fromIntegral x - offset) * globalCellSizeR
                             , (fromIntegral y - offset) * globalCellSizeR)

locationToPoint :: Location -> Point
locationToPoint = both fromRational . locationToRPoint

scaleRPointToLocation :: RPoint -> RPoint
scaleRPointToLocation (x, y) = let offset = globalBoardSizeR / 2.0 - 0.5
                              in ( x / globalCellSizeR + offset
                                 , y / globalCellSizeR + offset)

pointToApprxLocation :: RPoint -> Location
pointToApprxLocation = both round . scaleRPointToLocation

distanceR :: RPoint -> RPoint -> Float
distanceR (x1, y1) (x2, y2) = sqrt . fromRational $ (y2 - y1)^2 + (x2 - x1)^2

randomLoc :: StdGen -> (Location, StdGen)
randomLoc g0 = let (x, g1) = randomR (0, globalBoardSizeI - 1) g0
                   (y, g2) = randomR (0, globalBoardSizeI - 1) g1
               in ((x, y), g2)

addSegment :: Snake -> Snake
addSegment [] = error "Empty snake"
addSegment snk@(SnakeSegment (x,y) dir : _) 
    = go $ case dir of
        U -> (0, -globalCellSizeR)
        D -> (0,  globalCellSizeR)
        L -> (globalCellSizeR , 0)
        R -> (-globalCellSizeR, 0)
    where
        go :: (Rational, Rational) -> Snake
        go (dx, dy) = SnakeSegment (dx + x, dy + y) dir : snk
