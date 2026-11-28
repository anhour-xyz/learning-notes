# Cloud Engineering Learning Notes

Follow a single web service from a Linux process to a Docker container, a Kubernetes workload, and an AWS deployment. The examples use Bash on Linux or WSL. The Docker and Kubernetes labs use a local engine and a local cluster. The AWS exercises are read-only.

<br>

## Contents

- [Cloud fundamentals](#cloud-fundamentals)

<br>

- [Linux](#linux)

<br>

- [Bash and shell](#bash-and-shell)

<br>

- [Docker](#docker)

<br>

- [Kubernetes](#kubernetes)

<br>

- [AWS](#aws)

<br>

- [Delivery and operations](#delivery-and-operations)

<br>

- [Interview practice](#interview-practice)

<br>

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

<br>

## Linux

<br>

### Processes, files, and permissions

**Processes**

A process has a PID, parent PID, environment, and exit status. SIGTERM requests graceful shutdown. SIGKILL stops the process immediately.

`ps -ef`, `top`, `kill -TERM PID`

<br>

**Services**

On a systemd host, service units define how daemons start, stop, and restart. The journal records service events.

`systemctl status SERVICE`, `journalctl -u SERVICE -n 50`

<br>

**Permissions**

User, group, and others each have read, write, and execute bits. Directory execute permission allows traversal.

`id`, `ls -l`, `chmod 640 FILE`

<br>

**Filesystems**

A mount attaches a filesystem to a directory. A disk can run out of space or inodes.

`lsblk`, `df -h`, `df -i`, `du -sh DIRECTORY`

<br>

**Memory and CPU**

High load can reflect CPU contention or I/O waits. Use several signals before deciding what to scale.

`uptime`, `free -h`, `vmstat 1 5`

<br>

**Networking**

A listening socket has a local address and port. A process bound to loopback is reachable only from its own network namespace.

`ip addr`, `ip route`, `ss -ltn`, `getent hosts HOST`

`chmod 640 FILE` gives the owner read and write access, the group read access, and others no access. On a Linux server where a service is unreachable, check whether its process is running, whether it listens on the expected interface and port, and whether a local request succeeds. Then inspect routing and firewall rules from the client side.

<br>

### Linux command reference

`pwd`, `ls -lah`

Confirm your working directory and list files, including hidden files, with sizes and permissions.

<br>

`id`, `stat file.txt`

Check the current user and groups, then inspect a file's owner, mode, and timestamps.

<br>

`ps -eo pid,ppid,stat,comm`

Inspect process IDs, parent IDs, states, and command names.

<br>

`systemctl status nginx`

Check whether a service is running on a systemd host.

<br>

`journalctl -u nginx --since '15 minutes ago' -n 50`

Read recent log entries for that service.

<br>

`df -h .`, `du -sh .`

Compare free space on the filesystem with the size of the current directory.

<br>

`ss -ltnp`

List listening TCP sockets and owning processes where permissions allow. Look for the expected address and port.

<br>

`ip route get 192.0.2.10`

Show which route and interface Linux would use for a destination.

<br>

`getent hosts localhost`, `curl -sv --max-time 5 http://127.0.0.1:8080/`

Check name resolution and inspect a local HTTP connection.

<br>

## Bash and shell

- **Expansion and quoting.** Double quotes allow variable expansion while keeping the result as one argument. Single quotes preserve literal text. Use `"$file"` when a filename can contain spaces.

<br>

- **Standard streams.** File descriptors 0, 1, and 2 are standard input, output, and error. A pipe connects one command's output to the next command's input. `>` replaces a file, `>>` appends, and `2>` redirects errors.

<br>

- **Exit status.** Zero typically means success. Use `if command; then ... fi` to branch on success. In Bash, `set -o pipefail` lets a failing earlier command affect the pipeline status.

<br>

- **Variables and arguments.** `export NAME=value` passes a variable to child processes. Use `"$@"` to forward positional arguments as separate values, and `"${1:-default}"` for a first argument with a default.

<br>

- **Useful tools.** Use `grep` for matching lines, `awk` for field-based processing, `sort | uniq -c` for counting repeated lines, and `curl` for testing HTTP. Preserve exit codes when a script is part of CI.

<br>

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

### Bash command reference

`type cd`, `command -v curl`, `help read`

Identify a builtin or executable, check whether a command is available, and read Bash's builtin help.

<br>

`grep -n -- 'ERROR' app.log`

Find matching log lines with line numbers. Exit status 1 means no matches.

<br>

`find . -type f -name '*.log'`

Search for log files. Quote the glob so that `find` receives the pattern.

<br>

`tail -n 50 -F app.log`

Read the latest lines and follow the file by name so log rotation can be handled.

<br>

`printf '%s\n' "$name"`

Print a variable as text, preserving spaces and treating its contents as data.

<br>

`test -r "$file"`

Check that a file is readable. Use it in an `if` condition.

<br>

`bash -n script.sh`

Check Bash syntax without executing the script.

<br>

`jobs -l`, `wait "$pid"`

List jobs from the current shell and wait for a background child to finish.

<br>

To count statuses, this example assumes the first field of each line is an HTTP status code.

```bash
awk '{print $1}' status.log | sort | uniq -c | sort -nr
```

<br>

## Docker

<br>

### Images, containers, networks, and storage

- **Image vs. container.** An image packages application files and dependencies in layers. A container is an instance of an image with its own runtime configuration and writable layer. Linux containers share the kernel of the Linux environment they run in. A VM runs its own guest kernel. Namespaces isolate views of resources and cgroups control resource use. [Docker container fundamentals](https://docs.docker.com/learn/content/what-is-a-container/)

<br>

- **Dockerfile and build cache.** `FROM` selects a base image, `COPY` adds files, `RUN` executes during the build, and `CMD` supplies runtime defaults. Copy dependency manifests before source files when that allows dependency installation to be cached. Use `.dockerignore` to limit the build context.

<br>

- **Tags and digests.** A tag can point to a different image later. A digest identifies particular image content. A pipeline can build once and promote the same digest through environments.

<br>

- **Networking.** `EXPOSE` documents a port. `-p` publishes a container port on the host. In `-p 127.0.0.1:8080:80`, host port 8080 forwards to container port 80.

<br>

- **Storage.** A named volume can outlive a container. A bind mount exposes a specific host path. Store durable data outside the container's writable layer.

<br>

- **Compose.** Define related services, networks, and volumes in a YAML file. For example, a web service can connect to a database by its Compose service name on a shared network.

<br>

### Local lab

With Docker running, start a web server bound to loopback.

```bash
docker run --name cloud-notes-web -d -p 127.0.0.1:8080:80 nginx:alpine
curl --fail http://127.0.0.1:8080/
docker ps --filter name=cloud-notes-web
docker logs cloud-notes-web
docker stop cloud-notes-web
docker rm cloud-notes-web
```

<br>

If the request fails, confirm the container is still running, read its logs, check the host port mapping, and verify the process is listening on the expected container port.

<br>

To practice building an image, create an `index.html` and the following `Dockerfile` in the same scratch directory.

```dockerfile
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
```

<br>

From that directory, run `docker build -t cloud-notes-web:local .`. Repeat the lab with `cloud-notes-web:local` as the image and confirm that the response contains your page.

<br>

### Docker command reference

`docker context show`

Check which Docker engine context is active.

<br>

`docker pull nginx:alpine`, `docker image ls`

Fetch an image and list the images stored locally.

<br>

`docker build -t cloud-notes-web:local .`

Build and tag an image using the current directory as the build context.

<br>

`docker ps -a`

List running and stopped containers. Use the status column to spot an early exit.

<br>

`docker logs --tail 50 -f cloud-notes-web`

Read and follow container output. Ctrl+C stops following the logs.

<br>

`docker inspect cloud-notes-web`, `docker port cloud-notes-web`

Inspect container configuration and check published ports.

<br>

`docker exec -it cloud-notes-web sh`

Open a shell in a running container if the image includes one.

<br>

`docker stats --no-stream`

Take a snapshot of running containers' resource usage.

<br>

`docker network ls`, `docker volume ls`

List the networks and volumes managed by Docker.

<br>

`docker compose up -d`, `docker compose ps`

Start an existing Compose project in the background and inspect its services.

`docker run` creates and starts a new container. `docker start` starts an existing stopped container. `docker exec` starts another process inside a running container. [Docker CLI reference](https://docs.docker.com/reference/cli/docker/)

<br>

## Kubernetes

<br>

### Cluster and workload model

- **Desired state.** Users submit objects to the API server. Controllers reconcile observed state with desired state. The scheduler selects nodes for unscheduled Pods, etcd stores cluster state, and kubelets manage Pods on their nodes.

<br>

- **Pod, Deployment, and ReplicaSet.** A Pod is the smallest deployable unit and can contain tightly coupled containers that share a network namespace. A Deployment manages rollout and scaling through ReplicaSets. Use a StatefulSet when workloads need stable identities and storage associations, a Job for finite work, and a CronJob for scheduled Jobs. [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)

<br>

- **Service and ingress.** A Service gives a changing set of Pods a stable endpoint. ClusterIP is internal, NodePort exposes a port on nodes, and LoadBalancer asks the environment for a load balancer. An Ingress or Gateway can describe HTTP routing and needs a controller that implements it.

<br>

- **Configuration and storage.** ConfigMaps hold ordinary configuration. Secrets hold sensitive values and need access controls and encryption at rest where appropriate. Base64 is an encoding. A PersistentVolumeClaim requests storage, and a StorageClass can define how volumes are provisioned.

<br>

- **Resources and health.** The scheduler uses requests when placing Pods. A CPU limit can throttle execution. Exceeding a memory limit can trigger an OOM kill. Readiness controls normal Service traffic, liveness probes can trigger restarts, and a startup probe delays the other probes during initialization.

<br>

- **Scaling and access.** A HorizontalPodAutoscaler changes replica counts from configured metrics. Node capacity must also be available. Namespaces organize resources, RBAC controls Kubernetes API permissions, and NetworkPolicies depend on a network implementation that enforces them.

<br>

### Local lab

Use a local Kubernetes cluster such as kind or minikube. Confirm the current context points to your local cluster before creating resources.

```bash
kubectl config current-context
kubectl create namespace cloud-notes-lab
kubectl -n cloud-notes-lab create deployment web --image=nginx:alpine
kubectl -n cloud-notes-lab rollout status deployment/web --timeout=90s
kubectl -n cloud-notes-lab expose deployment web --port=80
kubectl -n cloud-notes-lab get pods,services
kubectl -n cloud-notes-lab port-forward service/web 8080:80
```

<br>

In another terminal, run `curl --fail http://127.0.0.1:8080/`. Stop port forwarding with Ctrl+C, then remove the lab resources with `kubectl delete namespace cloud-notes-lab`.

<br>

**Pod stays Pending**

`kubectl describe pod POD` for scheduling events, available capacity, and volume binding

<br>

**ImagePullBackOff**

Events for the image reference, registry reachability, or pull credentials

<br>

**CrashLoopBackOff**

`kubectl logs POD --previous` and the last termination reason in the Pod description

<br>

**Service has no healthy targets**

Service selector, Pod labels, readiness, and EndpointSlices

<br>

**Rollout stalls**

Deployment events, replica availability, and probe failures

<br>

Run troubleshooting commands in the workload's namespace with `-n NAMESPACE`.

<br>

### kubectl command reference

The examples use the `cloud-notes-lab` namespace from the local lab. Replace `POD` with a Pod name from `kubectl -n cloud-notes-lab get pods`. The manifest commands assume you have a `deployment.yaml` file.

`kubectl config get-contexts`

List contexts and identify the currently selected cluster.

<br>

`kubectl -n cloud-notes-lab get pods -o wide`

Check Pod readiness, restarts, IP addresses, and node placement.

<br>

`kubectl -n cloud-notes-lab describe pod POD`

Inspect conditions, termination reasons, and events.

<br>

`kubectl -n cloud-notes-lab logs POD --previous`

Read logs from the previous container instance after a restart. Use `-c CONTAINER` to select a container in a multi-container Pod.

<br>

`kubectl -n cloud-notes-lab exec -it POD -- sh`

Run a shell inside the Pod if its image has one. The `--` separates kubectl options from the command.

<br>

`kubectl -n cloud-notes-lab get endpointslices -l kubernetes.io/service-name=web`

Inspect EndpointSlices associated with the web Service. Add `-o yaml` to check endpoint readiness and addresses.

<br>

`kubectl -n cloud-notes-lab top pods`

View Pod CPU and memory usage when the metrics API is available.

<br>

`kubectl -n cloud-notes-lab rollout history deployment/web`

Inspect recorded rollout revisions.

<br>

`kubectl -n cloud-notes-lab diff -f deployment.yaml`

Preview differences between an existing manifest and live state. Exit status 1 means differences were found.

<br>

`kubectl -n cloud-notes-lab apply -f deployment.yaml`

Create or update resources declared in the manifest.

<br>

`kubectl -n cloud-notes-lab rollout undo deployment/web`

Roll back to an earlier recorded Deployment revision. Check progress with `rollout status`.

<br>

Use `get` for inventory, `describe` for events and status, and `logs` for application output. Start there before changing a workload. [kubectl quick reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/)

<br>

## AWS

<br>

### Services and selection

**Virtual machine**

EC2

You need OS control or software that runs directly on a server.

<br>

**Managed containers**

ECS or EKS

Choose ECS for AWS-native orchestration or EKS when you need the Kubernetes API and ecosystem. AWS Fargate can supply managed compute for supported ECS or EKS workloads.

<br>

**Event-driven functions**

Lambda

You want AWS to run functions triggered by events and your workload fits the runtime and execution limits.

<br>

**Image registry**

ECR

Store and distribute container images to workloads.

<br>

**Object, block, or file storage**

S3, EBS, or EFS

Use objects for assets and backups, block volumes for disk-like access, and file storage for shared filesystem access.

<br>

**Relational or key-based data**

RDS or DynamoDB

Choose a relational engine for SQL and relational constraints, or design DynamoDB keys around known access patterns.

<br>

**HTTP routing and DNS**

ALB and Route 53

Route HTTP requests to target groups with ALB, and publish DNS records with Route 53.

<br>

**Asynchronous work**

SQS, SNS, or EventBridge

Queue jobs with SQS, fan out notifications with SNS, or match and route events with EventBridge.

<br>

**Monitoring and API activity**

CloudWatch and CloudTrail

Use CloudWatch for metrics, logs, and alarms. Use CloudTrail to investigate AWS API activity.

<br>

### VPC networking

A VPC is a logical network. A subnet belongs to one availability zone. Its associated route table determines where traffic goes.

<br>

- A public IPv4 subnet has a route to an internet gateway. Direct IPv4 internet access also requires a public IPv4 address or equivalent public endpoint and rules that allow the traffic.

<br>

- A private subnet can use a public NAT gateway for outbound IPv4 internet access. A VPC endpoint can provide private access to supported services.

<br>

- Security groups apply to supported resources and are stateful. Network ACLs apply at the subnet boundary and are stateless, so both directions need matching rules.

<br>

- A common design puts an internet-facing ALB in public subnets, application tasks in private subnets, and RDS in private database subnets. Allow application ingress from the ALB security group and database ingress from the application security group.

<br>

### Identity, data protection, and cost

- **IAM.** A policy defines allowed or denied actions and resources. A role can provide temporary credentials to a workload. An EC2 instance or ECS task can use a role to read a specific S3 bucket without embedding an access key.

<br>

- **Shared responsibility.** AWS protects its cloud infrastructure. Customers configure access, protect data, and manage application security. OS patching falls to the customer on EC2 and changes with the service model. [AWS shared responsibility overview](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/security-and-compliance.html)

<br>

- **Protection and recovery.** Use least privilege, keep secrets in a managed secret store, and use encryption in transit and at rest where needed. Test restores. **RPO** is the maximum acceptable data loss measured in time. **RTO** is the target time to restore service.

<br>

- **Cost.** Estimate compute, storage, requests, network egress, and resources such as load balancers and NAT gateways. Use budgets and tags to track spending. Budget alerts are notifications rather than automatic spending caps.

<br>

### Read-only CLI exercise

With the AWS CLI configured for an approved sandbox profile, verify the active identity and inspect your network inventory. Replace `sandbox` with your profile name.

```bash
aws sts get-caller-identity --profile sandbox
aws ec2 describe-vpcs --profile sandbox --region us-west-2
aws ec2 describe-subnets --profile sandbox --region us-west-2
```

<br>

Trace hypothetically how an HTTPS request reaches an application and how that application reaches a database. Identify the route table, relevant security groups, and workload role at each step.

<br>

## Delivery and operations

- **CI/CD.** Run tests and build an immutable image in CI. Push it to a registry, deploy the same image digest to staging, and promote it after verification. Track which revision is live and keep a rollback path.

<br>

- **Infrastructure as code.** Terraform or CloudFormation describes infrastructure in version-controlled files. Review plans or change sets before applying. Protect Terraform state because it can contain sensitive information, and coordinate state changes when multiple people deploy.

<br>

- **Rollouts and migrations.** A rolling update replaces replicas gradually. A canary sends a small portion of traffic to the new version and expands when metrics stay healthy. For a schema change, add a compatible field first, migrate usage and data, then remove the older field after both versions no longer need it.

<br>

- **Observability.** Metrics show how often something happens, logs explain individual events, and traces follow a request across services. Start with request rate, errors, latency percentiles, and resource saturation. Use a request or trace ID to connect evidence.

<br>

- **Reliability.** An SLI measures a behavior such as successful requests. An SLO sets a target for that measure. Design timeouts and retries together. Use bounded retries with jitter and make duplicate deliveries safe when queues can redeliver messages.

<br>

## Interview practice

**A service is running but clients cannot reach it. How do you investigate?**

Test DNS, routing, network rules, port binding, TLS, and HTTP in order. Identify the first failing layer.

<br>

**Why does an app run on your laptop but fail in Docker?**

Check the image architecture, dependencies, environment, mounts, permissions, port binding, and startup logs.

<br>

**Why is a Pod running but receiving no traffic?**

Inspect readiness, labels and selectors, EndpointSlices, Service ports, and ingress routing.

<br>

**How do you deploy a new image with minimal downtime?**

Use readiness probes and a rolling or canary deployment, monitor latency and errors, and define rollback criteria.

<br>

**How does an AWS application access a private S3 bucket?**

Give its workload an IAM role with the required bucket and object permissions. Explain how it reaches S3 and how resource policies or endpoint policies affect access.

<br>

**Design an AWS deployment that can survive losing one availability zone.**

Place load-balanced replicas across zones, configure database failover, consider capacity after a zone loss, and test recovery.

<br>

**An API's latency increased after rollout. What do you do?**

Compare old and new versions, inspect tail latency and dependency traces, and decide whether to roll back based on user impact.

<br>

For a longer design exercise, deploy a stateless API locally using Docker and Kubernetes. Then sketch its AWS equivalent with an ALB, ECS or EKS, a private database, IAM roles, and monitoring. Walk through a normal request, a failed deployment, and the loss of one zone. Explain what stays available, how you would verify it, and where the design still has a single point of failure.
