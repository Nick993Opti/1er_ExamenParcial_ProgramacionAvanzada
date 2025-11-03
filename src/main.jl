using DataStructures   # Para PriorityQueue
using Random           # Para generación de números aleatorios
using LinearAlgebra    # Para operaciones con matrices
using DelimitedFiles   # Todavía se usa si el archivo es una matriz simple

# --- Estructura para un Nodo en el Árbol de Búsqueda ---

mutable struct TSPNode       # Nodo para TSP
    level::Int               # Nivel en el árbol
    path::Vector{Int}        # Ruta actual
    cost::Float64            # Costo acumulado
    matrix::Matrix{Float64}  # Matriz de costos reducida
end

# --- Función para Reducir la Matriz de Costos ---
function reduce_matrix(matrix::Matrix{Float64}) 
    n = size(matrix, 1)  # Número de ciudades 
    cost = 0.0           # Costo de reducción inicial 

    # 1. Reducción por filas
    for i in 1:n
        min_val = minimum(matrix[i, :])        # Mínimo en la fila i 
        if min_val != Inf && min_val != -Inf   # Evitar Inf
            cost += min_val   # Acumular costo 
            matrix[i, :] = [x == Inf ? Inf : x - min_val for x in matrix[i, :]]    # Reducir fila i 
        end
    end

    # 2. Reducción por columnas
    for j in 1:n
        min_val = minimum(matrix[:, j])       # Mínimo en la columna j
        if min_val != Inf && min_val != -Inf  # Evitar Inf 
            cost += min_val   # Acumular costo 
            matrix[:, j] = [x == Inf ? Inf : x - min_val for x in matrix[:, j]]   # Reducir columna j 
        end
    end
    return matrix, cost   # Retornar matriz reducida y costo total 
end

# --- Función Principal para Resolver TSP usando Branch and Bound ---
function solve_tsp(cost_matrix::Matrix{Int})
    n = size(cost_matrix, 1)                 # Número de ciudades
    pq = PriorityQueue{TSPNode, Float64}()   # Cola de prioridad 

    # --- Nodo Raíz ---
    root_matrix = convert(Matrix{Float64}, cost_matrix)   # Convertir a Float64 
    
    for i in 1:n    # Establecer Inf en la diagonal    
        root_matrix[i, i] = Inf    # Evitar loops 
    end

    initial_matrix, initial_cost = reduce_matrix(root_matrix)        # Reducir matriz inicial 
    root_path = [1]                                                  # Comenzar en la ciudad 1 
    root_node = TSPNode(1, root_path, initial_cost, initial_matrix)  # Crear nodo raíz 
    enqueue!(pq, root_node => root_node.cost)                        # Agregar a la cola 

    min_cost = Inf    # Costo mínimo inicial 
    best_path = []    # Ruta óptima 

    # --- Bucle Principal (Branch and Bound) ---
    while !isempty(pq)    # Mientras haya nodos por explorar
        current_node = dequeue!(pq)        # Obtener nodo con menor costo 
        current_cost = current_node.cost   # Costo actual 

        if current_cost > min_cost     # Podar si el costo es mayor que el mínimo conocido 
            continue                   
        end

        current_city = current_node.path[end]    # Ciudad actual 
        level = current_node.level               # Nivel actual 

        # 3. ¿Solución Encontrada?
        if level == n  # Si todas las ciudades han sido visitadas
            calculated_path_cost = 0.0               # Calcular costo total de la ruta 
            full_path = vcat(current_node.path, 1)   # Volver a la ciudad inicial 
            
            # Calcular costo de la ruta completa
            for i in 1:n  
                u = full_path[i]     # Ciudad actual
                v = full_path[i+1]   # Siguiente ciudad
                calculated_path_cost += cost_matrix[u, v]   # Acumular costo 
            end

            # Actualizar mejor solución si es necesario
            if calculated_path_cost < min_cost     # Si es mejor que el mínimo conocido 
                min_cost = calculated_path_cost    # Actualizar costo mínimo 
                best_path = full_path              # Actualizar ruta óptima 
            end
            continue    # Saltar a la siguiente iteración
        end

        # 4. RAMIFICACIÓN: Explorar vecinos
        for next_city in 1:n
            if !(next_city in current_node.path)                   # Si la ciudad no ha sido visitada
                child_matrix = copy(current_node.matrix)           # Copiar matriz actual 
                edge_cost = child_matrix[current_city, next_city]  # Costo del borde 
                
                if edge_cost == Inf
                    continue  # Saltar si no hay camino 
                end

                child_matrix[current_city, :] .= Inf           # Marcar fila actual como Inf 
                child_matrix[:, next_city] .= Inf              # Marcar columna de la siguiente ciudad como Inf 
                child_matrix[next_city, current_city] = Inf    # Evitar retorno inmediato 
                child_matrix[next_city, 1] = Inf               # Evitar retorno a la ciudad inicial 

                reduced_child_matrix, reduction_cost = reduce_matrix(child_matrix)    # Reducir matriz hija 
                new_cost = current_cost + edge_cost + reduction_cost                  # Nuevo costo acumulado 

                # 5. Podar si el nuevo costo es mejor que el mínimo conocido
                if new_cost < min_cost 
                    new_path = vcat(current_node.path, next_city)                               # Nueva ruta 
                    child_node = TSPNode(level + 1, new_path, new_cost, reduced_child_matrix)   # Crear nodo hijo 
                    enqueue!(pq, child_node => child_node.cost)                                 # Agregar a la cola
                end

            end  # Si la ciudad ya ha sido visitada, saltar
        end      # Fin del bucle de ciudades
    end          # Fin del bucle principal
    return Int(min_cost), best_path    # Retornar costo mínimo y ruta óptima
