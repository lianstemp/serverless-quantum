# Serverless Quantum TSP

This repo contains:
- Infrastructure (Terraform) for S3, IAM, Lambda, and API Gateway
- Dataset tools in `dataset/` to generate the TSP matrix
- A quick comparison script in `comparison/`
- `quantum.ipynb` to explore the quantum flow used by the Lambda

Keep it simple: generate the dataset first, deploy infra, get the API endpoints and key, and test.

## Dataset
Generate or regenerate the dataset; run this before Terraform so the files exist:

```fish
cd dataset
python3 dataset-generator.py
```
Outputs: `tsp_10000_dataset.npz` and `tsp_10000_heatmap.png` in the same folder.

Example heatmap (preview):

![TSP 10k distance heatmap (sample)](dataset/tsp_10000_heatmap.png)

## Infra (Terraform)
From the repo root:

```fish
cd terraform
terraform init
terraform validate
terraform plan -out tfplan
terraform apply -auto-approve
```

## Outputs
After apply, show the useful URLs, ARNs, and API key:

```fish
terraform output
```
Pay attention to:
- `api_gateway_invoke_url`
- `quantum_endpoint_url`
- `classical_endpoint_url`
- `api_key_value` (required to call the endpoints)

## Change variables
Defaults live in `terraform/variables.tf`. Override with a `terraform.tfvars` file or via CLI, for example:

```fish
terraform apply -auto-approve \
  -var "aws_region=us-east-1" \
  -var "bucket_name=quantum-serverless-demo-results"
```

## Destroy
Clean up all resources:

```fish
cd terraform
terraform destroy -auto-approve
```

Note: Terraform expects the dataset files referenced in `variables.tf` to exist (see `dataset/`).

## Local exploration
- `quantum.ipynb` mirrors the logic used by the `lambda-quantum` function in a notebook form, making it easier to visualize and test the QAOA/QUBO flow locally.

## Comparison
Run a small client-side comparison (optional):

```fish
cd comparison
# optional: create a venv and install deps
python3 -m venv .venv; source .venv/bin/activate
pip install -r requirements.txt
python3 comparison.py
```
