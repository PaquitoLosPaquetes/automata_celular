# Autómata Celular 1D

Proyecto de implementación en Haskell de un autómata celular elemental unidimensional para la asignatura de programación funcional y paralela.

## Información del curso

- Curso: INFO188 - Programación en Paradigmas Funcional y Paralelo
- Semestre: Segundo semestre 2026
- Docente: Cristóbal Navarro

## Integrantes

- Jorge Cárcamo
- Sebastián Catalán
- Dante Gatica
- Sebastián Vallejos
- Alonso Véliz

## Descripción e implementación

El proyecto implementa un autómata celular elemental unidimensional en Haskell utilizando reglas de Wolfram (`0` a `255`) con bordes periódicos. Además del modo base, incluye los dos extras propuestos: inicialización aleatoria (`RandomInit.hs`) y simulación mediante la mónada `State` (`StateSimulation.hs`).

- **Modelo (`Automata.hs`):** El estado del autómata se representa mediante el registro `Automata { celdas :: [Bool], regla :: Int, generacion :: Int }`. La función `crearAutomata` inicializa una única célula viva en el centro (`ancho \`div\` 2`) y protege el caso `ancho <= 0` devolviendo una lista vacía.
- **Reglas de Wolfram:** La función `aplicarRegla` evalúa cada vecindad `(izq, centro, der)` convirtiéndola a un índice binario de `0` a `7` (`4`, `2`, `1`) y consultando el bit correspondiente de la regla mediante `Data.Bits.testBit`.
- **Bordes periódicos:** La función `paso` calcula la siguiente generación conectando el extremo izquierdo con el derecho (`last xs : init xs` y `tail xs ++ [head xs]`), manejando también la fila vacía e incrementando el campo `generacion`.
- **Inicialización aleatoria (`RandomInit.hs` - Extra A):** Separa la lógica pura de la obtención de aleatoriedad con `IO` utilizando `System.Random`:
  - `filaAleatoria :: Int -> StdGen -> [Bool]` genera una fila de longitud `ancho` aprovechando evaluación perezosa sobre `randoms`.
  - `crearAutomataConSemilla` permite inicializar una fila aleatoria reproducible mediante `mkStdGen` (`--seed <semilla>`).
  - `crearAutomataAleatorio` obtiene una semilla distinta en cada ejecución con `newStdGen` (`--random`).
- **Simulación con mónada `State` (`StateSimulation.hs` - Extra E):** Implementada sobre `Control.Monad.State.Lazy` sin pasar el estado manualmente entre funciones:
  - `paso :: State Automata ()` lee el estado actual con `get`, reutiliza `aplicarRegla` para calcular la nueva fila y actualiza el estado con `put`.
  - `avanzar :: Int -> State Automata ()` encadena `n` generaciones usando `replicateM_`.
  - `simularYMostrar :: Int -> Automata -> IO ()` combina `StateT Automata IO ()` (`evalStateT`) con `replicateM_`, `gets`, `liftIO` y `state (runState paso)` para imprimir cada generación (`0` a `g - 1`).
- **Programa principal (`main.hs`):** Parsea y valida los argumentos con `Text.Read.readMaybe` (regla en `0..255`, ancho y generaciones `> 0`, semilla entera y detección de banderas desconocidas o conflictivas entre `--random` y `--seed`). Soporta combinar cualquiera de las opciones `--random`, `--seed <semilla>` y `--state`.

## Estructura del proyecto

- `Automata.hs`: Definición del tipo `Automata`, reglas de Wolfram, transición de generaciones y formateo de salida (`#` para célula viva, espacio para muerta).
- `RandomInit.hs`: Inicialización aleatoria con `System.Random` (modo libre y con semilla reproducible).
- `StateSimulation.hs`: Evolución del autómata modelada con la mónada `State` (`Control.Monad.State.Lazy`).
- `main.hs`: Punto de entrada del programa, validación de parámetros y manejo de banderas por consola.
- `Makefile`: Reglas de compilación (`all`) y limpieza (`clean`).

## Dependencias

Además de la biblioteca estándar de GHC, el proyecto requiere:

- **`random`** (`System.Random`): utilizado en `RandomInit.hs`.
- **`mtl`** (`Control.Monad.State.Lazy`): utilizado en `StateSimulation.hs` (suele venir incluido con GHC, pero si se usa un entorno global de Cabal conviene incluirlo explícitamente para evitar que quede oculto).

Instalación mediante Cabal:

```bash
cabal update
cabal install --lib random mtl
```

En distribuciones Debian/Ubuntu también puede instalarse desde el gestor de paquetes:

```bash
sudo apt install libghc-random-dev libghc-mtl-dev
```

> **Nota (Windows + GHC/Cabal):** Si al compilar aparece un error indicando que `mtl` es un *hidden package* tras instalar `random`, el archivo de entorno `environments\default` de Cabal está filtrando los paquetes visibles. Se resuelve eliminando ese archivo y ejecutando `cabal install --lib random mtl` para regenerarlo con ambos paquetes.

## Compilación y ejecución

Para compilar usando `make` (Linux/macOS/WSL/Git Bash):

```bash
make
```

O directamente con `ghc`:

```bash
ghc -O2 --make main.hs -o prog
```

En Windows PowerShell el ejecutable generado es `.\prog.exe`.

### Uso

```bash
./prog <regla> <ancho> <generaciones> [opciones]
```

Opciones disponibles:

- `--random`: inicia con una fila aleatoria distinta en cada ejecución.
- `--seed <semilla>`: inicia con una fila aleatoria reproducible a partir de un entero.
- `--state`: ejecuta la simulación utilizando la implementación con mónada `State`.

### Ejemplos

Modo base (célula viva al centro):

```text
$ ./prog 90 31 8
               #               
              # #              
             #   #             
            # # # #            
           #       #           
          # #     # #          
         #   #   #   #         
        # # # # # # # #        
```

Otros modos de ejecución:

```bash
# Regla 30 con condición inicial aleatoria
./prog 30 31 12 --random

# Condición inicial aleatoria reproducible con mónada State
./prog 30 31 12 --seed 42 --state
```

## Pruebas y verificación

- **Equivalencia entre modo base y mónada `State`:** Se comprobó que `./prog 90 31 16` y `./prog 90 31 16 --state` (así como `30 31 20` y `30 31 12 --seed 42`) producen exactamente la misma salida (`diff` vacío en Bash / `Compare-Object` sin diferencias en PowerShell).
- **Bordes periódicos:** Verificado visualmente con `./prog 240 31 10 --random` (desplazamiento diagonal a la derecha que reaparece por el borde izquierdo) y con `./prog 90 31 20`.
- **Casos borde y validaciones:** Entradas fuera de rango (`regla` `< 0` o `> 255`, `ancho <= 0`, `generaciones <= 0`), argumentos no numéricos, falta de entero tras `--seed`, uso simultáneo de `--random` y `--seed` y banderas desconocidas retornan mensajes de error controlados sin excepciones.
- **Prueba pura de `State` en GHCi:**

```haskell
ghci Automata.hs StateSimulation.hs
:m + Automata StateSimulation Control.Monad.State.Lazy
execState (avanzar 5) (crearAutomata 90 11)
```