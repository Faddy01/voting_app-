# Voting App on Amazon EKS

A multi-service voting application deployed to Kubernetes on AWS (EKS) with a GitHub Actions pipeline. This is a **bootcamp project** (Ironhack DevOps and Cloud, 2026). The application is based on the open-source Docker "example voting app"; my work in this repository is the containerization, the Kubernetes manifests, the EKS setup script and the CI/CD pipeline.

## How the app works

```
vote (Python/Flask) --> Redis --> worker (.NET) --> PostgreSQL --> result (Node.js)
```

A user votes in the `vote` web page, the vote goes into a Redis queue, the `worker` reads it and stores it in PostgreSQL, and the `result` page shows the live count.

## What is in this repository

| Path | Content |
|------|---------|
| `vote/`, `result/`, `worker/` | The three services, each with its own Dockerfile |
| `docker-compose.yml` | Local run with Redis and PostgreSQL (development passwords only) |
| `k8s/` | Namespace, Deployments and Services for all five components, Ingress, cert-manager ClusterIssuer and Certificate (Let's Encrypt), and a Prometheus ServiceMonitor for the vote service |
| `k8s/create-eks-cluster.sh` | Script that creates the EKS cluster and node group with eksctl, and cleans up failed CloudFormation stacks |
| `.github/workflows/deploy.yml` | Pipeline: build the three images, push them to Docker Hub tagged with the commit SHA, then deploy to EKS with kubectl and check the rollout |

## Known limits

- The app was deployed on AWS EKS and shown live (real votes, live results) in my bootcamp project presentation. No live demo is linked now, and I have not re-deployed it since.
- `k8s/ci-cd-pipeline.yml` is an earlier, unfinished draft (ECR based) and is not used. The working pipeline is `.github/workflows/deploy.yml`.
- The cluster name and region in the cluster script and in the pipeline differ, so check both before reusing them.
- No automated tests. The Prometheus ServiceMonitor expects a Prometheus installation (kube-prometheus-stack) that is not part of this repository.

## Run locally

```
docker compose up --build
```

The `vote` and `result` services have no published ports in the compose file yet, so add port mappings (for example `5000:80` and `5001:80`) before opening them in a browser. I have not re-tested this step in this review.

## Author

Fawad Ul Haq, Cloud and DevOps Engineer. [GitHub](https://github.com/Faddy01) · [LinkedIn](https://www.linkedin.com/in/fawad-ul-haq-9b80101b9)
