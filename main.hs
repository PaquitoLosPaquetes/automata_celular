module Main where

import System.Environment (getArgs)
import Automata (Automata, inicialCentro, paso, dibujar)
import StateSimulation (simularState)
import RandomInit (inicialAleatoria)

-- Alternativa pura clásica (basada en iterate, vista en clases):
simularPuro :: Int -> Automata -> IO ()
simularPuro gens autoInicial =
  mapM_ (putStrLn . dibujar) (take gens (iterate paso autoInicial))

main :: IO ()
main = do
  args <- getArgs
  case args of
    -- Ejecución estándar obligatoria: ./prog <regla> <ancho> <generaciones>
    [reglaStr, anchoStr, gensStr] -> do
      let r     = read reglaStr :: Int
          ancho = read anchoStr :: Int
          gens  = read gensStr  :: Int
          auto0 = inicialCentro r ancho
      simularState gens auto0

    -- Ejecución con punto extra aleatorio: ./prog <regla> <ancho> <generaciones> --random
    [reglaStr, anchoStr, gensStr, "--random"] -> do
      let r     = read reglaStr :: Int
          ancho = read anchoStr :: Int
          gens  = read gensStr  :: Int
      auto0 <- inicialAleatoria r ancho
      simularState gens auto0

    _ -> putStrLn "Uso: ./prog <regla> <ancho> <generaciones> [--random]"