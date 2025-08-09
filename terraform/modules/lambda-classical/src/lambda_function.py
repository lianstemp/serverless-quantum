import json
import boto3
import numpy as np
import os
import io
import random
import time
from typing import List, Dict, Any, Tuple

def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    AWS Lambda handler for classical TSP solver
    """
    try:
        # Parse input
        body = json.loads(event.get('body', '{}'))
        cities = body.get('cities', list(range(10)))  # Default to 10 cities for consistency
        
        # Initialize services
        s3_client = boto3.client('s3')
        bucket_name = os.environ['BUCKET_NAME']
        
        # Load TSP data from S3
        tsp_data = load_tsp_data(s3_client, bucket_name)
        
        # Solve TSP using classical approach
        start_time = time.time()
        result = solve_tsp_classical(cities, tsp_data)
        execution_time = time.time() - start_time
        
        # Prepare response
        response = {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*',
                'Access-Control-Allow-Methods': 'POST, GET, OPTIONS',
                'Access-Control-Allow-Headers': 'Content-Type'
            },
            'body': json.dumps({
                'method': 'classical',
                'solver': 'Genetic Algorithm + 2-opt + Or-opt',
                'cities': cities,
                'optimal_route': result['route'],
                'total_distance': result['distance'],
                'execution_time': execution_time,
                'algorithm_details': result['algorithm_details']
            })
        }
        
        return response
        
    except Exception as e:
        error_response = {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'error': str(e),
                'method': 'classical',
                'solver': 'Genetic Algorithm + 2-opt'
            })
        }
        return error_response

def load_tsp_data(s3_client: boto3.client, bucket_name: str) -> np.ndarray:
    """
    Load TSP distance matrix from S3 - REQUIRED, no fallback
    """
    try:
        # Download dataset from S3
        obj = s3_client.get_object(Bucket=bucket_name, Key='datasets/tsp_10000_dataset.npz')
        
        # Read the stream into BytesIO for numpy to handle
        stream = io.BytesIO(obj['Body'].read())
        data = np.load(stream)
        print(f"TSP data loaded from S3 with shape: {data['distances'].shape}")
        return data['distances']
    except Exception as e:
        # No fallback - raise error if S3 data is not available
        raise RuntimeError(f"Failed to load TSP data from S3 bucket '{bucket_name}': {str(e)}. TSP dataset is required for operation.")

def solve_tsp_classical(cities: List[int], distance_matrix: np.ndarray) -> Dict[str, Any]:
    """
    Solve TSP using classical algorithms (Genetic Algorithm + 2-opt)
    """
    n_cities = len(cities)
    
    # Step 1: Generate initial population using different heuristics
    population = generate_initial_population(cities, distance_matrix, population_size=50)
    
    # Step 2: Genetic Algorithm
    best_route, best_distance, ga_generations = genetic_algorithm(
        population, distance_matrix, generations=100, mutation_rate=0.1
    )
    
    # Step 3: Local optimization with 2-opt
    optimized_route, optimized_distance, two_opt_swaps = two_opt_optimization(
        best_route, distance_matrix
    )
    
    # Step 4: Additional optimization techniques
    final_route, final_distance = or_opt_optimization(optimized_route, distance_matrix)
    
    algorithm_details = {
        'initial_population_size': len(population),
        'genetic_algorithm_generations': ga_generations,
        'two_opt_swaps': two_opt_swaps,
        'improvement_percentage': round(
            ((best_distance - final_distance) / best_distance) * 100, 2
        ),
        'techniques_used': ['Genetic Algorithm', '2-opt', 'Or-opt']
    }
    
    return {
        'route': final_route,
        'distance': float(final_distance),
        'algorithm_details': algorithm_details
    }

def generate_initial_population(cities: List[int], distance_matrix: np.ndarray, 
                              population_size: int = 50) -> List[List[int]]:
    """
    Generate initial population using various heuristics
    """
    population = []
    
    # 1. Random routes
    for _ in range(population_size // 3):
        route = cities.copy()
        random.shuffle(route)
        population.append(route)
    
    # 2. Nearest neighbor heuristic from different starting points
    for i in range(min(population_size // 3, len(cities))):
        start_city = cities[i]
        route = nearest_neighbor_tsp(cities, distance_matrix, start_city)
        population.append(route)
    
    # 3. Greedy approach
    for _ in range(population_size - len(population)):
        route = greedy_tsp(cities, distance_matrix)
        population.append(route)
    
    return population

def genetic_algorithm(population: List[List[int]], distance_matrix: np.ndarray,
                     generations: int = 100, mutation_rate: float = 0.1) -> Tuple[List[int], float, int]:
    """
    Genetic Algorithm for TSP
    """
    population_size = len(population)
    
    for generation in range(generations):
        # Calculate fitness for each route
        fitness_scores = []
        for route in population:
            distance = calculate_route_distance(route, distance_matrix)
            fitness = 1 / (1 + distance)  # Higher fitness for shorter routes
            fitness_scores.append(fitness)
        
        # Selection (tournament selection)
        new_population = []
        for _ in range(population_size):
            parent1 = tournament_selection(population, fitness_scores)
            parent2 = tournament_selection(population, fitness_scores)
            
            # Crossover
            child = order_crossover(parent1, parent2)
            
            # Mutation
            if random.random() < mutation_rate:
                child = swap_mutation(child)
            
            new_population.append(child)
        
        population = new_population
    
    # Find best route in final population
    best_route = None
    best_distance = float('inf')
    
    for route in population:
        distance = calculate_route_distance(route, distance_matrix)
        if distance < best_distance:
            best_distance = distance
            best_route = route
    
    return best_route, best_distance, generations

def two_opt_optimization(route: List[int], distance_matrix: np.ndarray) -> Tuple[List[int], float, int]:
    """
    2-opt local optimization
    """
    best_route = route.copy()
    best_distance = calculate_route_distance(best_route, distance_matrix)
    improved = True
    swaps = 0
    
    while improved:
        improved = False
        for i in range(1, len(route) - 2):
            for j in range(i + 1, len(route)):
                if j - i == 1:
                    continue  # Skip adjacent edges
                
                # Create new route by reversing the segment between i and j
                new_route = route[:i] + route[i:j][::-1] + route[j:]
                new_distance = calculate_route_distance(new_route, distance_matrix)
                
                if new_distance < best_distance:
                    best_route = new_route
                    best_distance = new_distance
                    route = new_route
                    improved = True
                    swaps += 1
                    break
            if improved:
                break
    
    return best_route, best_distance, swaps

def or_opt_optimization(route: List[int], distance_matrix: np.ndarray) -> Tuple[List[int], float]:
    """
    Or-opt optimization (relocate sequences of cities)
    """
    best_route = route.copy()
    best_distance = calculate_route_distance(best_route, distance_matrix)
    improved = True
    
    while improved:
        improved = False
        for length in [1, 2, 3]:  # Try relocating sequences of length 1, 2, 3
            for i in range(len(route) - length + 1):
                for j in range(len(route) + 1):
                    if j >= i and j <= i + length:
                        continue  # Skip overlapping positions
                    
                    # Create new route by relocating the sequence
                    sequence = route[i:i+length]
                    remaining = route[:i] + route[i+length:]
                    new_route = remaining[:j] + sequence + remaining[j:]
                    
                    new_distance = calculate_route_distance(new_route, distance_matrix)
                    
                    if new_distance < best_distance:
                        best_route = new_route
                        best_distance = new_distance
                        route = new_route
                        improved = True
                        break
                if improved:
                    break
            if improved:
                break
    
    return best_route, best_distance

def nearest_neighbor_tsp(cities: List[int], distance_matrix: np.ndarray, 
                        start_city: int = None) -> List[int]:
    """
    Nearest neighbor heuristic
    """
    if len(cities) <= 1:
        return cities
    
    unvisited = set(cities)
    current = start_city if start_city is not None else cities[0]
    route = [current]
    unvisited.remove(current)
    
    while unvisited:
        nearest = min(unvisited, key=lambda city: distance_matrix[current][city])
        route.append(nearest)
        unvisited.remove(nearest)
        current = nearest
    
    return route

def greedy_tsp(cities: List[int], distance_matrix: np.ndarray) -> List[int]:
    """
    Greedy approach: always pick the shortest edge that doesn't create a cycle
    """
    if len(cities) <= 1:
        return cities
    
    # Create list of all edges with their distances
    edges = []
    for i in range(len(cities)):
        for j in range(i + 1, len(cities)):
            edges.append((distance_matrix[cities[i]][cities[j]], cities[i], cities[j]))
    
    # Sort edges by distance
    edges.sort()
    
    # Build route using greedy approach
    route = []
    used_cities = set()
    
    for distance, city1, city2 in edges:
        if city1 not in used_cities and city2 not in used_cities:
            route.extend([city1, city2])
            used_cities.add(city1)
            used_cities.add(city2)
        elif city1 not in used_cities:
            route.append(city1)
            used_cities.add(city1)
        elif city2 not in used_cities:
            route.append(city2)
            used_cities.add(city2)
        
        if len(used_cities) >= len(cities):
            break
    
    # Add any remaining cities
    for city in cities:
        if city not in used_cities:
            route.append(city)
    
    return route

def tournament_selection(population: List[List[int]], fitness_scores: List[float], 
                        tournament_size: int = 3) -> List[int]:
    """
    Tournament selection for genetic algorithm
    """
    tournament_indices = random.sample(range(len(population)), tournament_size)
    best_index = max(tournament_indices, key=lambda i: fitness_scores[i])
    return population[best_index]

def order_crossover(parent1: List[int], parent2: List[int]) -> List[int]:
    """
    Order crossover (OX) for TSP
    """
    size = len(parent1)
    start, end = sorted(random.sample(range(size), 2))
    
    # Copy segment from parent1
    child = [-1] * size
    child[start:end] = parent1[start:end]
    
    # Fill remaining positions with parent2's order
    pointer = 0
    for i in range(size):
        if child[i] == -1:
            while parent2[pointer] in child:
                pointer += 1
            child[i] = parent2[pointer]
    
    return child

def swap_mutation(route: List[int]) -> List[int]:
    """
    Swap mutation for TSP
    """
    mutated = route.copy()
    i, j = random.sample(range(len(route)), 2)
    mutated[i], mutated[j] = mutated[j], mutated[i]
    return mutated

def calculate_route_distance(route: List[int], distance_matrix: np.ndarray) -> float:
    """
    Calculate total distance of a route
    """
    if len(route) <= 1:
        return 0.0
    
    total_distance = 0.0
    for i in range(len(route)):
        current = route[i]
        next_city = route[(i + 1) % len(route)]  # Return to start
        total_distance += distance_matrix[current][next_city]
    
    return float(total_distance) 