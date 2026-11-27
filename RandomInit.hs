--pts extra
module RandomInit
  ( inicialAleatoria
  ) where

import System.Random (newStdGen, randoms)
import Automata (Automata(..))

-- Punto Extra 1: Genera un autómata en la generación 0 con celdas aleatorias
inicialAleatoria :: Int -> Int -> IO Automata
inicialAleatoria r ancho = do
  gen <- newStdGen
  let celdasRandom = take ancho (randoms gen :: [Bool])
  return Automata
    { celdas     = celdasRandom
    , regla      = r
    , generacion = 0
    }