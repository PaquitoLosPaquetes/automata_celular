# Autómata Celular 1D

Proyecto de implementación en Haskell de un autómata celular unidimensional para la asignatura de programación funcional y paralela.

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

---

## 1. Descripción del Proyecto
Este proyecto implementa en Haskell un **autómata celular elemental unidimensional** gobernado por las reglas de Wolfram (numeradas del 0 al 255). El sistema evoluciona a lo largo de generaciones discretas sobre una fila de células booleanas (vivas o muertas) con **bordes periódicos** (topología toroidal en 1D), donde el estado futuro de cada célula depende exclusivamente de su estado actual y el de sus dos vecinas inmediatas.

Además de los requisitos base, esta entrega incluye los **dos puntos extra opcionales**:
1. **Simulación mediante la mónada `State`** (`Control.Monad.State`).
2. **Condición inicial aleatoria** (`System.Random`).

---

## 2. Estructura del Repositorio
* `Automata.hs`: Módulo principal con la definición del tipo de dato `Automata` (usando sintaxis de registros), la inicialización central por defecto, la decodificación binaria de las reglas de Wolfram, la transición pura `paso :: Automata -> Automata` con bordes periódicos y el renderizado a texto.
* `StateSimulation.hs`: Módulo correspondiente al punto extra de la mónada `State`. Define `paso :: State Automata ()` y controla el flujo de generaciones mediante `modify`, `gets`, `replicateM_` y `forM_` sin pasar el estado manualmente.
* `RandomInit.hs`: Módulo correspondiente al punto extra de generación de una condición inicial pseudoaleatoria para la generación 0.
* `main.hs`: Punto de entrada del programa. Procesa los argumentos de la línea de comandos (`System.Environment.getArgs`) y ejecuta la simulación en consola.
* `Makefile`: Script de automatización para compilar el binario `prog` y limpiar archivos intermedios de compilación (`.o`, `.hi`).

---

## 3. Diseño e Implementación

### 3.1. Modelado de Datos (Sintaxis de Registros)
El autómata se modela en `Automata.hs` mediante *Record Syntax*, lo que genera automáticamente las funciones selectoras (*getters*) para consultar sus atributos:

```haskell
data Automata = Automata
  { celdas     :: [Bool]
  , regla      :: Int
  , generacion :: Int
  } deriving (Show, Eq)
```

### 3.2. Reglas Elementales de Wolfram (0 a 255)
Cada vecindad posible de tres células `(izq, cen, der)` forma un número binario de 3 bits, equivalente a un índice decimal entre $0$ (`000`) y $7$ (`111`):

$$\text{índice} = 4 \cdot b(\text{izq}) + 2 \cdot b(\text{cen}) + 1 \cdot b(\text{der})$$

La función `aplicarRegla` extrae el bit correspondiente a dicho índice desde el número entero de la regla mediante división entera y módulo:

```haskell
aplicarRegla :: Int -> Bool -> Bool -> Bool -> Bool
aplicarRegla r izq cen der = (r `div` (2 ^ indice)) `mod` 2 == 1
```

### 3.3. Bordes Periódicos y Comprensión de Listas
Para lograr condiciones de borde periódicas sin recurrir a indexación costosa ($O(k)$ con `!!`), se construyen dos listas desplazadas a partir de la fila actual `cs`:
* **Vecinos izquierdos (`last cs : init cs`):** Antepone el último elemento al inicio de la lista (el vecino izquierdo de la primera celda es la última celda).
* **Vecinos derechos (`tail cs ++ [head cs]`):** Agrega el primer elemento al final de la lista (el vecino derecho de la última celda es la primera celda).

Luego, `zip3` empareja cada celda con sus dos vecinas en un único recorrido lineal y una lista por comprensión aplica la regla a cada triplete:

```haskell
nuevasCeldas =
  [ aplicarRegla r l c d
  | (l, c, d) <- zip3 (last cs : init cs) cs (tail cs ++ [head cs])
  ]
```

---

## 4. Puntos Extra Implementados

### 4.1. Simulación con la Mónada `State` (`StateSimulation.hs`)
Se encapsula la evolución del autómata dentro de `State Automata`:
* `paso :: State Automata ()`: Utiliza `modify A.paso` para actualizar el estado interno del autómata sin recibir ni retornar el registro manualmente.
* `avanzarN :: Int -> State Automata ()`: Emplea `replicateM_ n paso` para componer $n$ transiciones de estado sucesivas.
* `dibujarGeneracion :: Int -> State Automata String`: Avanza las generaciones necesarias y extrae la representación visual con `gets dibujar`.
* `simularState`: Recorre las generaciones requeridas mediante `forM_` e imprime cada estado evaluado con `evalState`.

### 4.2. Condición Inicial Aleatoria (`RandomInit.hs`)
Mediante `newStdGen` y `randoms` del módulo `System.Random`, la función `inicialAleatoria :: Int -> Int -> IO Automata` genera una lista infinita de valores `Bool` aleatorios y toma exactamente `ancho` elementos (`take ancho`) para poblar la generación 0.

---

## 5. Instrucciones de Compilación y Ejecución

### Compilación
Para compilar el proyecto utilizando el `Makefile`, ejecutar en la terminal:

```bash
make
```

Esto generará el ejecutable `./prog`. Para eliminar los binarios y archivos objeto generados:

```bash
make clean
```

### Ejecución Estándar (Célula única al centro)
El formato de ejecución obligatorio recibe la regla (0–255), el ancho de la fila y el número de generaciones:

```bash
./prog <regla> <ancho> <generaciones>
```

**Ejemplo (Regla 90, ancho 31, 8 generaciones):**
```bash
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

### Ejecución con Condición Inicial Aleatoria (Punto Extra)
Para iniciar la simulación con una fila aleatoria, se añade la bandera `--random` al final del comando:

```bash
$ ./prog 30 31 8 --random
```

