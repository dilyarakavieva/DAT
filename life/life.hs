
{-# LANGUAGE OverloadedStrings #-}

module Main where
import Life.Board
import Life.Draw

import Drawing
import Drawing.Activity
import Drawing.Vector
import Control.Monad (when)


import qualified Data.Text as T
import Data.Aeson (encode, eitherDecode)
import qualified Data.ByteString.Lazy as BL

-----------------------------------------------------
-- The game state

data GridMode = NoGrid | LivesGrid | ViewGrid

data Game = Game
    { gmBoard :: Board, 
      gmGridMode :: GridMode, 
      gmZoom :: Double, 
      gmShift :: Point,
      gmShowHelp :: Bool
    }

-----------------------------------------------------
-- Initialization

viewWidth, viewHeight :: Double
viewWidth = 60.0
viewHeight = 30.0

main =
    activityOfIO 3708 viewWidth viewHeight initial updateNew view

board0Cells =
    [(-5, 0), (-4, 0), (-3, 0), (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0), (3, 0), (4, 0)]

initial = Game
    { gmBoard = foldr (setCell True) initBoard board0Cells, 
    gmGridMode = NoGrid, 
    gmZoom = 1.0, 
    gmShift = (0.0, 0.0),
    gmShowHelp = True

    }
-----------------------------------------------------
-- Update state

data Action =
      NextStep
    | SetCell Point
    | ChangeGridMode
    | ZoomOut
    | ZoomIn
    | AddShift (Double, Double)
    | ToggleHelp
    | StartLoad
    | EndLoad Board
    | Save
    deriving (Eq, Show)


updateNew :: Action -> UpdateM Game Action () --actualitza i permet fer accions IO
updateNew NextStep =               -- Next generation
    modify $
        \game -> game{ gmBoard = nextGeneration (gmBoard game) }

updateNew (SetCell point) =  do    -- Set live/dead cells
    game <- get
    let pos = pointToPos game point
        brd = gmBoard game
    put game{ gmBoard = setCell (not $ cellIsLive pos brd) pos brd }

updateNew ChangeGridMode = do --modifica el grid
    game <- get 
    let newMode = case gmGridMode game of
            NoGrid -> LivesGrid
            LivesGrid -> ViewGrid
            ViewGrid -> NoGrid
    put game{ gmGridMode = newMode }  

updateNew (AddShift (x,y)) = do --modifica la posición del rectangulo
    game <- get
    let newShift =  (x,y) ^+^ (gmShift game) 
    put game{ gmShift = newShift }    

updateNew ZoomIn = do --aumenta zoom
    game <- get
    when (gmZoom game < 2.0) $ 
        put game{ gmZoom = gmZoom game * 2.0 }
          
updateNew ZoomOut = do --disminuye zoom
    game <- get
    put game{ gmZoom = gmZoom game / 2.0 }

updateNew ToggleHelp = modify $ --índex de ayuda
                        \game -> game{ gmShowHelp = not $ gmShowHelp game }

updateNew StartLoad = deferSub $ \sink -> do 
    content <- BL.readFile "board.json"          
    case (eitherDecode content) of 
        Right board -> sink (EndLoad board) 
        Left _ -> pure () 

updateNew (EndLoad board) = do --actualiza el estado del board con el board leído
    game <- get
    put game{ gmBoard = board } 

updateNew Save = do --guarda el estado del board en un json
    game <- get
    let board = gmBoard game
    deferIO_ $ BL.writeFile "board.json" (encode board)


pointToPos :: Game -> Point -> Pos
pointToPos game p = 
    let (gx , gy) = (1.0 / gmZoom game ) *^ p ^-^ gmShift game
    in (round gx , round gy)

-----------------------------------------------------

view :: Game -> View Action
view game =
    drawingView
        [ onKeyDown' keyMap
        , onMouseDown SetCell
        ]
        $ draw game

keyMap :: T.Text -> Maybe Action
keyMap "N" = Just NextStep
keyMap "G" = Just ChangeGridMode
keyMap "ARROWUP" = Just $ AddShift (0, -1)
keyMap "ARROWDOWN" = Just $ AddShift (0, 1)
keyMap "ARROWRIGHT" = Just $ AddShift (-1, 0)
keyMap "ARROWLEFT" = Just $ AddShift (1, 0) 
keyMap "I" = Just ZoomIn
keyMap "O" = Just ZoomOut
keyMap "H" = Just ToggleHelp
keyMap "L" = Just StartLoad
keyMap "S" = Just Save
keyMap _   = Nothing


-- funciones adiccionales para 1.6


-----------------------------------------------------


-- 1.3
-- draw game = 
--     drawBoard (gmBoard game) <> drawGridByMode game
--   where
--     drawGridByMode g = case gmGridMode g of
--         NoGrid    -> blank
--         LivesGrid -> drawGrid (minLiveCell board) (maxLiveCell board)
--         ViewGrid  -> drawGrid (round (-viewWidth/2), round (-viewHeight/2)) 
--                               (round (viewWidth/2),  round (viewHeight/2))
--       where board = gmBoard g 

-- 1.4
-- draw game =
--     let (dx, dy) = gmShift game
--         zoom = gmZoom game
--     in 
--         scaled zoom zoom $
--         translated dx dy $
--             drawBoard (gmBoard game) <> drawGridByMode game
--   where
--     drawGridByMode g = case gmGridMode g of
--         NoGrid    -> blank
--         LivesGrid -> drawGrid (minLiveCell board) (maxLiveCell board)
--         ViewGrid  -> drawGrid (round (-viewWidth/2), round (-viewHeight/2)) 
--                               (round (viewWidth/2),  round (viewHeight/2))
--       where 
--         board = gmBoard g

-- 1.5 
draw game = (dilated (gmZoom game) $ 
                translated (5.0 * fst (gmShift game)) (5.0 * snd (gmShift game)) $
                    case gmGridMode game of 
                        NoGrid -> drawBoard (gmBoard game)
                        LivesGrid -> drawBoard (gmBoard game) <> drawGrid (minLiveCell (gmBoard game)) (maxLiveCell (gmBoard game))
                        ViewGrid -> drawBoard (gmBoard game) <> drawGrid (round (-viewWidth / gmZoom game),round (-viewHeight / gmZoom game)) (round (viewWidth / gmZoom game),round (viewHeight / gmZoom game)))
            <> if (gmShowHelp game == True) then helpDraw else (colored blue $ (translated (-29.0) (14.0) $ atext startAnchor "H - Help toggle"))

helpDraw :: Drawing
helpDraw = colored blue $
                (translated (-29.0) (14.0) $ atext startAnchor "H - Help toggle") <>
                (translated (-29.0) (13.0) $ atext startAnchor "N - Next Step") <>
                (translated (-29.0) (12.0) $ atext startAnchor "G - Change grid mode") <>
                (translated (-29.0) (11.0) $ atext startAnchor "O - Zoom out") <>
                (translated (-29.0) (10.0) $ atext startAnchor "I - Zoom in") <>
                (translated (-29.0) (9.0) $ atext startAnchor "ARROWUP - Shift down") <>
                (translated (-29.0) (8.0) $ atext startAnchor "ARROWDOWN - Shift up") <>
                (translated (-29.0) (7.0) $ atext startAnchor "ARROWRIGHT - Shift left") <>
                (translated (-29.0) (6.0) $ atext startAnchor "ARROWLEFT - Shift right") <>
                (translated (-29.0) (5.0) $ atext startAnchor "Use the mouse to set live/dead cells")

