#!/bin/bash
# Preparación única del clúster EKS "Cluster_perrito".
# Ejecutar en AWS CloudShell (o en un equipo con aws y kubectl) con las credenciales del lab activas.
# Es seguro repetirlo: si algo ya existe, lo deja como está.
set -euo pipefail

CLUSTER_NAME=Cluster_perrito
REGION=us-east-1

echo "== Conectando kubectl al clúster =="
aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$REGION"
kubectl get nodes

echo "== metrics-server (necesario para el autoescalado HPA) =="
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s

echo "== CloudWatch Container Insights (logs y métricas de pods) =="
aws eks create-addon --cluster-name "$CLUSTER_NAME" --region "$REGION" \
  --addon-name amazon-cloudwatch-observability --resolve-conflicts OVERWRITE \
  || echo "El add-on ya existe o no se pudo crear; se revisa su estado abajo"
aws eks wait addon-active --cluster-name "$CLUSTER_NAME" --region "$REGION" \
  --addon-name amazon-cloudwatch-observability

aws eks describe-addon --cluster-name "$CLUSTER_NAME" --region "$REGION" \
  --addon-name amazon-cloudwatch-observability --query 'addon.status' --output text

echo "Clúster listo para el pipeline"
