module Automata where

import Data.Bits (testBit)

data Automata = Automata
    { celdas     :: [Bool]
    , regla      :: Int
    , generacion :: Int
    } deriving (Show)

crearAutomata :: Int -> Int -> Automata
crearAutomata r ancho = Automata
    { celdas     = if ancho <= 0
                   then []
                   else replicate mitad False ++ [True] ++ replicate (ancho - mitad - 1) False
    , regla      = r
    , generacion = 0
    }
  where
    mitad = ancho `div` 2


aplicarRegla :: Int -> (Bool, Bool, Bool) -> Bool
aplicarRegla r (izq, centro, der) = testBit r indice
  where
    indice = (if izq then 4 else 0)
           + (if centro then 2 else 0)
           + (if der then 1 else 0)


paso :: Automata -> Automata
paso (Automata [] r g) = Automata [] r (g + 1)
paso (Automata xs r g) = Automata nuevas r (g + 1)
  where
    izqs = last xs : init xs
    ders = tail xs ++ [head xs]
    vecindades = zip3 izqs xs ders
    nuevas = map (aplicarRegla r) vecindades


mostrarFila :: [Bool] -> String
mostrarFila = map (\c -> if c then '#' else ' ')