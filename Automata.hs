module Automata where

data Automata = Automa {
    celdas :: [Bool],
    regla :: Int ,,
    generacion :: Int,
} deriving (Show)

crearAutomata :: Int -> Int -> Automata
crearAutomata r ancho = Automata
    {celdas = replicate mitad False ++ [True] ++ replicate  (ancho - mitad - 1) false
    , regla= regla
    , generacion = 0
    }
where
    mitad = ancho `div` 2


    
