# GCP GKE with GCP Code Build

## Deploy

```bash
tofu -chdir=cluster/terraform init
tofu -chdir=cluster/terraform plan -out tfplan
tofu -chdir=cluster/terraform apply tfplan
```

Install [auth plugin](https://cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl#install_plugin)

Configure kubectl cli

```bash
CLUSTER_NAME=$(tofu output -json cluster | jq -r '.name')
REGION=$(tofu output -json cluster | jq -r '.region')
PROJECT_ID=$(tofu output -raw project)

gcloud container clusters get-credentials $CLUSTER_NAME --region $REGION --project $PROJECT_ID

kubectl get nodes -o wide
```

## Examples

Examples directory contains refrence files for different scenarios.

### Storage

[Fuse](https://cloud.google.com/storage/docs/cloud-storage-fuse/mount-bucket)

## REFERENCE

- [Official GKE modules](https://github.com/terraform-google-modules/terraform-google-kubernetes-engine)

## NOTES

- **Node auto-provisioning** is a mechanism of the cluster autoscaler. The cluster autoscaler only scales existing node pools. With node auto-provisioning enabled, the cluster autoscaler can create node pools automatically based on the specifications of unschedulable Pods.
