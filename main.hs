module Main where

import System.Environment (getArgs)
import Text.Read (readMaybe)
import Automata (Automata(..), crearAutomata, paso, mostrarFila)
import RandomInit (crearAutomataAleatorio, crearAutomataConSemilla)
import qualified StateSimulation as SS

uso :: String
uso = unlines
    [ "Uso:"
    , "  ./prog <regla> <ancho> <generaciones> [opciones]"
    , "Opciones:"
    , "  --random           Inicializa con una fila aleatoria"
    , "  --seed <semilla>   Inicializa con una fila aleatoria reproducible"
    , "  --state            Ejecuta la simulación con la mónada State"
    ]

validarParametros :: String -> String -> String -> Either String (Int, Int, Int)
validarParametros rStr wStr gStr =
    case (readMaybe rStr, readMaybe wStr, readMaybe gStr) of
        (Just r, Just w, Just g)
            | r < 0 || r > 255 -> Left "Error: la regla debe estar entre 0 y 255."
            | w <= 0           -> Left "Error: el ancho debe ser mayor que 0."
            | g <= 0           -> Left "Error: las generaciones deben ser mayores que 0."
            | otherwise        -> Right (r, w, g)
        _ -> Left "Error: regla, ancho y generaciones deben ser números enteros."

data ModoInit = Centro | Aleatorio | ConSemilla Int

data Opciones = Opciones
    { modoInit  :: ModoInit
    , usarState :: Bool
    }

parseOpciones :: [String] -> Opciones -> Either String Opciones
parseOpciones [] opts = Right opts
parseOpciones ("--state" : resto) opts =
    parseOpciones resto opts { usarState = True }
parseOpciones ("--random" : resto) opts =
    case modoInit opts of
        Centro -> parseOpciones resto opts { modoInit = Aleatorio }
        _      -> Left "Error: especifica solo un modo de inicialización (--random o --seed)."
parseOpciones ("--seed" : sStr : resto) opts =
    case (modoInit opts, readMaybe sStr) of
        (Centro, Just s)  -> parseOpciones resto opts { modoInit = ConSemilla s }
        (Centro, Nothing) -> Left "Error: la semilla debe ser un número entero."
        _                 -> Left "Error: especifica solo un modo de inicialización (--random o --seed)."
parseOpciones ["--seed"] _ =
    Left "Error: --seed requiere un número entero."
parseOpciones (flag : _) _ =
    Left ("Error: opción desconocida: " ++ flag)

inicializarAutomata :: Int -> Int -> ModoInit -> IO Automata
inicializarAutomata r w Centro         = return (crearAutomata r w)
inicializarAutomata r w Aleatorio      = crearAutomataAleatorio r w
inicializarAutomata r w (ConSemilla s) = return (crearAutomataConSemilla r w s)

simular :: Automata -> Int -> IO ()
simular inicial g = do
    let estados = take g (iterate paso inicial)
    mapM_ (putStrLn . mostrarFila . celdas) estados

main :: IO ()
main = do
    args <- getArgs
    case args of
        (rStr : wStr : gStr : flags) ->
            case (validarParametros rStr wStr gStr, parseOpciones flags (Opciones Centro False)) of
                (Left err, _) -> putStrLn err
                (_, Left err) -> putStrLn err
                (Right (r, w, g), Right opts) -> do
                    inicial <- inicializarAutomata r w (modoInit opts)
                    if usarState opts
                        then SS.simularYMostrar g inicial
                        else simular inicial g
        _ -> putStr uso