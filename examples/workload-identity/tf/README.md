# GCP Google Kubernetes Engine GKE Workload Identity

## Introduction

1. Create GCP IAM Service Account
2. Add IAM Roles to GCP IAM Service Account (add-iam-policy-binding)
3. Create Kubernetes Namespace
4. Create Kubernetes Service Account
5. Associate GCP IAM Service Account with Kubernetes Service Account (gcloud iam service-accounts add-iam-policy-binding)
6. Annotate Kubernetes Service Account with GCP IAM SA email Address (kubectl annotate serviceaccount)
7. Create a Sample App with and without Kubernetes Service Account
8. Test Workload Identity in GKE Cluster

## Verify if Workload Identity Setting is enabled for GKE Cluster

- Go to Kubernetes Engine -> Clusters -> standard-cluster-private-1 -> DETAILS Tab
- In Security -> Workload Identity -> SHOULD BE IN ENABLED STATE

## Create GCP IAM Service Account

```t
# List IAM Service Accounts
gcloud iam service-accounts list

# List Google Cloud Projects
gcloud projects list
Observation:
1. Get the PROJECT_ID for your current project
2. Replace GSA_PROJECT_ID with PROJECT_ID for your current project

# Create GCP IAM Service Account
gcloud iam service-accounts create GSA_NAME --project=GSA_PROJECT_ID
GSA_NAME: the name of the new IAM service account.
GSA_PROJECT_ID: the project ID of the Google Cloud project for your IAM service account.
GSA_PROJECT==PROJECT_ID

# Replace GSA_NAME and GSA_PROJECT
gcloud iam service-accounts create wid-gcpiam-sa --project=demo123

# List IAM Service Accounts
gcloud iam service-accounts list
```

## Add IAM Roles to GCP IAM Service Account

- We are giving `"roles/compute.viewer"` permissions to IAM Service Account.
- From Kubernetes Pod, we are going to list the compute instances.
- With the help of the `Google IAM Service account` and `Kubernetes Service Account`, access for Kubernetes Pod from GKE cluster should be successful for listing the google computing instances.

```t
# Add IAM Roles to GCP IAM Service Account
gcloud projects add-iam-policy-binding PROJECT_ID \
    --member "serviceAccount:GSA_NAME@GSA_PROJECT_ID.iam.gserviceaccount.com" \
    --role "ROLE_NAME"
PROJECT_ID: your Google Cloud project ID.
GSA_NAME: the name of your IAM service account.
GSA_PROJECT_ID: the project ID of the Google Cloud project of your IAM service account.
GSA_PROJECT_ID==PROJECT_ID
ROLE_NAME: the IAM role to assign to your service account, like roles/spanner.viewer.

# Replace PROJECT_ID, GSA_NAME, GSA_PROJECT_ID, ROLE_NAME
gcloud projects add-iam-policy-binding demo123 \
    --member "serviceAccount:wid-gcpiam-sa@demo123.iam.gserviceaccount.com" \
    --role "roles/compute.viewer"
```

## Create Kubernetes Namepsace and Service Account

```t
# Create Kubernetes Namespace
kubectl create namespace <NAMESPACE>
kubectl create namespace wid-kns

# Create Service Account
kubectl create serviceaccount <KSA_NAME>  --namespace <NAMESPACE>
kubectl create serviceaccount wid-ksa  --namespace wid-kns
```

## Associate GCP IAM Service Account with Kubernetes Service Account

- Allow the Kubernetes service account to impersonate the IAM service account by adding an IAM policy binding between the two service accounts.
- This binding allows the Kubernetes service account to act as the IAM service account.

```t
# Associate GCP IAM Service Account with Kubernetes Service Account
gcloud iam service-accounts add-iam-policy-binding GSA_NAME@GSA_PROJECT_ID.iam.gserviceaccount.com \
    --role roles/iam.workloadIdentityUser \
    --member "serviceAccount:PROJECT_ID.svc.id.goog[NAMESPACE/KSA_NAME]"

# Replace GSA_NAME, GSA_PROJECT_ID, PROJECT_ID, NAMESPACE, KSA_NAME
gcloud iam service-accounts add-iam-policy-binding wid-gcpiam-sa@demo123.iam.gserviceaccount.com \
    --role roles/iam.workloadIdentityUser \
    --member "serviceAccount:demo123.svc.id.goog[wid-kns/wid-ksa]"
```

## Annotate Kubernetes Service Account with GCP IAM SA email Address

- Annotate the Kubernetes service account with the email address of the IAM service account.

