## Network Fundamentals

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

[HTTP/3 specification](https://www.rfc-editor.org/rfc/rfc9114.html)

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

5. **How do HTTP/1.1, HTTP/2, and HTTP/3 differ?**

   HTTP/1.1 supports persistent connections. HTTP/2 multiplexes requests on one TCP connection, where a lost TCP segment can delay data across streams. HTTP/3 uses QUIC, which lets unaffected streams continue when packet loss blocks delivery on another stream. [HTTP/3 specification](https://www.rfc-editor.org/rfc/rfc9114.html)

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
