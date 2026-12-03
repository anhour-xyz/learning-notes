## Cloud fundamentals

- **IaaS, PaaS, and SaaS.** With infrastructure as a service, you manage much of the software stack on rented infrastructure. With a managed application platform, the provider runs more of the runtime and infrastructure. With SaaS, users consume a finished application. Ask who patches the OS, backs up data, and maintains the application.

<br>

- **Regions and availability zones.** A region is a geographic area. Availability zones are separate failure domains inside a region. Multiple zones help with a zonal outage. A regional outage requires a regional recovery strategy.

<br>

- **Vertical and horizontal scaling.** Vertical scaling makes one machine larger. Horizontal scaling adds replicas. Stateless application replicas are easier to scale horizontally because any healthy replica can handle a request. Test for shared bottlenecks such as database connections.

<br>

- **Storage models.** Block storage provides disk-like volumes, file storage exposes a shared filesystem, and object storage provides API access to whole objects by key. Choose based on access patterns, latency, and sharing requirements.

<br>

- **Network path.** DNS resolves a name. A client connects to a destination address and port, negotiates TLS for HTTPS, and sends a request. A load balancer routes it to a healthy target. A route determines where traffic goes, and firewall rules determine whether it is allowed. [Network study notes](../Network/README.md)

## Linux

### Processes, files, and permissions

| Concept | What to understand | Practice commands |
| --- | --- | --- |
| Processes | A process has a PID, parent PID, environment, and exit status. SIGTERM requests graceful shutdown. SIGKILL stops the process immediately. | `ps -ef`, `top`, `kill -TERM PID` |
| Services | On a systemd host, service units define how daemons start, stop, and restart. The journal records service events. | `systemctl status SERVICE`, `journalctl -u SERVICE -n 50` |
| Permissions | User, group, and others each have read, write, and execute bits. Directory execute permission allows traversal. | `id`, `ls -l`, `chmod 640 FILE` |
| Filesystems | A mount attaches a filesystem to a directory. A disk can run out of space or inodes. | `lsblk`, `df -h`, `df -i`, `du -sh DIRECTORY` |
| Memory and CPU | High load can reflect CPU contention or I/O waits. Use several signals before deciding what to scale. | `uptime`, `free -h`, `vmstat 1 5` |
| Networking | A listening socket has a local address and port. A process bound to loopback is reachable only from its own network namespace. | `ip addr`, `ip route`, `ss -ltn`, `getent hosts HOST` |


<br>

## Bash and shell


Example health check with an optional URL argument:

```bash
#!/usr/bin/env bash
set -u

url="${1:-http://127.0.0.1:8080/}"
if curl --fail --silent --show-error --max-time 5 --output /dev/null "$url"; then
    printf 'Healthy: %s\n' "$url"
else
    printf 'Health check failed: %s\n' "$url" >&2
    exit 1
fi
```

<br>

## Docker

### Image, Container

### Commands

```
docker ps

docker run [imageName]

docker start [containerName]

docker stop [containerName]

docker kill [containerName]

docker rm [containerName]

docker compose up -d

```

**Docker Compose File Example**

```
services:
    redis: 
        images: "redis:alpine"
        ports:
            -6379
```

<br>

## Kubernetes

### Reconcilation Loop

Controllers continuously observe the cluster's actual state and compare with desired state, and do selh-healing.

### Control Plane

1. API Server: hangle all REST API Requests, authentication and validation

2. ETCD: Key-Value database that acts as a single source of all cluster state and configuration.

3. Scheduler: Watch new created pods and assign them to Worker Node base on availability.

4. Controller Manager: Run control loops, Node controller, deployment controller to enforce the desired state.

### Node

A single virtual machine that provides the computing poer needed to run the containeried applications.

### Worker Node

1. Kubelet: Agent running on node communicate with API Server and ensure container in Pod are healthy.

2. Kube-proxy: Manage network rules on nodes to route traffic from Sevices to correct Pods

### Pods

The smallest deployable unit in Kubernetes, wrapped the containers and share the same network IP, port space, and storage volumns.

```
vim pod.yaml

apiVersion: v1
kind: Pod
metadata:
    name: nginx
spec:
    containers:
    -   name: nginx
        image: nginx
        ports:
            - containerPort: 60
```

```
kubectl apply -f pod.yaml
```

```
kubectl get pods
```

### ReplicaSet

Ensure specified number of identical Pod replicas are running at all times, replacing any that crash or get deleted.


<br>


## AWS

### Services and selection

| Need | Service | When to choose it |
| --- | --- | --- |
| Virtual machine | EC2 | You need OS control or software that runs directly on a server. |
| Managed containers | ECS or EKS | Choose ECS for AWS-native orchestration or EKS when you need the Kubernetes API and ecosystem. AWS Fargate can supply managed compute for supported ECS or EKS workloads. |
| Event-driven functions | Lambda | You want AWS to run functions triggered by events and your workload fits the runtime and execution limits. |
| Image registry | ECR | Store and distribute container images to workloads. |
| Object, block, or file storage | S3, EBS, or EFS | Use objects for assets and backups, block volumes for disk-like access, and file storage for shared filesystem access. |
| Relational or key-based data | RDS or DynamoDB | Choose a relational engine for SQL and relational constraints, or design DynamoDB keys around known access patterns. |
| HTTP routing and DNS | ALB and Route 53 | Route HTTP requests to target groups with ALB, and publish DNS records with Route 53. |
| Asynchronous work | SQS, SNS, or EventBridge | Queue jobs with SQS, fan out notifications with SNS, or match and route events with EventBridge. |
| Monitoring and API activity | CloudWatch and CloudTrail | Use CloudWatch for metrics, logs, and alarms. Use CloudTrail to investigate AWS API activity. |

<br>

### VPC networking

A VPC is a logical network. A subnet belongs to one availability zone. Its associated route table determines where traffic goes.

- A public IPv4 subnet has a route to an internet gateway. Direct IPv4 internet access also requires a public IPv4 address or equivalent public endpoint and rules that allow the traffic.
- A private subnet can use a public NAT gateway for outbound IPv4 internet access. A VPC endpoint can provide private access to supported services.
- Security groups apply to supported resources and are stateful. Network ACLs apply at the subnet boundary and are stateless, so both directions need matching rules.
- A common design puts an internet-facing ALB in public subnets, application tasks in private subnets, and RDS in private database subnets. Allow application ingress from the ALB security group and database ingress from the application security group.

<br>

### Identity, data protection, and cost

- **IAM.** A policy defines allowed or denied actions and resources. A role can provide temporary credentials to a workload. An EC2 instance or ECS task can use a role to read a specific S3 bucket without embedding an access key.
- **Shared responsibility.** AWS protects its cloud infrastructure. Customers configure access, protect data, and manage application security. OS patching falls to the customer on EC2 and changes with the service model. [AWS shared responsibility overview](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/security-and-compliance.html)
- **Protection and recovery.** Use least privilege, keep secrets in a managed secret store, and use encryption in transit and at rest where needed. Test restores. **RPO** is the maximum acceptable data loss measured in time. **RTO** is the target time to restore service.
- **Cost.** Estimate compute, storage, requests, network egress, and resources such as load balancers and NAT gateways. Use budgets and tags to track spending. Budget alerts are notifications rather than automatic spending caps.