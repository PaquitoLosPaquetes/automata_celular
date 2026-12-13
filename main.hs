module Main where

import System.Environment (getArgs)
import Automata (Automata(..), crearAutomata, paso, mostrarFila)

main :: IO ()
main = do
    args <- getArgs
    case args of
        [rStr, wStr, gStr] -> do
            let r = read rStr :: Int
                w = read wStr :: Int
                g = read gStr :: Int
                inicial = crearAutomata r w
                estados = take g (iterate paso inicial)
            mapM_ (putStrLn . mostrarFila . celdas) estados
        _ -> putStrLn "Uso: ./prog <regla> <ancho> <generaciones>"
