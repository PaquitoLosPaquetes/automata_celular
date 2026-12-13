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


## Descripción e implementación

El proyecto implementa un autómata celular elemental unidimensional en Haskell utilizando reglas de Wolfram (`0` a `255`) con bordes periódicos.

- **Modelo (`Automata.hs`):** El estado del autómata se representa mediante el registro `Automata { celdas :: [Bool], regla :: Int, generacion :: Int }`.
- **Reglas de Wolfram:** La función `aplicarRegla` evalúa cada vecindad `(izq, centro, der)` convirtiéndola a un índice binario de `0` a `7` y consultando el bit correspondiente de la regla mediante `Data.Bits.testBit`.
- **Bordes periódicos:** La función `paso` calcula la siguiente generación conectando el extremo izquierdo con el derecho (`last xs : init xs` y `tail xs ++ [head xs]`).
- **Programa principal (`main.hs`):** Lee los argumentos de entrada, inicializa el autómata con una única célula viva en el centro (`crearAutomata`) e imprime cada generación (`mostrarFila`).

## Estructura del proyecto

- `Automata.hs`: Definición del tipo `Automata`, reglas de Wolfram, transición de generaciones y formateo de salida.
- `main.hs`: Punto de entrada del programa y lectura de argumentos por consola.
- `Makefile`: Reglas de compilación (`all`) y limpieza (`clean`).

## Compilación y ejecución

Para compilar usando `make`:

```bash
make
```

O directamente con `ghc`:

```bash
ghc -O2 main.hs -o prog
```

Para ejecutar el programa:

```bash
./prog <regla> <ancho> <generaciones>
```

### Ejemplo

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
