module Snake.Draw where

import Snake.Common

drawingFunc :: World -> Picture
drawingFunc w
    = Pictures [scorePic, globalBoardPic, snakePic, applePic]
    where
        snakePic = pictures (map drawSeg (snake w))
            where
                drawSeg (SnakeSegment (x, y) _)
                    = translate (rat2Float x) (rat2Float y)
                        (color blue (circleSolid (globalCellSizeF / 2)))

        scorePic = translate 
                    (-5 * globalCellSizeF) 
                    ((globalBoardSizeF + 1) * globalCellSizeF / 2) 
                    (text ("Score:" ++ show (score w)))

        applePic = uncurry translate
                    (ratP2FloatP (apple w)) 
                    (color red (circleSolid (globalCellSizeF / 2)))