# GKE Storage with GCP Cloud SQL

## MySQL Private Instance

Use GCP Cloud SQL MySQL DB for GKE Workloads

### Create Private Service Connection to Google Managed Services from our VPC Network

#### Create ALLOCATED IP RANGES FOR SERVICES

- Go to VPC Networks -> default -> PRIVATE SERVICE CONNECTION -> ALLOCATED IP RANGES FOR SERVICES
- Click on **ALLOCATE IP RANGE**
- **Name:** google-managed-services-default
  - name must always start with `google-managed-services-` and better be as `google-managed-services-<VPC-NAME>`
- **Description:** google-managed-services-default
- **IP Range:** Automatic
- **Prefix Length:** 16
- Click on **ALLOCATE**

#### Create PRIVATE CONNECTIONS TO SERVICES

- Delete existing connection if any present `servicenetworking-googleapis-com`
- Click on **CREATE CONNECTION**
- **Connected Service Provider:** Google Cloud Platform
- **Connection Name:** servicenetworking-googleapis-com (DEFAULT POPULATED CANNOT CHANGE)
- **Assigned IP Allocation:** google-managed-services-default
- Click on **CONNECT**

### Create Google Cloud SQL MySQL Instance

- Go to SQL -> Choose MySQL
- **Instance ID:** ums-db-private-instance
- **Password:** P@ssw0rd
- **Database Version:** MYSQL 8.0
- **Choose a configuration to start with:** Development
- **Choose region and zonal availability**
  - **Region:** US-central1(IOWA)
  - **Zonal availability:** Single Zone
  - **Primary Zone:** us-central1-c
- **Customize your instance**
  - **Machine Type:** LightWeight (1 vCPU, 3.75GB)
  - **Storage Type:** HDD
  - **Storage Capacity:** 10GB
  - **Enable automatic storage increases:** CHECKED
  - **Instance IP Assignment:**
    - **Private IP:** CHECKED
      - **Associated networking:** default
      - **MESSAGE:** Private services access connection for network default has been successfully created. You will now be able to use the same network across all your project's managed services. If you would like to change this connection, please visit the Networking page.
      - **Allocated IP range (optional):** google-managed-services-default
    - **Public IP:** UNCHECKED
  - **Authorized networks:** NOT ADDED ANYTHING
- **Data Protection**
  - **Automatic Backups:** UNCHECKED
- **Instance deletion protection:** UNCHECKED
- **Maintenance:** Leave to defaults
- **Flags:** Leave to defaults
- **Labels:** Leave to defaults
- Click on **CREATE INSTANCE**

### Create DB Schema webappdb

- Go to SQL ->  ums-db-public-instance -> Databases -> **CREATE DATABASE**
- **Database Name:** webappdb
- **Character set:** utf8
- **Collation:** Default collation
- Click on **CREATE**

### Private External Name example

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mysql-externalname-private
spec:
  type: ExternalName
  externalName: 10.80.0.5  # mysql.prod.internal.company.com
```

## MySQL Public Instance

### Public External Name example

```yaml
apiVersion: v1
kind: Service
metadata:
  name: mysql-externalname-public
spec:
  type: ExternalName
  externalName: 36.237.80.150
```

App will connect with service name `mysql-externalname-service` to database

Wihout External Name App will connect to db private ip address
