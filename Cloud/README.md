## Cloud Fundamentals
### Service models

Suppose a team needs a way to share notes. The service model determines how much of the software stack the team manages.

| Model | Provider manages | You manage | Example |
| --- | --- | --- | --- |
| Infrastructure as a Service (IaaS) | Hardware, networking infrastructure, and virtualization | Guest OS, patches, runtime, application, and data | Rent a virtual machine, install Linux, and run a notes app |
| Platform as a Service (PaaS) | Infrastructure, OS, and application runtime | Application code, dependencies, configuration, and data | Deploy the notes app from a Git repository |
| Software as a Service (SaaS) | The complete application and underlying platform | Users, sharing settings, and content | Create a shared notebook in a hosted app |

<br>


### Building blocks of a web application


- **Networking** connects resources. DNS resolves the app's domain name, and the load balancer routes requests to healthy instances. A virtual network lets the app reach the database over private addresses.
- **Compute** runs application code. A virtual machine has its own guest OS. Containers share the host kernel. Serverless functions run in response to events while the provider manages the servers.
- **Databases** store records you need to query or update, such as all notes belonging to a user.
- **Storage** comes in several forms. Object storage holds files under unique keys, block storage provides disks for machines, and file storage provides shared directories.

<br>

### Scaling and availability

| Concept | Example |
| --- | --- |
| Vertical scaling (scale up) | Give one app instance more CPU and memory |
| Horizontal scaling (scale out) | Add more app instances behind the load balancer |
| Elasticity | Automatically add instances during a traffic spike and remove them when demand falls |
| High availability | Run instances in separate availability zones so the app can keep serving requests if one zone fails |

A **region** is a geographic area. An **availability zone** is an isolated group of one or more data centers within a region.

<br>

## Linux

### Navigation and files

```bash
pwd                         # Print the current directory
ls                          # List visible entries
cd ..                       # Go up one directory
cd                          # Return home
```

### Users and permissions

```bash
whoami                      # Current effective user
id                          # User and group IDs
ls -l                       # Inspect permissions and ownership
chmod 640 logs/app.log      # Owner can read and write, group can read
```

### Networking and SSH

```bash
hostname -I                 # Show host IP addresses
curl -i http://127.0.0.1:8080/  # Show HTTP response headers and body
ssh mushr@10.18.4.83        # Open a remote shell
exit                        # Leave the remote shell
```

### Storage and memory

```bash
free                        # Physical memory and swap usage
```

### Processes and services

```bash
ps aux                      # Snapshot of processes across users
top                         # Live CPU and memory usage, q to quit
kill -TERM 1234             # Request a graceful shutdown
```

### Editing files

| Command | Edit | Save and exit |
| --- | --- | --- | --- |
| `nano notes.txt` | Start typing | Ctrl+O, Enter, Ctrl+X |
| `vim notes.txt` | Press i to insert text | Esc, then `:wq`, Enter | 

<br>

## Docker

```bash
docker ps                       
docker build -t image_name .  # build dockerfile image at current folder
docker images
docker run image_name 
docker pull user_name/image_name
docker compose up             # docker-compose.yaml
```

<br>

## Kubernetes

### Control Plane

Controller Manager: Manage and monitor K8s objects status, make response to monitor information.

<br>

Scheduler: Monitor the pods usage information, make schedule to balance the workload.

<br>

ETCD: Key-Value pair store the K8s objects data information, controller manager get information from etcd.

<br>

API_Server: API port handle user request, able to manage and edit the K8s.

<br>

### Worker Nodes

Kubelet: Recieve information from api-server and make changes to the pods, manage the pods.

<br>

Pod: Smallest deployable unit, can run many containers with shared environment.

<br>

K-Proxy: Balance the network service in pods.

<br>


### Commands

```bash
kubectl get nodes
kubectl get pods          
kubectl get deployment    # Manage ReplicaSet
kubectl apply -f nginx-deployment.yaml
```

<br>

### Environment File

```
api-version: apps/v1
kind: Deployment
metadata:
    name: ngix-deployment
spec:
    replicas:1
    template:
        metadata:
            labels:
                app:nginx
        spec:
        containers:
            - name: nginx:
              image: nginx：1.25
              ports:
                - containerPort: 80
```






