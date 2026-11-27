--pts extra
module StateSimulation
  ( paso
  , avanzarN
  , simularState
  ) where

import Control.Monad.State
import Automata (Automata(..), dibujar)
import qualified Automata as A (paso)

-- Punto Extra 5: Función de transición en la mónada State
paso :: State Automata ()
paso = modify A.paso

-- Avanza n generaciones acumulando las transiciones en la mónada State
avanzarN :: Int -> State Automata ()
avanzarN n = replicateM_ n paso

-- Obtiene la representación en texto de la generación n-ésima usando gets
dibujarGeneracion :: Int -> State Automata String
dibujarGeneracion n = do
  avanzarN n
  gets dibujar

-- Ejecuta e imprime la simulación completa con forM_ sin pasar el estado a mano
simularState :: Int -> Automata -> IO ()
simularState gens autoInicial =
  forM_ [0 .. gens - 1] $ \i ->
    putStrLn (evalState (dibujarGeneracion i) autoInicial)