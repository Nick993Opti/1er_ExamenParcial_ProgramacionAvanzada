# Análisis de Escalabilidad de TSP con Branch and Bound en Julia

Este proyecto contiene la implementación y el análisis de un algoritmo de Ramificación y Acotación (Branch and Bound) para resolver el Problema del Agente Viajante (TSP).

El análisis se centra en la validación del algoritmo y, principalmente, en su escalabilidad. Se comprueba el "punto de quiebre" computacional del algoritmo en una máquina de consumidor (Intel i3, 8GB RAM), demostrando cómo el rendimiento se degrada exponencialmente con el aumento del número de ciudades.

## Estructura del Proyecto

```
.
├── data/
│   └── tsp_10.txt
├── results/
│   └── resultados_escalabilidad.txt
├── src/
│   └── main.jl
├── Examen1_ProgramacionAvanzada.pdf        
└── README.md
```

## Descripción del Algoritmo

La solución se basa en un algoritmo Branch and Bound (B&B) con una estrategia de búsqueda "Best-First Search" (menor costo primero).

* **Estructura:** Se usa un `struct TSPNode` para almacenar el estado de cada nodo (ruta parcial, nivel, matriz reducida y cota inferior).
* **Acotación (Bounding):** La cota inferior se calcula eficientemente usando la función `reduce_matrix`, que aplica reducción por filas y columnas.
* **Búsqueda (Branching):** Se utiliza una `PriorityQueue` para expandir siempre el nodo más prometedor (el de menor cota).

## Dependencias

* **Julia** (v1.8 o superior)
* Paquete `DataStructures.jl`
* Paquete `DelimitedFiles` (para leer la matriz)

## Instrucciones de Ejecución

1.  **Clonar o descargar** este repositorio.

2.  **Instalar dependencias:**
    Abre una terminal de Julia y ejecuta:
    ```julia
    using Pkg
    Pkg.add("DataStructures")
    Pkg.add("DelimitedFiles")
    ```

3.  **Ejecutar el análisis:**
    Abre una terminal (no la de Julia, sino la de tu sistema) y navega a la carpeta raíz del proyecto. Ejecuta el script:
    ```bash
    julia src/main.jl
    ```

4.  **Ver resultados:**
    El script imprimirá los resultados de ambos escenarios en la consola. Los resultados del análisis de escalabilidad también se pueden encontrar resumidos en `/results/resultados_escalabilidad.txt`.

## ⚠️ Observación sobre los Tiempos de Ejecución

Es importante notar que los tiempos de ejecución documentados en `/results/resultados_escalabilidad.txt` (para 5, 10, 15 ciudades, etc.) no provienen de una única ejecución que probó todos los escenarios a la vez.

Para obtener una métrica de rendimiento precisa para cada escenario, se ejecutó un script aparte varias veces, modificando manualmente el número de ciudades (N=5, N=10, N=15, etc.) antes de cada ejecución. Los tiempos reportados son el resultado de esas ejecuciones individuales.

## Autor

* **[Nick Aristides Lopez Gallegos]**