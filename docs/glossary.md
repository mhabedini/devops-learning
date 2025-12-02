# Glossary

This glossary defines key terms and concepts used throughout the DevOps project documentation.

## A

### Application
A software program designed to perform specific functions for users. In this project, we have Laravel (backend) and Next.js (frontend) applications.

### ArgoCD
A declarative, GitOps continuous delivery tool for Kubernetes. It automates the deployment of the desired application states to target environments.

### Artifact
A file or collection of files produced during the build process, such as Docker images, compiled binaries, or deployment manifests.

### Auto-scaling
The automatic adjustment of resource capacity based on demand. Kubernetes supports horizontal pod autoscaling and cluster autoscaling.

## B

### Blue-Green Deployment
A deployment strategy that maintains two identical production environments (blue and green). Only one environment serves live traffic at a time, allowing zero-downtime deployments.

### Build
The process of compiling source code and creating deployable artifacts, such as Docker images or compiled binaries.

## C

### CI/CD (Continuous Integration/Continuous Deployment)
Automated processes for integrating code changes, running tests, and deploying applications to production environments.

### ConfigMap
A Kubernetes object used to store non-confidential configuration data in key-value pairs that can be consumed by pods.

### Container
A lightweight, standalone, executable package that includes everything needed to run a piece of software, including code, runtime, system tools, and libraries.

### Container Registry
A storage and distribution service for container images, such as Docker Hub, GitLab Container Registry, or Amazon ECR.

### CronJob
A Kubernetes object that creates Jobs on a repeating schedule, similar to cron jobs in Linux.

## D

### DaemonSet
A Kubernetes object that ensures a copy of a pod runs on all (or some) nodes in the cluster.

### Deployment
A Kubernetes object that manages the desired state of your application, ensuring the correct number of pod replicas are running.

### Docker
A platform for developing, shipping, and running applications in containers.

### Docker Compose
A tool for defining and running multi-container Docker applications using YAML configuration files.

## E

### Environment
A specific configuration of infrastructure and applications, such as development, staging, or production.

### Environment Variables
Dynamic values that can affect the way running processes behave on a computer, typically used for configuration.

## G

### Git
A distributed version control system for tracking changes in source code during software development.

### GitOps
An operational framework that takes DevOps best practices used for application development and applies them to infrastructure automation, using Git as the single source of truth.

### Grafana
An open-source platform for monitoring and observability, used for creating dashboards and visualizing metrics.

## H

### Helm
A package manager for Kubernetes that helps you define, install, and upgrade complex Kubernetes applications.

### Horizontal Pod Autoscaler (HPA)
A Kubernetes feature that automatically scales the number of pods in a deployment based on observed CPU utilization or custom metrics.

### HTTP/HTTPS
Hypertext Transfer Protocol (Secure), the foundation of data communication on the World Wide Web.

## I

### Image
A snapshot of a container that includes the application code, runtime, system tools, libraries, and settings.

### Ingress
A Kubernetes object that manages external access to services in a cluster, typically HTTP/HTTPS traffic.

### Infrastructure as Code (IaC)
The practice of managing and provisioning infrastructure through code instead of manual processes.

## J

### Job
A Kubernetes object that creates one or more pods and ensures a specified number of them successfully terminate.

## K

### K3s
A lightweight, certified Kubernetes distribution designed for production workloads in resource-constrained environments.

### kubectl
The command-line tool for interacting with Kubernetes clusters.

### Kubernetes
An open-source container orchestration platform that automates the deployment, scaling, and management of containerized applications.

## L

### Loki
A horizontally-scalable, highly-available, multi-tenant log aggregation system inspired by Prometheus.

## M

### Manifest
A YAML or JSON file that describes a Kubernetes object, such as a pod, service, or deployment.

### Microservices
An architectural style that structures an application as a collection of loosely coupled, independently deployable services.

### Monitoring
The process of observing and checking the behavior and outputs of a system, typically using metrics, logs, and traces.

## N

### Namespace
A Kubernetes object that provides a mechanism for isolating groups of resources within a single cluster.

