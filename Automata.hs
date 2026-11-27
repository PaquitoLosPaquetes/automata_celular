module Automata
  ( Automata(..)
  , inicialCentro
  , aplicarRegla
  , paso
  , dibujar
  ) where

-- Requisito 1: Modelado del autómata como un registro (Record Syntax)
data Automata = Automata
  { celdas     :: [Bool]
  , regla      :: Int
  , generacion :: Int
  } deriving (Show, Eq)

-- Condición inicial obligatoria: una sola célula viva al centro
inicialCentro :: Int -> Int -> Automata
inicialCentro r ancho = Automata
  { celdas     = replicate izq False ++ [True] ++ replicate der False
  , regla      = r
  , generacion = 0
  }
  where
    izq = ancho `div` 2
    der = max 0 (ancho - izq - 1)

-- Requisito 2: Reglas elementales de Wolfram (0 a 255)
-- Convierte la vecindad (izq, centro, der) en un índice de 0 a 7
-- y extrae el bit correspondiente del número de regla.
aplicarRegla :: Int -> Bool -> Bool -> Bool -> Bool
aplicarRegla r izq cen der = (r `div` (2 ^ indice)) `mod` 2 == 1
  where
    b True  = 1
    b False = 0
    indice  = 4 * b izq + 2 * b cen + b der

-- Requisito 1 y 2: Transición de una generación con bordes periódicos
paso :: Automata -> Automata
paso a = a
  { celdas     = nuevasCeldas
  , generacion = generacion a + 1
  }
  where
    cs = celdas a
    r = regla a
    -- Vecino izquierdo: el último elemento pasa al inicio (last cs : init cs)
    -- Vecino derecho: el primer elemento pasa al final (tail cs ++ [head cs])
    nuevasCeldas =
      [ aplicarRegla r l c d
      | (l, c, d) <- zip3 (last cs : init cs) cs (tail cs ++ [head cs])
      ]

-- Representación visual: '#' para célula viva y ' ' para célula muerta
dibujar :: Automata -> String
dibujar a = [ if c then '#' else ' ' | c <- celdas a ]