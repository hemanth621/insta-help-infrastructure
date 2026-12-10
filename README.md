# Insta Help V3 — local Terraform modules
Fresh dev deployment only. If V2 was applied, do not apply V3 over its state: resource addresses changed and require a reviewed state migration. Do not create a second stack with identical names.

Eight local modules; no registry modules. AWS provider still downloaded at init. Mumbai, two AZs, one NAT, two t3.large nodes, single-AZ PostgreSQL 16. Billable resources; set a budget first. RDS deletion skips final snapshot (dev only).

1. Create GitHub private repository and AWS OIDC role using GITHUB-ACTIONS.md and trust template. Provisioning permissions must be granted by your AWS administrator. Restrict role to this repository/main. Protect main.
2. Run bootstrap locally once (terraform init, plan, apply); save its local state securely. Reuse existing bucket if already bootstrapped. Set repository variables as described in guide. Choose a supported EKS version and your public IPv4 /32.
3. Push code including .github. Run workflow operation plan, review, then manually dispatch apply (replans; not a separate approval gate). Destroy-plan only previews deletion. GitHub runner uses AWS API, not Kubernetes API.
4. EKS creator admin is the OIDC role. For local kubectl, an authorized administrator must grant your IAM principal an EKS access entry and appropriate access policy. Use aws eks update-kubeconfig --region ap-south-1 --name insta-help-dev-eks.
5. RDS master secret is managed by RDS. Application secret is an empty container; populate securely, create least privilege database user, enable PostGIS and initialize schema before workloads. Never commit secrets. Pod Identity agent installed; application role associations, CSI, ALB controller, EBS CSI, Helm, ArgoCD and monitoring are subsequent work. CNI permissions are on node role for initial setup.

Validation: source and archive inspection only; run terraform init and validate in CI before plan. No AWS deployment performed.