### Node
A worker machine in Kubernetes that runs containerized applications.

## O

### Observability
The ability to understand the internal state of a system by examining its outputs, including metrics, logs, and traces.

## P

### Persistent Volume (PV)
A Kubernetes object that represents a piece of storage in the cluster that has been provisioned by an administrator.

### Persistent Volume Claim (PVC)
A Kubernetes object that represents a request for storage by a user.

### Pod
The smallest deployable unit in Kubernetes, representing a single instance of a running process in your cluster.

### Port Forwarding
A technique that allows you to access a service running in a Kubernetes cluster from your local machine.

### Prometheus
An open-source monitoring and alerting toolkit originally built at SoundCloud, now a graduated project of the Cloud Native Computing Foundation.

## Q

### Quality Assurance (QA)
The process of ensuring that software meets specified requirements and is suitable for its intended purpose.

## R

### ReplicaSet
A Kubernetes object that ensures a specified number of pod replicas are running at any given time.

### Repository
A storage location for software packages, container images, or code repositories.

### Resource
In Kubernetes, any object that can be created and managed, such as pods, services, deployments, or configmaps.

### Rollback
The process of reverting to a previous version of an application or infrastructure configuration.

### Rolling Update
A deployment strategy that gradually replaces instances of the previous version of an application with instances of the new version.

## S

### Scaling
The process of adjusting the number of instances or resources allocated to an application based on demand.

### Secret
A Kubernetes object used to store sensitive information such as passwords, OAuth tokens, and SSH keys.

### Service
A Kubernetes object that provides a stable endpoint for accessing a set of pods.

### Service Mesh
A dedicated infrastructure layer that facilitates service-to-service communications between microservices using a proxy.

### StatefulSet
A Kubernetes object that manages the deployment and scaling of a set of pods with persistent storage and stable network identities.

### Storage Class
A Kubernetes object that describes the classes of storage available in a cluster.

## T

### Terraform
An open-source infrastructure as code tool that enables you to safely and predictably create, change, and improve infrastructure.

### TLS/SSL
Transport Layer Security/Secure Sockets Layer, cryptographic protocols designed to provide communications security over a computer network.

## V

### Vertical Pod Autoscaler (VPA)
A Kubernetes feature that automatically adjusts the CPU and memory reservations for pods based on historical usage.

### Volume
A directory containing data, accessible to containers in a pod.

## W

### Webhook
An HTTP callback that allows one system to notify another system of events in real-time.

### Workload
A Kubernetes object that runs containers on the cluster, such as Deployments, StatefulSets, DaemonSets, and Jobs.

## Additional Terms

### Blue-Green Deployment
A deployment strategy that maintains two identical production environments, allowing zero-downtime deployments by switching traffic between them.

### Canary Deployment
A deployment strategy where a new version is gradually rolled out to a small subset of users before being deployed to the entire infrastructure.

### Circuit Breaker
A design pattern used to detect failures and prevent the application from trying to perform operations that are likely to fail.

### Feature Flags
A technique that allows developers to toggle features on or off at runtime without deploying new code.

### Health Check
A mechanism to determine if a service is functioning correctly, typically using liveness and readiness probes.

### Immutable Infrastructure
An approach where infrastructure components are never modified after deployment, only replaced with new versions.

### Infrastructure as Code (IaC)
The practice of managing and provisioning infrastructure through machine-readable definition files rather than physical hardware configuration.

### Multi-tenancy
An architecture where a single instance of software serves multiple customers (tenants), with each tenant's data isolated and invisible to other tenants.

### Observability
The ability to understand the internal state of a system by examining its outputs, including metrics, logs, and traces.

### Policy as Code
The practice of managing and provisioning security policies through code, similar to infrastructure as code.

### Service Level Agreement (SLA)
A commitment between a service provider and a client regarding the expected level of service availability and performance.

### Service Level Objective (SLO)
A key element of a service level agreement that defines specific measurable characteristics of the service.

### Zero-Downtime Deployment
A deployment strategy that ensures applications remain available to users during the deployment process.