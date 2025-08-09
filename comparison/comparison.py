import os
import json
import asyncio
import aiohttp
import time
from typing import Dict, Any, Optional
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

class TSPComparison:
    def __init__(self):
        """Initialize TSP comparison with environment variables"""
        self.base_url = os.getenv('API_BASE_URL')
        self.api_key = os.getenv('API_KEY')
        
        # Construct endpoint URLs
        self.quantum_url = f"{self.base_url}/quantum"
        self.classical_url = f"{self.base_url}/classical"
        
        # Validate required environment variables
        self._validate_env_vars()
    
    def _validate_env_vars(self):
        """Validate that all required environment variables are set"""
        required_vars = {
            'API_BASE_URL': self.base_url,
            'API_KEY': self.api_key
        }
        
        missing_vars = [var for var, value in required_vars.items() if not value]
        
        if missing_vars:
            raise ValueError(f"Missing required environment variables: {', '.join(missing_vars)}")
    
    async def call_quantum_api(self, cities: list) -> Dict[str, Any]:
        """Call quantum TSP API"""
        headers = {
            'Content-Type': 'application/json',
            'x-api-key': self.api_key
        }
        
        payload = {
            'cities': cities
        }
        
        async with aiohttp.ClientSession() as session:
            try:
                start_time = time.time()
                async with session.post(
                    self.quantum_url,
                    json=payload,
                    headers=headers,
                    timeout=aiohttp.ClientTimeout(total=300)  # 5 minute timeout
                ) as response:
                    api_call_time = time.time() - start_time
                    
                    if response.status == 200:
                        result = await response.json()
                        result['api_call_time'] = api_call_time
                        result['status'] = 'success'
                        return result
                    else:
                        error_text = await response.text()
                        return {
                            'status': 'error',
                            'error': f'HTTP {response.status}: {error_text}',
                            'api_call_time': api_call_time
                        }
            except asyncio.TimeoutError:
                return {
                    'status': 'error',
                    'error': 'Request timeout (300s)',
                    'api_call_time': 300
                }
            except Exception as e:
                return {
                    'status': 'error',
                    'error': str(e),
                    'api_call_time': time.time() - start_time
                }
    
    async def call_classical_api(self, cities: list) -> Dict[str, Any]:
        """Call classical TSP API"""
        headers = {
            'Content-Type': 'application/json',
            'x-api-key': self.api_key
        }
        
        payload = {
            'cities': cities
        }
        
        async with aiohttp.ClientSession() as session:
            try:
                start_time = time.time()
                async with session.post(
                    self.classical_url,
                    json=payload,
                    headers=headers,
                    timeout=aiohttp.ClientTimeout(total=300)  # 5 minute timeout
                ) as response:
                    api_call_time = time.time() - start_time
                    
                    if response.status == 200:
                        result = await response.json()
                        result['api_call_time'] = api_call_time
                        result['status'] = 'success'
                        return result
                    else:
                        error_text = await response.text()
                        return {
                            'status': 'error',
                            'error': f'HTTP {response.status}: {error_text}',
                            'api_call_time': api_call_time
                        }
            except asyncio.TimeoutError:
                return {
                    'status': 'error',
                    'error': 'Request timeout (300s)',
                    'api_call_time': 300
                }
            except Exception as e:
                return {
                    'status': 'error',
                    'error': str(e),
                    'api_call_time': time.time() - start_time
                }
    
    async def run_parallel_comparison(self, cities: list) -> Dict[str, Any]:
        """Run both quantum and classical TSP solvers in parallel"""
        print(f"Starting parallel TSP comparison for cities: {cities}")
        print("=" * 60)
        
        # Run both APIs in parallel
        start_time = time.time()
        quantum_task = asyncio.create_task(self.call_quantum_api(cities))
        classical_task = asyncio.create_task(self.call_classical_api(cities))
        
        quantum_result, classical_result = await asyncio.gather(
            quantum_task, classical_task, return_exceptions=True
        )
        
        total_time = time.time() - start_time
        
        # Handle exceptions
        if isinstance(quantum_result, Exception):
            quantum_result = {
                'status': 'error',
                'error': str(quantum_result),
                'api_call_time': 0
            }
        
        if isinstance(classical_result, Exception):
            classical_result = {
                'status': 'error',
                'error': str(classical_result),
                'api_call_time': 0
            }
        
        return {
            'cities': cities,
            'quantum_result': quantum_result,
            'classical_result': classical_result,
            'total_parallel_time': total_time,
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S')
        }
    
    def print_results(self, comparison_result: Dict[str, Any]):
        """Print formatted comparison results"""
        print("\n" + "=" * 80)
        print("TSP SOLVER COMPARISON RESULTS")
        print("=" * 80)
        print(f"Cities: {comparison_result['cities']}")
        print(f"Timestamp: {comparison_result['timestamp']}")
        print(f"Total Parallel Execution Time: {comparison_result['total_parallel_time']:.2f}s")
        print()
        
        # Quantum Results
        print("QUANTUM SOLVER RESULTS:")
        print("-" * 40)
        quantum = comparison_result['quantum_result']
        if quantum['status'] == 'success':
            print(f"✅ Status: SUCCESS")
            print(f"   Method: {quantum.get('method', 'N/A')}")
            print(f"   Solver: {quantum.get('solver', 'N/A')}")
            print(f"   Optimal Route: {quantum.get('optimal_route', 'N/A')}")
            print(f"   Total Distance: {quantum.get('total_distance', 'N/A')}")
            print(f"   Execution Time: {quantum.get('execution_time', 'N/A')}s")
            print(f"   API Call Time: {quantum.get('api_call_time', 'N/A'):.2f}s")
            
            # Algorithm details
            if 'algorithm_details' in quantum:
                details = quantum['algorithm_details']
                print(f"   Algorithm: {details.get('algorithm', 'N/A')}")
                print(f"   Quantum Device: {quantum.get('quantum_device', 'N/A')}")
                print(f"   Circuit Depth: {details.get('circuit_depth', 'N/A')}")
                print(f"   Shots: {details.get('shots', 'N/A')}")
                print(f"   Qubits Used: {details.get('num_qubits', 'N/A')}")
                print(f"   QAOA Params: {details.get('qaoa_params', 'N/A')}")
                if details.get('warning'):
                    print(f"   ⚠️  Warning: {details['warning']}")
        else:
            print(f"❌ Status: ERROR")
            print(f"   Error: {quantum.get('error', 'Unknown error')}")
            print(f"   API Call Time: {quantum.get('api_call_time', 'N/A'):.2f}s")
        
        print()
        
        # Classical Results
        print("CLASSICAL SOLVER RESULTS:")
        print("-" * 40)
        classical = comparison_result['classical_result']
        if classical['status'] == 'success':
            print(f"✅ Status: SUCCESS")
            print(f"   Method: {classical.get('method', 'N/A')}")
            print(f"   Solver: {classical.get('solver', 'N/A')}")
            print(f"   Optimal Route: {classical.get('optimal_route', 'N/A')}")
            print(f"   Total Distance: {classical.get('total_distance', 'N/A')}")
            print(f"   Execution Time: {classical.get('execution_time', 'N/A')}s")
            print(f"   API Call Time: {classical.get('api_call_time', 'N/A'):.2f}s")
            
            # Algorithm details
            if 'algorithm_details' in classical:
                details = classical['algorithm_details']
                print(f"   Techniques: {', '.join(details.get('techniques_used', []))}")
                print(f"   GA Generations: {details.get('genetic_algorithm_generations', 'N/A')}")
                print(f"   2-opt Swaps: {details.get('two_opt_swaps', 'N/A')}")
                print(f"   Improvement: {details.get('improvement_percentage', 'N/A')}%")
        else:
            print(f"❌ Status: ERROR")
            print(f"   Error: {classical.get('error', 'Unknown error')}")
            print(f"   API Call Time: {classical.get('api_call_time', 'N/A'):.2f}s")
        
        print()
        
        # Comparison Summary
        print("COMPARISON SUMMARY:")
        print("-" * 40)
        if (quantum['status'] == 'success' and classical['status'] == 'success'):
            q_distance = quantum.get('total_distance', float('inf'))
            c_distance = classical.get('total_distance', float('inf'))
            q_time = quantum.get('execution_time', 0)
            c_time = classical.get('execution_time', 0)
            
            if q_distance < c_distance:
                print(f"🏆 Best Solution: QUANTUM (distance: {q_distance})")
                improvement = ((c_distance - q_distance) / c_distance) * 100
                print(f"   Quantum found {improvement:.2f}% better solution")
            elif c_distance < q_distance:
                print(f"🏆 Best Solution: CLASSICAL (distance: {c_distance})")
                improvement = ((q_distance - c_distance) / q_distance) * 100
                print(f"   Classical found {improvement:.2f}% better solution")
            else:
                print(f"🤝 Both methods found the same optimal solution: {q_distance}")
            
            print(f"⏱️  Speed Comparison:")
            print(f"   Quantum: {q_time:.3f}s")
            print(f"   Classical: {c_time:.3f}s")
            if q_time < c_time:
                speedup = c_time / q_time
                print(f"   Quantum was {speedup:.2f}x faster")
            else:
                speedup = q_time / c_time
                print(f"   Classical was {speedup:.2f}x faster")
        else:
            print("⚠️  Cannot compare - one or both methods failed")
        
        print("=" * 80)


async def main():
    """Main function to run the TSP comparison"""
    try:
        # Initialize comparison
        tsp_comparison = TSPComparison()
        
        # Define test case: 4 cities as requested
        cities = [0, 1, 2, 3]
        
        print("TSP Solver Parallel Comparison")
        print("=" * 60)
        print(f"Testing with {len(cities)} cities: {cities}")
        print(f"Quantum API: {tsp_comparison.quantum_url}")
        print(f"Classical API: {tsp_comparison.classical_url}")
        print()
        
        # Run parallel comparison
        result = await tsp_comparison.run_parallel_comparison(cities)
        
        # Print results
        tsp_comparison.print_results(result)
        
        # Save results to file
        output_file = f"comparison_results_{int(time.time())}.json"
        with open(output_file, 'w') as f:
            json.dump(result, f, indent=2)
        
        print(f"\n📁 Results saved to: {output_file}")
        
    except ValueError as e:
        print(f"❌ Configuration Error: {e}")
        print("\nPlease check your .env file and ensure all required variables are set.")
    except Exception as e:
        print(f"❌ Unexpected Error: {e}")


if __name__ == "__main__":
    asyncio.run(main())