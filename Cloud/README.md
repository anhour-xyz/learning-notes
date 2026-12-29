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
pwd                             # Print the current directory
ls                              # List visible entries
cd ..                           # Go up one directory
cd                              # Return home
rm -rf folder_name              # Remove folder
rm file_name                    # Remove file
mkdir file_name                 # Create file
cat file_name                   # Check file
cat > file_name                 # Write file
grep -i "search_str" file_name  # Find content is search_str in the file
```

### Users and permissions

```bash
whoami                      # Current effective user
id                          # User and group IDs
ls -l                       # Inspect permissions and ownership
chmod u+x file_name         # User now able to execute the file
chmod o+w file_name         # Other user can write the file
chmod o-w file_name         # Other user remove write permission to the file
chmod g+x file_name         # Group now able to execute the file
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
docker stop container_id      # stop container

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

## Network

1. TCP/IP Model

- **Application** defines how programs exchange messages, such as HTTP and DNS.
- **Transport** carries data between endpoints using ports, such as TCP and UDP.
- **Internet** uses IP addresses to route packets across networks.
- **Network access** carries frames over a local link, such as Ethernet or Wi-Fi.

For HTTP over TCP on Ethernet, HTTP bytes travel in TCP segments, which are carried by IP packets inside Ethernet frames.

<br>

2. IP Address vs MAC Address

An IP address identifies an interface at the network layer and helps routers forward packets across networks. A MAC address identifies a network interface on a local link. When sending to a remote server, a host typically sends the local frame to the default gateway's MAC address while the IP packet names the remote destination.

<br>

3. IPv4 vs IPv6

IPv4 uses 32-bit addresses such as `192.0.2.10`. IPv6 uses 128-bit addresses such as `2001:db8::10`, providing a much larger address space. IPv4 commonly uses NAT to share public addresses. IPv6 uses Neighbor Discovery for local address resolution, a role ARP serves in IPv4.

<br>

4. What is a subnet?

A subnet groups addresses under a common prefix. In `192.0.2.0/24`, the first 24 bits identify the network. A host uses its routes to decide whether to send directly on the local link or forward through a gateway.

<br>

## Application Layer

1. What happens when you enter a URL into a browser?

For an HTTPS request with no cached response or reusable connection:

   1. The browser parses the URL and resolves the hostname through DNS if needed.
   2. It establishes a secure connection. HTTP/1.1 and HTTP/2 typically use TCP followed by TLS for HTTPS. HTTP/3 uses QUIC over UDP with TLS integrated.
   3. It sends an HTTP request and receives a response. It may follow a redirect or load additional CSS, JavaScript, and images before and during rendering.

<br>

2. HTTP status codes

| Category | Meaning | Common examples |
|---|---|---|
| 1xx | Informational | 100 Continue, 101 Switching Protocols |
| 2xx | Success | 200 OK, 201 Created, 204 No Content |
| 3xx | Redirection | 301 Moved Permanently, 302 Found |
| 4xx | Client error | 400 Bad Request, 401 Unauthorized, 404 Not Found |
| 5xx | Server error | 500 Internal Server Error, 502 Bad Gateway, 503 Unavailable |

<br>

3. **How does DNS resolve a hostname?**

   A client usually asks a recursive resolver. On a cache miss, the resolver follows referrals from root and top-level domain servers to an authoritative server. An A record provides an IPv4 address and an AAAA record provides an IPv6 address. Cached results can be reused until their TTL expires.

<br>

4. **What does HTTPS protect?**

   TLS encrypts traffic in transit, protects its integrity, and usually authenticates the server. The client checks that the certificate is trusted and matches the hostname. The handshake establishes session keys used to protect application traffic.

<br>


## Transport Layer

1. TCP vs UDP

TCP provides a reliable, ordered byte stream with retransmission, flow control, and congestion control. UDP sends individual datagrams and provides no built-in delivery or ordering guarantees. TCP is common for file transfers. UDP is common for real-time voice, where a late packet may be less useful than moving on. Protocols such as QUIC can implement reliability on top of UDP.

<br>

2. How does the TCP three-way handshake work?

