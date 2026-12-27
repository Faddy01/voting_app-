# Voting App on Amazon EKS

A multi-service voting application deployed to Kubernetes on AWS (EKS) with a GitHub Actions pipeline. This is a **bootcamp project** (Ironhack DevOps and Cloud, 2026). The application is based on the open-source Docker "example voting app"; my work in this repository is the containerization, the Kubernetes manifests, the EKS setup script and the CI/CD pipeline.

## How the app works

```
vote (Python/Flask) --> Redis --> worker (.NET) --> PostgreSQL --> result (Node.js)
```

A user votes in the `vote` web page, the vote goes into a Redis queue, the `worker` reads it and stores it in PostgreSQL, and the `result` page shows the live count.

## Architecture

```mermaid
flowchart LR
    U([User]) -->|HTTP| ING["NGINX Ingress"]
    ING -->|vote host| V["vote<br/>Python"]
    ING -->|result host| R["result<br/>Node.js"]
    V -->|push vote| RD[("Redis")]
    RD -->|read vote| W["worker<br/>.NET"]
    W -->|store vote| PG[("PostgreSQL")]
    PG -->|read counts| R
    SM["Prometheus<br/>ServiceMonitor"] -.->|scrapes| V

    classDef user fill:#fff3cd,stroke:#b8860b,color:#333
    classDef edge fill:#e0e7ff,stroke:#4f46e5,color:#1e1b4b
    classDef app fill:#dcfce7,stroke:#16a34a,color:#14532d
    classDef data fill:#fee2e2,stroke:#dc2626,color:#7f1d1d
    classDef mon fill:#f3f4f6,stroke:#6b7280,color:#374151,stroke-dasharray: 5 5
    class U user
    class ING edge
    class V,R,W app
    class RD,PG data
    class SM mon
```

The five components run as Deployments in one namespace (`vote-app`) on an Amazon EKS cluster. The Prometheus ServiceMonitor is a manifest only; the Prometheus installation it needs is not part of this repository.

## CI/CD flow

```mermaid
flowchart LR
    G["git push<br/>to main"] --> A["GitHub Actions"]
    A --> B["Build images<br/>vote, result, worker"]
    B --> D["Push to Docker Hub<br/>tag = commit SHA"]
    D --> K["kubectl apply<br/>to EKS"]
    K --> C["Check<br/>rollout status"]

    classDef step fill:#e0e7ff,stroke:#4f46e5,color:#1e1b4b
    classDef ok fill:#dcfce7,stroke:#16a34a,color:#14532d
    class G,A,B,D,K step
    class C ok
```

## What is in this repository

| Path | Content |
|------|---------|
| `vote/`, `result/`, `worker/` | The three services, each with its own Dockerfile |
| `docker-compose.yml` | Local run with Redis and PostgreSQL (development passwords only) |
| `k8s/` | Namespace, Deployments and Services for all five components, Ingress, cert-manager ClusterIssuer and Certificate (Let's Encrypt), and a Prometheus ServiceMonitor for the vote service |
| `k8s/create-eks-cluster.sh` | Script that creates the EKS cluster and node group with eksctl, and cleans up failed CloudFormation stacks |
| `k8s/cleanup.sh` | Removes the app namespace, containers and images again |
| `.github/workflows/deploy.yml` | Pipeline: build the three images, push them to Docker Hub tagged with the commit SHA, then deploy to EKS with kubectl and check the rollout |

## Known limits

- The app was deployed on AWS EKS and shown live (real votes, live results) in my bootcamp project presentation. No live demo is linked now, and I have not re-deployed it since.
- `k8s/ci-cd-pipeline.yml` is an earlier, unfinished draft (ECR based) and is not used. The working pipeline is `.github/workflows/deploy.yml`.
- The cluster name and region in the cluster script and in the pipeline differ, so check both before reusing them. The script also deletes failed CloudFormation stacks and releases unused Elastic IPs in the whole region.
- `k8s/ingress.yaml`, which the pipeline applies, serves plain HTTP on two host names; its TLS settings are commented out. `k8s/gateway.yaml` is an alternative Ingress with TLS that the pipeline does not apply, and the ClusterIssuer still has a placeholder email.
- PostgreSQL has no persistent volume, so votes are lost when its pod restarts.
- The `db-credentials` Secret is not in the repository. Create it before deploying:
  `kubectl create secret generic db-credentials -n vote-app --from-literal=POSTGRES_USER=... --from-literal=POSTGRES_PASSWORD=...`
- No automated tests. The ServiceMonitor needs a Prometheus installation (kube-prometheus-stack) and does not yet match the vote Service (no label or port name).

## Run locally

```
docker compose up --build
```

Then open the vote page at `http://localhost:5000` and the results at `http://localhost:5001`.

## Author

<div align="center">

### Fawad Ul Haq

Cloud and DevOps Engineer

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect-0A66C2?style=for-the-badge)](https://www.linkedin.com/in/fawad-ul-haq-9b80101b9)
[![GitHub](https://img.shields.io/badge/GitHub-Faddy01-181717?style=for-the-badge&logo=github)](https://github.com/Faddy01)

</div>