```t
# Annotate Kubernetes Service Account with GCP IAM SA email Address
kubectl annotate serviceaccount KSA_NAME \
    --namespace NAMESPACE \
    iam.gke.io/gcp-service-account=GSA_NAME@GSA_PROJECT_ID.iam.gserviceaccount.com

# Replace KSA_NAME, NAMESPACE, GSA_NAME, GSA_PROJECT_ID
kubectl annotate serviceaccount wid-ksa \
    --namespace wid-kns \
    iam.gke.io/gcp-service-account=wid-gcpiam-sa@demo123.iam.gserviceaccount.com

# Describe Kubernetes Service Account
kubectl describe sa wid-ksa -n wid-kns
```

## Verify from Workload Identity without Service Account Pod

```t
# Connect to Pod
kubectl -n wid-kns exec -it wid-demo-without-sa -- /bin/bash

# Default Service Account Pod is using currently
gcloud auth list
Observation: It chose the default account

## Sample Output
root@wid-demo-without-sa:/# gcloud auth list
    Credentialed Accounts
ACTIVE  ACCOUNT
*       demo123.svc.id.goog

To set the active account, run:
    $ gcloud config set account `ACCOUNT`

root@wid-demo-without-sa:/#


# List Compute Instances from workload-identity-demo pod
gcloud compute instances list

## Sample Output
root@wid-demo-without-sa:/# gcloud compute instances list
ERROR: (gcloud.compute.instances.list) Some requests did not succeed:
 - Request had invalid authentication credentials. Expected OAuth 2 access token, login cookie or other valid authentication credential. See https://developers.google.com/identity/sign-in/web/devconsole-project.

root@wid-demo-without-sa:/#

# Exit the container terminal
exit
```

## Verify from Workload Identity with Service Account Pod

```t
# Connect to Pod
kubectl -n wid-kns exec -it wid-demo-with-sa -- /bin/bash

# Default Service Account Pod is using currently
gcloud auth list

## Sample Output
root@wid-demo-with-sa:/# gcloud auth list
                 Credentialed Accounts
ACTIVE  ACCOUNT
*       wid-gcpiam-sa@demo123.iam.gserviceaccount.com

To set the active account, run:
    $ gcloud config set account `ACCOUNT`

# List Compute Instances from workload-identity-demo pod
gcloud compute instances list
```

## Negative Usecase: Test access to Cloud DNS Record Sets

```t
# gcloud list DNS Records
gcloud dns record-sets list --zone=example-com
Observation:
1. GCP IAM Service Account "wid-gcpiam-sa@demo123.iam.gserviceaccount.com" doesnt have roles assigned related to Cloud DNS so we got HTTP 403

## Sample Output
ERROR: (gcloud.dns.record-sets.list) HTTPError 403: Forbidden
```

## Give Cloud DNS Admin Role for GCP IAM Servic Account wid-gcpiam-sa

```t
# Add IAM Roles to GCP IAM Service Account
gcloud projects add-iam-policy-binding PROJECT_ID \
    --member "serviceAccount:GSA_NAME@GSA_PROJECT.iam.gserviceaccount.com" \
    --role "ROLE_NAME"
PROJECT_ID: your Google Cloud project ID.
GSA_NAME: the name of your IAM service account.
GSA_PROJECT: the project ID of the Google Cloud project of your IAM service account.
ROLE_NAME: the IAM role to assign to your service account, like roles/spanner.viewer.
GSA_PROJECT==PROJECT_ID

# Replace PROJECT_ID, GSA_NAME, GSA_PROJECT, ROLE_NAME
gcloud projects add-iam-policy-binding demo123 \
    --member "serviceAccount:wid-gcpiam-sa@demo123.iam.gserviceaccount.com" \
    --role "roles/dns.admin"
```

## Verify from Workload Identity with Service Account

```t
# Connect to Pod
kubectl -n wid-kns exec -it wid-demo-with-sa -- /bin/bash

# List Cloud DNS Record Sets
gcloud dns record-sets list --zone=example-com

### Sample Output
NAME                         TYPE  TTL    DATA
example.com.        NS    21600  ns-cloud-a1.googledomains.com.,ns-cloud-a2.googledomains.com.,ns-cloud-a3.googledomains.com.,ns-cloud-a4.googledomains.com.
example.com.        SOA   21600  ns-cloud-a1.googledomains.com. cloud-dns-hostmaster.google.com. 1 21600 3600 259200 300
demo1.example.com.  A     300    34.120.32.120
root@wid-demo-with-sa:/#

# List Compute Instances from workload-identity-demo pod
gcloud compute instances list
```

## References

- [GKE - Use Workload Identity](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity)
