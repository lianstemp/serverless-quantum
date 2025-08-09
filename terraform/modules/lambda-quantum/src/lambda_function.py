import json
import boto3
import numpy as np
import os
import io
import time
from typing import List, Dict, Any, Tuple
from braket.aws import AwsDevice
from braket.circuits import Circuit


def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    AWS Lambda handler for quantum TSP solver using AWS Braket
    Enhanced version based on quantum.ipynb implementation
    """
    try:
        # Parse input
        body = json.loads(event.get('body', '{}'))
        cities = body.get('cities', list(range(4)))  # Default to 4 cities
        # Always use sv1 simulator as per quantum.ipynb
        
        # Initialize services
        s3_client = boto3.client('s3')
        bucket_name = os.environ['BUCKET_NAME']
        
        # Load TSP data from S3
        tsp_data = load_tsp_data(s3_client, bucket_name)
        
        # Solve TSP using quantum approach
        start_time = time.time()
        result = solve_tsp_quantum(cities, tsp_data)
        execution_time = time.time() - start_time
        
        if result is None:
            raise RuntimeError("Quantum solver failed to find a valid solution.")
            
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
                'method': 'quantum',
                'solver': 'QAOA (Quantum Approximate Optimization Algorithm)',
                'cities': result.get('cities_processed', cities),
                'optimal_route': result['route'],
                'total_distance': result['distance'],
                'execution_time': execution_time,
                'quantum_device': result['device'],
                'algorithm_details': {
                    'algorithm': result.get('algorithm', 'QAOA_QUBO'),
                    'circuit_depth': result['circuit_depth'],
                    'shots': result['shots'],
                    'qaoa_params': result.get('qaoa_params'),
                    'circuits_executed': result.get('circuits_executed', 1),
                    'num_qubits': result.get('num_qubits'),
                    'warning': result.get('warning')
                }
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
                'method': 'quantum',
                'solver': 'AWS Braket QAOA'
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


def solve_tsp_quantum(cities: List[int], distance_matrix: np.ndarray) -> Dict[str, Any]:
    """
    Solve TSP using QAOA by formulating it as a QUBO problem.
    Enhanced version based on quantum.ipynb implementation
    """
    # Limit to 5 cities for quantum hardware (25 qubits), matching notebook implementation
    n_cities = min(len(cities), 5)  
    warning = None
    if len(cities) > n_cities:
        warning = f"Problem size reduced from {len(cities)} to {n_cities} cities due to quantum hardware limitations."
        print(f"Warning: {warning}")
    
    selected_cities = cities[:n_cities]
    
    # Create a sub-matrix for the selected cities for the QUBO model
    ix = np.ix_(selected_cities, selected_cities)
    sub_matrix = distance_matrix[ix]

    # Use sv1 simulator as per quantum.ipynb
    device_name = "arn:aws:braket:::device/quantum-simulator/amazon/sv1"
    shots = 1000
    device = AwsDevice(device_name)
    
    print(f"Using StateVector Simulator (sv1) for QAOA optimization on {n_cities} cities.")

    # Construct QUBO for the TSP
    qubo = construct_tsp_qubo(sub_matrix)
    n_qubits = n_cities * n_cities

    # QAOA parameter optimization - Matching quantum.ipynb parameter sets
    best_result = None
    best_params = None
    
    # Parameter combinations from quantum.ipynb
    param_sets = [
        (0.3, 0.8), (0.5, 1.0), (0.7, 1.2),
        (0.4, 0.6), (0.6, 1.1), (0.8, 0.9)
    ]
    
    final_circuit = None
    circuits_executed = 0
    all_task_failures = []
    
    for beta, gamma in param_sets:
        print(f"Trying QAOA parameters: beta={beta}, gamma={gamma}")
        circuit = create_qaoa_circuit(n_qubits, qubo, beta, gamma)
        
        try:
            task = device.run(circuit, shots=shots)
            result = task.result()
            circuits_executed += 1
            
            if result is None:
                failure_reason = task.metadata().get('failureReason', 'Unknown failure')
                print(f"Braket task failed for params ({beta}, {gamma}). Reason: {failure_reason}")
                all_task_failures.append(failure_reason)
                continue
            
            # Process results and find the best valid tour for this parameter set
            current_solution = process_qaoa_results(result, selected_cities, sub_matrix)

            if current_solution:
                print(f"Found valid solution with distance: {current_solution['distance']}")
                if best_result is None or current_solution['distance'] < best_result['distance']:
                    best_result = current_solution
                    best_params = (beta, gamma)
                    final_circuit = circuit
        except Exception as e:
            print(f"Error executing circuit with params ({beta}, {gamma}): {e}")
            all_task_failures.append(str(e))
    
    if best_result is None:
        if all_task_failures:
             raise RuntimeError(f"All quantum tasks failed. Last error: {all_task_failures[-1]}")
        return None # No valid solution found across all parameters

    return {
        'route': best_result['route'],
        'distance': float(best_result['distance']),
        'device': 'sv1',
        'circuit_depth': final_circuit.depth if final_circuit else 0,
        'shots': shots,
        'algorithm': 'QAOA_QUBO',
        'qaoa_params': best_params,
        'circuits_executed': circuits_executed,
        'num_qubits': n_qubits,
        'cities_processed': selected_cities,
        'warning': warning
    }





def construct_tsp_qubo(distance_matrix: np.ndarray) -> Dict[Tuple[int, int], float]:
    """
    Constructs a QUBO for the TSP problem.
    Enhanced version matching quantum.ipynb implementation
    """
    n = len(distance_matrix)
    
    # Penalty for constraints should be larger than the maximum possible tour length
    max_dist = np.max(distance_matrix) if distance_matrix.size > 0 else 1
    penalty = float(n * max_dist * 2)

    qubo = {}

    # Constraint: Each city must be visited exactly once (rows)
    for i in range(n):
        for p in range(n):
            qubit_idx = i * n + p
            qubo[(qubit_idx, qubit_idx)] = qubo.get((qubit_idx, qubit_idx), 0) - penalty
        for p1 in range(n):
            for p2 in range(p1 + 1, n):
                qubit1_idx = i * n + p1
                qubit2_idx = i * n + p2
                qubo[(qubit1_idx, qubit2_idx)] = qubo.get((qubit1_idx, qubit2_idx), 0) + 2 * penalty

    # Constraint: Each position in the tour must be occupied exactly once (columns)
    for p in range(n):
        for i in range(n):
            qubit_idx = i * n + p
            qubo[(qubit_idx, qubit_idx)] = qubo.get((qubit_idx, qubit_idx), 0) - penalty
        for i1 in range(n):
            for i2 in range(i1 + 1, n):
                qubit1_idx = i1 * n + p
                qubit2_idx = i2 * n + p
                qubo[(qubit1_idx, qubit2_idx)] = qubo.get((qubit1_idx, qubit2_idx), 0) + 2 * penalty

    # Objective function: Minimize total distance
    for i in range(n):
        for j in range(i, n):
            dist = float(distance_matrix[i][j])
            if i == j: continue
            for p in range(n):
                p_next = (p + 1) % n
                
                # Term for d_ij * x_ip * x_j(p+1)
                qubit1_idx = i * n + p
                qubit2_idx = j * n + p_next
                qubo[(qubit1_idx, qubit2_idx)] = qubo.get((qubit1_idx, qubit2_idx), 0) + dist
                
                # Symmetric term
                qubit1_idx_sym = j * n + p
                qubit2_idx_sym = i * n + p_next
                qubo[(qubit1_idx_sym, qubit2_idx_sym)] = qubo.get((qubit1_idx_sym, qubit2_idx_sym), 0) + dist
    return qubo


def create_qaoa_circuit(n_qubits: int, qubo: Dict[Tuple[int, int], float], beta: float, gamma: float) -> Circuit:
    """
    Creates a QAOA circuit from a QUBO formulation for p=1.
    Enhanced version matching quantum.ipynb implementation
    """
    circuit = Circuit()

    # Initial state: superposition
    circuit.h(range(n_qubits))

    # Cost Hamiltonian (from QUBO)
    for (i, j), coeff in qubo.items():
        if coeff == 0: continue
        if i == j:
            # Linear term: coeff * Z_i
            circuit.rz(i, 2 * gamma * coeff)
        else:
            # Quadratic term: coeff * Z_i * Z_j
            circuit.cnot(i, j)
            circuit.rz(j, 2 * gamma * coeff)
            circuit.cnot(i, j)

    # Mixer Hamiltonian
    circuit.rx(range(n_qubits), 2 * beta)

    return circuit


def process_qaoa_results(result: Any, cities: List[int], distance_matrix: np.ndarray) -> Dict[str, Any]:
    """
    Processes QAOA results to find the best valid TSP tour.
    Enhanced version matching quantum.ipynb implementation
    """
    n_cities = len(cities)
    counts = result.measurement_counts

    valid_solutions = {}

    for bitstring, count in counts.items():
        # Decode bitstring into a matrix representation
        tour_matrix = np.array([int(bit) for bit in bitstring]).reshape((n_cities, n_cities))
        
        # Check for validity: one '1' per row and one '1' per column
        is_valid = all(tour_matrix.sum(axis=0) == 1) and all(tour_matrix.sum(axis=1) == 1)

        if is_valid:
            # Convert matrix to route
            route = [-1] * n_cities
            # `i` is city index in `selected_cities`, `j` is position in tour
            for i in range(n_cities):
                for j in range(n_cities):
                    if tour_matrix[i, j] == 1:
                        route[j] = cities[i]
            
            if -1 in route: continue

            distance = calculate_route_distance(route, distance_matrix)
            route_tuple = tuple(route)
            
            # Store count for this valid tour
            if route_tuple not in valid_solutions:
                valid_solutions[route_tuple] = {'distance': distance, 'count': 0}
            valid_solutions[route_tuple]['count'] += count

    if not valid_solutions:
        return None  # No valid tour found

    # Find the valid tour with the lowest distance
    best_route_tuple = min(valid_solutions, key=lambda r: valid_solutions[r]['distance'])
    
    return {
        'route': list(best_route_tuple),
        'distance': valid_solutions[best_route_tuple]['distance']
    }


def calculate_route_distance(route: List[int], distance_matrix: np.ndarray) -> float:
    """
    Calculate total distance of a route
    Enhanced version matching quantum.ipynb implementation
    """
    if len(route) <= 1:
        return 0.0
    
    # The distance matrix for the subproblem has indices 0..n-1
    # The route contains the original city numbers. We need a mapping.
    city_to_idx = {city: i for i, city in enumerate(sorted(list(set(route))))}

    total_distance = 0.0
    for i in range(len(route)):
        current_city = route[i]
        next_city = route[(i + 1) % len(route)]
        
        idx_current = city_to_idx[current_city]
        idx_next = city_to_idx[next_city]

        total_distance += distance_matrix[idx_current, idx_next]
    
    return float(total_distance)