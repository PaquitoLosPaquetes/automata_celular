module RandomInit
    ( filaAleatoria
    , crearAutomataConSemilla
    , crearAutomataAleatorio
    ) where

import Automata (Automata(..))
import System.Random (StdGen, mkStdGen, newStdGen, randoms)

filaAleatoria :: Int -> StdGen -> [Bool]
filaAleatoria ancho gen
    | ancho <= 0 = []
    | otherwise  = take ancho (randoms gen)

crearAutomataConSemilla :: Int -> Int -> Int -> Automata
crearAutomataConSemilla r ancho semilla = Automata
    { celdas     = filaAleatoria ancho (mkStdGen semilla)
    , regla      = r
    , generacion = 0
    }

crearAutomataAleatorio :: Int -> Int -> IO Automata
crearAutomataAleatorio r ancho = do
    gen <- newStdGen
    return Automata
        { celdas     = filaAleatoria ancho gen
        , regla      = r
        , generacion = 0
        }