end   # Fin de la función solve_tsp 


#Generar una matriz de costos aleatoria para N ciudades.
function generar_matriz_aleatoria(N::Int, rango_max::Int)
    matrix = rand(1:rango_max, N, N)      # Matriz aleatoria inicial 
    for i in 1:N                           
        matrix[i, i] = 0                  # Evitar loops
        for j in (i+1):N                  
            matrix[j, i] = matrix[i, j]   # Hacer simétrica
        end
    end
    return matrix    # Retornar matriz generada
end

#Carga una matriz desde un archivo .tsp.
function load_tsp_matrix(filepath::String)   
    lines = readlines(filepath)                                # Leer todas las líneas del archivo
    cleaned_lines = strip.(lines)                              # Limpiar espacios en blanco
    non_empty_lines = filter(l -> !isempty(l), cleaned_lines)  # Filtrar líneas vacías
    
    if isempty(non_empty_lines)
        error("El archivo TSP está vacío: $filepath")    # Verificar contenido
    end
    
    first_line = non_empty_lines[1]   # Primera línea para detectar formato
    
    # Si la primera línea contiene letras, asume formato TSPLIB
    if any(isletter, first_line)
        println("Formato TSPLIB detectado. Parseando encabezado...")  
        matrix_lines = []         # Líneas de la matriz
        in_data_section = false   # Indicador de sección de datos
        dimension = 0             # Dimensión del TSP 
        
        for line in non_empty_lines
            if occursin("DIMENSION", line)  # Buscar dimensión
                try
                    dimension = parse(Int, split(line, r"[:\s]+")[end])   # Extraer valor
                catch
                    error("No se pudo parsear DIMENSION de la línea: $line")   # Manejo de errores
                end
            end
            
            # Detectar inicio de sección de datos
            if occursin("EDGE_WEIGHT_SECTION", line) 
                in_data_section = true   # Indicar inicio de sección de datos
                continue
            end
            
            # Detectar fin de sección de datos
            if occursin("EOF", line)
                in_data_section = false   # Indicar fin de sección de datos
                break
            end
            
            # Si estamos en la sección de datos, almacenar la línea
            if in_data_section
                push!(matrix_lines, line)   # Agregar línea a la matriz
            end
        end
        
        # Validaciones
        if dimension == 0
            error("No se encontró 'DIMENSION' en el encabezado del TSP.")
        end

        # Verificar que se hayan leído líneas de la matriz
        if isempty(matrix_lines)
            error("No se encontró 'EDGE_WEIGHT_SECTION' o datos en el archivo TSP.")
        end
        
        # Convierte las líneas de la matriz
        matrix = zeros(Int, dimension, dimension)

        # Parsear cada línea de la matriz
        for (i, line) in enumerate(matrix_lines)
            # Romper si se excede la dimensión
            if i > dimension; break; end     
            numbers = split(line)    # Dividir línea en números
            # Validar cantidad de números
            if length(numbers) != dimension
                error("Error en la fila $i de la matriz: se esperaban $dimension números, se encontraron $(length(numbers))")
            end
            # Parsear números y llenar la matriz
            try
                matrix[i, :] = parse.(Int, numbers)   # Convertir a enteros
            catch e
                error("Error al parsear números en la línea $i: $line. Error: $e")
            end
        end
        return matrix   # Retornar matriz parseada
        
    else
        # Es un archivo de matriz simple (sin encabezado)
        println("Formato de matriz simple detectado. Leyendo directamente...")
        try
            # Intenta leerlo como un archivo de texto delimitado simple
            return readdlm(filepath, ' ', Int)  # Leer como matriz simple
        catch e
            error("El archivo no parece ser TSPLIB y falló al leerse como matriz simple. Error: $e")
        end
    end
