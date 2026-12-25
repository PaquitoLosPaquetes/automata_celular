module StateSimulation
    ( paso
    , avanzar
    , simularYMostrar
    ) where

import Automata (Automata(..), aplicarRegla, mostrarFila)
import Control.Monad (replicateM_)
import Control.Monad.IO.Class (liftIO)
import Control.Monad.State.Lazy (State, evalStateT, get, gets, put, runState, state)

-- Avanza el autómata una generación usando la mónada State
paso :: State Automata ()
paso = do
    Automata xs r g <- get
    let nuevas = case xs of
            [] -> []
            _  ->
                let izqs       = last xs : init xs
                    ders       = tail xs ++ [head xs]
                    vecindades = zip3 izqs xs ders
                in map (aplicarRegla r) vecindades
    put (Automata nuevas r (g + 1))

-- Avanza exactamente n generaciones
avanzar :: Int -> State Automata ()
avanzar n = replicateM_ n paso

-- Imprime g generaciones (0 .. g-1) sin pasar el estado manualmente
simularYMostrar :: Int -> Automata -> IO ()
simularYMostrar g = evalStateT $ replicateM_ g $ do
    fila <- gets celdas
    liftIO (putStrLn (mostrarFila fila))
    state (runState paso)