The client sends SYN, the server replies with SYN-ACK, and the client sends ACK. The exchange synchronizes initial sequence numbers and establishes connection state.

<br>

3. **TCP flow control vs. congestion control.**

   Flow control limits how much data the sender can have in flight based on the receiver's advertised window. Congestion control adjusts sending to network conditions. Both can limit throughput.

<br>

4. **What identifies a TCP connection?**

   The source IP, source port, destination IP, and destination port identify a TCP connection. A server can therefore handle many connections on port 443 at the same time.


<br>

## Internet Layer

1. **How does a router choose where to send a packet?** It looks up the destination IP address in its forwarding table and selects the most specific matching prefix. A default route can handle destinations without a more specific match.

<br>

2. **What is NAT?** Network Address Translation rewrites addresses as packets pass through a device. A home router commonly also translates ports so multiple private devices can share one public IPv4 address.


<br>

## Network Access

1. **Switch vs router.** A switch typically forwards frames within a local network using MAC addresses. A router forwards IP packets between networks.

<br>

2. **What does ARP do?** On an IPv4 local network, ARP resolves a next-hop IPv4 address to a MAC address. For an off-subnet destination, the host resolves the gateway's address. IPv6 uses Neighbor Discovery instead.

<br>

## Network Troubleshooting

1. **A client can't reach an HTTPS API. Where do you start?** Check DNS resolution, then whether the client can connect to the IP and service port. Check the TLS handshake and certificate, then inspect the HTTP response. Identify which layer has already succeeded before investigating the next one.

<br>

2. **Connection refused vs. timeout vs. HTTP 504.** A refusal commonly means the target rejected the connection or nothing was listening. A timeout can involve routing, filtering, or overload. A 504 means a gateway responded after it timed out waiting for its upstream.

<br>

3. **What is the difference between latency and bandwidth?** Latency measures delay. Bandwidth measures the rate at which the link can carry data. A high-bandwidth connection can still be slow for several small requests made in sequence because each request waits for a round trip.

<br>

## AWS

### Computing

| [Compute service](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/compute.html) | What it does | Notes app example |
| --- | --- | --- |
| Elastic Compute Cloud (EC2) | Provides virtual machines called instances | Install Linux packages and run the API as a service |
| Elastic Container Service (ECS) | Schedules and manages containers | Keep two copies of the API running and replace failed tasks |
| AWS Fargate | Runs containers without requiring you to manage the host machines | Run the ECS tasks without maintaining an EC2 fleet |
| AWS Lambda | Runs a function in response to an event | Generate a thumbnail when someone uploads an image |

ECS and Fargate can work together. ECS decides which tasks should run. Fargate supplies the CPU and memory for each task.

<br>

### Storage

| [Storage service](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/storage.html) | Access model | Notes app example |
| --- | --- | --- |
| Simple Storage Service (S3) | Read and write objects by key within a bucket | Store an attachment under `notes/42/photo.jpg` |
| Elastic Block Store (EBS) | Attach a volume to an EC2 instance and use it as a disk | Store the instance's OS and installed packages |
| Elastic File System (EFS) | Mount a shared file system on multiple Linux hosts | Let several workers read and write files in the same directory |

<br>

### Databases

| [Database service](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/databases.html) | Data model | When to use it |
| --- | --- | --- |
| Relational Database Service (RDS) | Relational tables queried with SQL | Join users, notes, and sharing permissions in PostgreSQL |
| DynamoDB | Key-value and document items | Fetch a user's notes by partition key and order them by sort key |

For the relational design, store the attachment's S3 key in an `attachments` row alongside its `note_id`. The app can list a note's attachments without downloading the files.

<br>

### Networking

[AWS networking services](https://docs.aws.amazon.com/whitepapers/latest/aws-overview/networking-services.html) connect the browser, API, and database.

1. **Route 53** answers the browser's DNS lookup for `notes.example.com` with addresses for an internet-facing Application Load Balancer (ALB).
2. **The ALB** receives the HTTPS request and forwards it to a healthy API task running on ECS.
3. **The API task** checks the user's permissions in RDS and returns the requested note.







