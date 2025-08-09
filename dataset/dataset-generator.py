import random
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

def generate_city_names(n):
    return np.array([f"City_{i}" for i in range(n)])

def generate_distance_matrix(n, max_distance=1000):
    matrix = np.zeros((n, n), dtype=np.int32)
    for i in range(n):
        for j in range(i + 1, n):
            d = random.randint(1, max_distance)
            matrix[i][j] = d
            matrix[j][i] = d
    return matrix

def generate_heatmap(matrix, output_image, sample_size=200):
    # Ambil potongan kecil saja untuk visualisasi
    if sample_size < matrix.shape[0]:
        sampled = matrix[:sample_size, :sample_size]
    else:
        sampled = matrix
    
    plt.figure(figsize=(10, 8))
    sns.heatmap(sampled, cmap='viridis', cbar=True, xticklabels=False, yticklabels=False)
    plt.title(f"TSP Distance Matrix Heatmap ({sample_size}x{sample_size})")
    plt.tight_layout()
    plt.savefig(output_image, dpi=300)
    plt.close()
    print(f"📸 Saved preview heatmap: {output_image}")

# ⚙️ Parameter
NUM_CITIES = 10_000
MAX_DISTANCE = 5000
OUTPUT_FILE = "tsp_10000_dataset.npz"
IMAGE_FILE = "tsp_10000_heatmap.png"
HEATMAP_SAMPLE_SIZE = 200  # Visualisasikan 200 kota pertama

# 🚀 Eksekusi
print("Generating city names...")
cities = generate_city_names(NUM_CITIES)

print("Generating distance matrix... (this may take a few minutes)")
matrix = generate_distance_matrix(NUM_CITIES, max_distance=MAX_DISTANCE)

print(f"Saving all data to single file: {OUTPUT_FILE}")
np.savez_compressed(OUTPUT_FILE, cities=cities, distances=matrix)

print("Generating heatmap image for preview...")
generate_heatmap(matrix, IMAGE_FILE, sample_size=HEATMAP_SAMPLE_SIZE)

print("✅ Done: Dataset + image saved.")