end


#################################################################
# --- INICIO DEL SCRIPT PRINCIPAL ---
#################################################################

println("="^50) # Separador visual
println("  ANÁLISIS DE RENDIMIENTO DE TSP CON BRANCH AND BOUND")
println("="^50) # Separador visual

# --- ESCENARIO 1: VALIDACIÓN ---
println("\n--- 1. Escenario de Validación (N=10) ---")
println("Objetivo: Comprobar la correctitud con una matriz conocida.")

# Ruta al archivo de datos .tsp
data_path = "data/tsp_10.tsp"    # ruta relativa al proyecto
try
    # Cargar la matriz usando el nuevo parser
    tsp_10 = load_tsp_matrix(data_path)   # Cargar matriz desde archivo .tsp
    println("Matriz '$data_path' cargada exitosamente (N=$(size(tsp_10, 1))).")
    
    # Capturamos los stats de @timed
    stats_10 = @timed solve_tsp(tsp_10)
    
    # Extraemos los valores correctamente
    (costo_10, ruta_10) = stats_10.value    # 'value' es lo que devolvió solve_tsp
    tiempo_10           = stats_10.time     # 'time' son los segundos reales
    bytes_10            = stats_10.bytes    # 'bytes' es la memoria real

    println("\n--- Resultados (N=10) ---")    
    println("Costo Mínimo Total: ", costo_10)   # Costo óptimo encontrado
    println("Ruta Óptima:        ", ruta_10)    # Ruta óptima encontrada
    println("Tiempo (s):         ", round(tiempo_10, digits=4))  # Tiempo en segundos

    # Verificación
    costo_correcto = 160
    println("Verificación de costo (160): ", costo_10 == costo_correcto ? "Éxito" : "Fallo")   # Verificar costo
    
catch e
    # Manejo de errores al cargar el archivo
    println("Error al cargar la matriz de datos desde '$data_path'.")
    println("Asegúrate de que el archivo existe y el script se ejecuta desde la raíz del proyecto.")
    println(e)
end


# --- ESCENARIO 2: ANÁLISIS DE ESCALABILIDAD ---
println("\n" * "="^50) # Separador visual
println("\n--- 2. Escenario de Escalabilidad (N=5, 10, 15) ---")
println("Objetivo: Analizar el 'punto de quiebre' del algoritmo.")
println("Plataforma: Intel Core i3 10th Gen, 8 GB RAM, Windows 11.")

Random.seed!(1234)      # Semilla para reproducibilidad
const RANGO_MAX = 100   # Rango máximo para costos aleatorios

# Probar para N = 5, 10, 15
for N in [5, 10, 15]
    println("\n--- Calculando para N = $N ---")
    matriz_aleatoria = generar_matriz_aleatoria(N, RANGO_MAX)                 # Generar matriz aleatoria
    
    # Capturamos todos los resultados de @timed en la variable 'stats'
    stats = @timed solve_tsp(matriz_aleatoria)
    
    # Extraemos los valores correctamente
    (costo, ruta) = stats.value  # 'value' es lo que devolvió solve_tsp
    tiempo        = stats.time   # 'time' son los segundos reales
    bytes_alloc   = stats.bytes  # 'bytes' es la memoria real
    
    println("Resultados (N=$N):")  
    println("Costo Óptimo: $costo")  # Costo óptimo encontrado
    println("Ruta:         $ruta")   # Ruta óptima encontrada
    println("Tiempo (s):   $(round(tiempo, digits=4))")   # Tiempo en segundos
end

println("\n" * "="^50)
println("Análisis completado.")