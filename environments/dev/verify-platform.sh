#!/usr/bin/env bash
# Called from environments/dev after a successful apply. Never print secret values.
set -euo pipefail
for tool in aws terraform jq kubectl helm; do command -v "$tool" >/dev/null; done
config=$(terraform output -json platform_verification)
cluster=$(jq -er .cluster <<<"$config")
region=$(jq -er .region <<<"$config")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export KUBECONFIG="$tmp/kubeconfig"
aws eks update-kubeconfig --region "$region" --name "$cluster" --kubeconfig "$KUBECONFIG"
kubectl wait --for=condition=Ready nodes --all --timeout=300s
kubectl get nodes -o name | grep -q '^node/'

verify_release() {
  local ns=$1 release=$2
  helm list --namespace "$ns" --deployed --filter "^$release$" -o json | jq -e 'length == 1' >/dev/null
  echo "Helm release deployed: $ns/$release"
}
rollout() {
  local ns=$1 workload=$2 selector
  kubectl -n "$ns" rollout status "$workload" --timeout=300s
  selector=$(kubectl -n "$ns" get "$workload" -o json | jq -er '.spec.selector.matchLabels | to_entries | map(.key + "=" + .value) | join(",") | select(length > 0)')
  kubectl -n "$ns" wait pod -l "$selector" --for=condition=Ready --timeout=180s
}
verify_release kube-system secrets-store-csi-driver
verify_release kube-system secrets-provider-aws
rollout kube-system daemonset/secrets-store-csi-driver
rollout kube-system daemonset/secrets-provider-aws
rollout kube-system daemonset/eks-pod-identity-agent
kubectl get csidriver secrets-store.csi.k8s.io -o json | jq -e 'any(.spec.tokenRequests[]; .audience == "pods.eks.amazonaws.com")' >/dev/null
kubectl wait crd/secretproviderclasses.secrets-store.csi.x-k8s.io --for=condition=Established --timeout=60s
if jq -e .alb <<<"$config" >/dev/null; then
  verify_release kube-system aws-load-balancer-controller
  rollout kube-system deployment/aws-load-balancer-controller
  kubectl get ingressclass alb -o json | jq -e '.spec.controller == "ingress.k8s.aws/alb"' >/dev/null
fi
if jq -e .dns <<<"$config" >/dev/null; then
  verify_release kube-system external-dns
  rollout kube-system deployment/external-dns
fi
verify_release argocd argocd
for component in server repo-server applicationset-controller; do
  rollout argocd "deployment/argocd-$component"
done
rollout argocd statefulset/argocd-application-controller
kubectl -n argocd get service argocd-server -o json | jq -e '.spec.type == "ClusterIP"' >/dev/null

# The application service account is created later by GitOps. Check its AWS binding now.
for key in $(jq -r '.associations | keys[]' <<<"$config"); do
  binding=$(jq -c --arg key "$key" '.associations[$key]' <<<"$config")
  ns=$(jq -er .namespace <<<"$binding")
  sa=$(jq -er .account <<<"$binding")
  role=$(jq -er .role <<<"$binding")
  id=$(aws eks list-pod-identity-associations --region "$region" --cluster-name "$cluster" --namespace "$ns" --service-account "$sa" --query 'associations[0].associationId' --output text)
  actual=$(aws eks describe-pod-identity-association --region "$region" --cluster-name "$cluster" --association-id "$id" --query association.roleArn --output text)
  [[ "$actual" == "$role" ]] || { echo "Unexpected Pod Identity role for $ns/$sa"; exit 1; }
  echo "Verified Pod Identity: $ns/$sa"
done
echo "Platform checks passed for $cluster in $region"
