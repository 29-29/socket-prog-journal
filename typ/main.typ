#import "@preview/codelst:2.0.2": sourcecode, sourcefile, code-frame

#set page(
  margin: (x:0.5in,y:0.75in),
  footer: context (align(right, counter(page).display())),
  columns: 2
)
#set par(
  justify: true
)
#set text(size: 12pt)
#show link: underline
#show figure.where(kind: table): set par(justify: false)

#place(
  top,
  float: true,
  scope: "parent"
)[
#grid(
  columns: (1fr,auto,auto,auto),
  [
#text(size: 24pt)[*Socket Programming Journal*]\
Ahmad Badron\
BS Computer Science
  ],
  align(right,
    image("dcs.png",height: 3em)
  ),
  align(right,
    image("cics.png",height: 3em)
  ),
  align(right,
    image("msu.png",height: 3em)
  ),
)
#line(length: 100%, stroke: 0.75pt)
]

#heading(numbering: none)[Objectives]

Below are the objectives for this journal that hopefully anyone reading this journal as well can achieve by following the steps taken by the author in this journal.

#set heading(numbering: "1")
== Understand Fundamental Networking Concepts
- Learn how applications communicate over networks.
- Grasp the difference between TCP (reliable, connection-oriented) and UDP (fast, connectionless).
- Explore how IP addresses and ports work together.

== Build a Basic Client-Server Model
- Create a simple echo server.
- Extend it to handle multiple clients (done with threading and `select()`).
- Experiment with sending structured data (like JSON) instead of raw bytes.

== Explore Scalability & Performance
- Compare threading vs asynchronous I/O (`select`, `poll`, `asyncio`).
- Understand when to use multiprocessing for CPU-bound tasks.

== Apply Knowledge to Real-World Use Cases
- Build a simple chat application.
- Experiment with UDP-based protocols (like DNS or game networking).
- Explore WebSockets for browser-based real-time communication.

#colbreak()

#set heading(numbering: (..nums) => {
  let vals = nums.pos()

  if vals.len() == 1 {
    "Entry " + numbering("1", vals.first()) + ":"
  } else {
    numbering(sym.section + " 1.1.1", ..vals)
  }
})

#outline(indent: 1.5em)

= The Fundamentals

I consulted with online AI Language Models (LMs) to point me to a direction in my quest to learn socket programming.

It pointed me to some articles on fundamental networking concepts, initially particularly on the TCP and UDP protocols:

- #link("https://www.avast.com/c-tcp-vs-udp-difference")[TCP vs UDP: What's the Difference and Which Protocol Is Better?]

- #link("https://www.pynetlabs.com/udp-vs-tcp/")[TCP vs UDP: Key Differences Between These Protocols (2025)]

- #link("https://www.freecodecamp.org/news/tcp-and-udp-protocols/")[TCP and UDP Protocols - Explained in Plain English]

From what I gathered from reading on these two protocols, they are very contrasting from each other.
But with that, they serve their own purposes and have their own benefits and use cases.
*TCP* (transmission control protocol) may be slow, but it guarantees that information from the sender is preserved as it is received by the recipient.
In technical terms, it is *connection-oriented*.
That means that it focuses on getting the two parties in a secure line before transmitting data.
*UDP* (user datagram protocol) on the other hand, is the vast contrast of TCP.
It's blazingly fast.
If TCP focuses on reliability, taking it slow and steady, getting the package over safely, UDP tries to get the package across as fast as possible.
Instead of carrying the package in bubble wrap and taking the safest roads to the destination (TCP way), you throw the package from the source to the sky aimed at the destination (UDP way).
There isn't really a 100% guarantee that all the packets you sent arrives at the destination.
@tab:tcp_vs_udp summarizes the differences of the two protocols.

#figure(
  placement: auto,
  scope: "parent",
  caption: "TCP vs UDP",
  table(
    columns: (auto, 1fr,1fr),
    align: (left + horizon, center+horizon, center+horizon),
    inset: (y:10pt),
    table.header(
      align(center)[Factor],
      [TCP],
      [UDP]
    ),
    ..(
      [Connection type],
      [Requires an established connection before transmitting data],
      [No connection is needed to start and end a data transfer]
    ),
    ..(
      [Data sequence],
      [Can sequence data (send in a specific order)],
      [Cannot sequence or arrange data]
    ),
    ..(
      [Data retransmission],
      [Can retransmit data if packets fail to arrive],
      [No data retransmitting. Lost data can't be retrieved]
    ),
    ..(
      [Delivery],
      [Delivery is guaranteed],
      [Delivery is not guaranteed]
    ),
    ..(
      [Check for errors],
      [Thorough error-checking guarantees data arrives in its intended state],
      [Minimal error-checking covers the basics but may not prevent all errors]
    ),
    ..(
      [Broadcasting],
      [Not supported],
      [Supported]
    ),
    ..(
      [Speed],
      [Slow, but complete data delivery],
      [Fast, but at risk of incomplete data delivery]
    ),
  )
)<tab:tcp_vs_udp>

Next, my LM pointed me towards the next fundamental networking concept -- *IP Addresses and Ports*. It pointed me towards these articles for reading:

- #link("https://www.cloudflare.com/learning/network-layer/what-is-a-computer-port/")[What is a computer port? | Ports in networking]

- #link("https://www.geeksforgeeks.org/computer-networks/difference-between-ip-address-and-port-number/")[Difference Between IP Address and Port Number]

- #link("https://medium.com/@asishpanda444/port-protocol-ip-address-32dd51ab890a")[Port, Protocol & IP Address]

Let's start with ports.
Ports are where network connections start and end.
Although at times it may seem that it's two devices making a connection (address to address), it still is, in detail, ports within those devices that are communicating.
Ports are at the transport layer (layer 4) of the OSI model, hence only the Layer 4 protocols TCP and UDP have a section in the packets indicating which port it is coming from and is being sent to.

An IP (Internet Protocol) address, on the other hand, is a unique identifier assigned to a device connected to a network.
Say you have a WiFi router in your house, your phone that is connected to it has an IP address on it, whether assigned by the router's DHCP or you can set yourself.

Let's consider this analogy, the internet is a whole physical neighborhood. If so, a device is a house or a building in that neighborhood. That device has an address -- an *IP address*.
Now, some mail isn't just sent to a building, it has to have the specific address of the recipient in order to say the mail is successfully sent.
For an apartment building, maybe the specific address is the door number of the recipient.
In the analogy, that is the *port number*.
This goes the same way, the mail contains the address of the sender.

So in actual, the packet is the mail in the analogy.
It holds the addresses of where it came from, and where it's going.
It has the IP address and the port number of sender and recipient to particularly identify where the packet is delivered.
The IP address with the port is what is referred to as a *socket*, and it is an endpoint for network connections.

And with that, we can move on to hitting the actual objectives of this journal... _socket programming_.

= Basics of Socket Programming

My AI best friend gave me a site to look at such as this one from a website called RealPython (https://realpython.com/python-sockets/) or this one from GeeksForGeeks (https://www.geeksforgeeks.org/python/socket-programming-python/).
They're articles on socket programming in Python and I tried following them.

In Python, the `socket` module is the main library used for socket programming in Python.
I learned about some of its main functions that can be used such as `bind()`, `listen()`, `accept()`, and `connect()`.
Another thing to learn is the model of network device communication.
The model used in contemporary times is the *client-server* model.
The server has a socket listening at a port for as long as the program runs.
The client connects to that port, and establishes connection with the server.
From then onward, they send and receive bytes from each other before closing the connection.

#figure(
  placement: bottom,
  scope: "parent",
  caption: "Basic Client-Server Echo Program",
  code-frame(
    grid(
    columns: (1fr,1fr),
    inset: 7.5pt,
    align: top,
    // gutter: 3.25pt,

    [#figure(
      caption: "Server Code",
      sourcecode[```py
      import socket

      HOST = "127.0.0.1"
      PORT = 65432 # arbitrary port number

      with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind((HOST, PORT))
        s.listen()
        conn, addr = s.accept()
        with conn:
          print(f"Connected by {addr}")
          while True:
            data = conn.recv(1024)
            if not data:
              break
            conn.sendall(data)
      ```]
    )<fig:echo-server>],

    [#figure(
      caption: "Client Code",
      sourcecode[```py
      import socket

      HOST = "127.0.0.1"
      PORT = 65432 # must be the same port as the server

      with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.connect((HOST, PORT))
        s.sendall(b"Hello, world")
        data = s.recv(1024)

      print(f"Received {data!r}")
      ```]
    )<fig:echo-client>]
  ))
)<fig:echo>

@fig:echo shows the source codes for a simple client-server program, where the server merely echoes what a client connecting to it sends over.
As can be seen on @fig:echo-server, there's way more code for the server compared to the client in @fig:echo-client.
This just says that there's more work on the server side, which frankly is the purpose of the server and having a server anyway.

Let me try explaining what's going on in each of the source codes line-by-line.
Let's start with the server-side code.
Firstly, after initiating a socket instance with `socket.socket(socket.AF_INET, socket.SOCK_STREAM)`, you *bind* the socket to the indicated host address and port with `s.bind((HOST, PORT))`, meaning your socket will be associated with that IP address and port number.
`s.listen()` tells the server to be a listening socket, which allows it to accept connections from clients.
`s.accept()` is the piece of code that tells the server to wait for connections and accept when a client does connect.
This halts execution until a connection is made.
When a connection _is_ made, two values are returned -- `conn` and `addr` -- which are the socket object used to communicate and the address of the connection, respectively.
While the connection is open and active, the server receives from the connection with `data = conn.recv(1024)`.
The data is then sent back to the connection with `conn.sendall(data)`.

The client-side code is much simpler.
The client connects to the socket of the server with `s.connect((HOST, PORT))`.
It then sends `"Hello, world"` with `s.sendall()`.
Then it receives from the server with `s.recv()`.
The `with` statement automatically closes the socket.

The tutorial article points out flaws in the code as it is now, (a) the server only handles one connection and immediately closes it after, and (b) the server and client only send and receive 1024 bytes when the message may be more than that.
And so there is a section dedicated to discussing solutions for these two problems.

= Concurrency

There are a couple approaches and libraries that can be used in tackling concurrency.
One popular approach is to use the `threading` module and make use of the power of threads to handle multiple connections.
In this journal, we looked at the other approach, using the `selectors` module.
This works by handling multiple asynchronous I/O operations concurrently without using threads.
The `selectors` module allows one to register file objects and efficiently wait for them to complete and be ready.
This is called *I/O Multiplexing*.

The code for multi-connection and contiguous data sending and receiving can be found in the #link(<appendix>)[Appendix].
In simpler terms, it allows the program to multitask and juggle multiple operations such as send and receive calls to connections.

@app:multiconn-server shows the source code for the server that can handle multiconnections.

#figure(
  placement: auto,
  scope: "parent",
  caption: "Running the Multi-connection Program",
  sourcecode()[```sh
  # server
  $ py server.py
  Listening on 127.0.0.1:65432
  Accepted connection from ('127.0.0.1', 65529)
  Accepted connection from ('127.0.0.1', 65530)
  Echoing b'Message 1 from client.' to ('127.0.0.1', 65529)
  Echoing b'Message 1 from client.' to ('127.0.0.1', 65530)
  Echoing b'Message 2 from client.' to ('127.0.0.1', 65529)
  Echoing b'Message 2 from client.' to ('127.0.0.1', 65530)
  Closing connection to ('127.0.0.1', 65529)
  Closing connection to ('127.0.0.1', 65530)

  # client
  $ py client.py
  Starting connection 1 to ('127.0.0.1', 65432)
  Starting connection 2 to ('127.0.0.1', 65432)
  Sending b'Message 1 from client.' to connection 1
  Sending b'Message 1 from client.' to connection 2
  Received b'Message 1 from client.' from connection 1
  Sending b'Message 2 from client.' to connection 1
  Sending b'Message 2 from client.' to connection 2
  Received b'Message 2 from client.' from connection 1
  Closing connection 1
  Received b'Message 1 from client.Message 2 from client.' from connection 2
  Closing connection 2
  ```]
)<fig:multiconn-logs>

@fig:multiconn-logs shows the output of running the two codes simultaneously.
We can see that client makes two connections to the server concurrently.
We can also see that the two connections aren't blocking each other.
This means that each doesn't wait for the other to finish all its operations at once before proceeding with the other.

One question that may be itching in the back of your head may be "why use the *single-threaded event loop* approach with the `selectors` module instead of the *thread-per-client* approach with the `threading` module?"
Excellent question.
The decision is a matter of scalability.

The problem with the thread-per-client approach is when hundreds of clients are connecting to your server.
Unless you have a powerful processing unit (CPU), managing these hundreds of threads will become an overhead, meaning it will ultimately cost more computing resource to manage the threads than perform what the threads are spawned for.
The single-threaded event loop avoids this and performs in the spirit of pure concurrency.
It could be argued, however, that we could try a hybrid approach, combining the power of single-threaded event loop and multiple threading.
That would be a question to be answered some other time.

As a coder, I found that handling multiple clients is quite the thing you have to learn.
The different techniques that can be used are very impressive, I'm curious to know other out-of-the-box approaches that will or have been discovered.
Multi-threading is an easier approach to implement, it opens the door to parallelism for one who hasn't opened it yet.
Despite the selectors approach being more difficult to implement and wrap your mind around, it really gives you an insight into the differences of the two approaches, in terms of performance, scalability, complexity, and etc.
It's a good learning experience.

= Some Real World Use Cases

== Chat with Web Sockets

It's time to try a different method of connecting sockets -- *web sockets*.
In this one, we'll try writing a chat server and client with web sockets.
That means we're going to take advantage of web technologies and incorporate it into our server-client model.

The listing in the appendix -- @app:chat-client, as well as the server code -- @app:chat-server -- is based on this #link("https://www.geeksforgeeks.org/python/simple-chat-room-using-python/")[article].
It makes use of the *WebSocket API* to send and receive from sockets.
This was my first time seeing and using a different protocol prefix (`ws://`).
This protocol prefix signified that the client was connecting to a web socket with host address of `localhost` and port number `65432` in this case.
The client parses the message into a JSON string from an object and sends it to the server with `ws.send()`.

#figure(
  caption: "Chat Client 1",
  image("chat-demo1.png"),
)<fig:chat1>
#figure(
  caption: "Chat Client 2",
  image("chat-demo2.png"),
)<fig:chat2>

@fig:chat1 and @fig:chat2 shows the chat client in action.
Looking at the server code -- @app:chat-server, it uses the `asyncio` module this time instead of `selectors`.
In fact, the `asyncio` module is built on top of the `selectors` module, but with higher-level functions wrapped around it.
Both use the same concept of single-thread event looping, but `asyncio` is a more optimized higher-level module.
@tab:async_vs_selectors shows a comparison of the two modules.
Overall, `asyncio` proves to be a better option for being an optimized abstraction of the `selectors` module.
Asynchronous ideas from other programming languages are utilized in this code.
The server unpacks the JSON string into an object and broadcasts the message to the other clients.

#figure(
  placement: auto,
  scope: "parent",
  caption: [Comparison between `asyncio` and `selectors`],
  table(
    columns: (auto, 1fr,1fr),
    align: (left + horizon, center+horizon, center+horizon),
    inset: (y:10pt),
    table.header(
      align(center)[Factor],
      [`asyncio`],
      [`selectors`]
    ),
    ..(
      [Core Concept],
      [*Cooperative Multitasking*. Uses a single thread with an event loop],
      [*Non-Blocking I/O*. Low-level tool for watching sockets/files]
    ),
    ..(
      [I/O Bound?],
      [Excellent (tasks cooperate by yielding control)],
      [Foundation for `asyncio`; typically wrapped by higher-level tools]
    ),
    ..(
      [Overhead / Resource],
      [*Very Low* (Switching is lightweight function calls)],
      [*Low* (Operates directly on file descriptors)]
    ),
    ..(
      [Scalability],
      [*Highly Scalable* (Easily handle thousands of connections)],
      [*Highly Scalable* (Core mechanism for high-conn servers)]
    ),
    ..(
      [Best used for],
      [High-performance network servers, API calls, Web scraping],
      [Building custom event loops or highly specialized I/O applications]
    ),
  )
)<tab:async_vs_selectors>

#figure(
  caption: "Chat Application Flowchart",
  image("chat_diagram.png")
)<fig:chat-flow>

@fig:chat-flow shows the flow and the functions of the client and server in the application.
The server has simple instructions really.
It's similar to the echo, instead it echoes the message to everyone else.

I would argue that writing a socket-broadcasting program with `asyncio` is way easier than manually managing states with `selectors`.
Writing in higher levels is always more convenient when you're trying to achieve a concept.
Whereas writing in lower levels is suggested when you've achieved that concept and have to engineer it to be better and more performant.

== Pinging with UDP

This section is just a quick sidetrack to test out UDP sockets.
The program is a simple echo but using UDP sockets.
The server (code in @app:ping-server) listens for any pings to it.
The client (code in @app:ping-client) pings the server with a message.
When the server receives the ping, it just echoes what it received from the socket.

#figure(
  caption: "Ping server output",
  image("ping-server.png")
)<fig:ping-server>

#figure(
  caption: "Ping client output",
  image("ping-client.png")
)<fig:ping-client>

I only implemented UDP on a ping echo program, whereas there are plenty more applications for it.
One such is in game networking, that is, playing multiplayer games over the network.
There are a lot of projects on Github showcasing the use of UDP to allow multiplayer gameplay.
#link("https://github.com/OliverKillane/Multiplayer-Game")[This one] is a simple multiplayer game of squares that can be moved around by players.
#link("https://github.com/akapkotel/top-down-multiplayer-shooter")[This one] is another simple multiplayer game of a top-down tank shooter game.

#heading(numbering: none)[Conclusion]

Socket programming shows you the basics of how network devices and programs talk to each other over the network.
Development of socket programs would prove useful to new programmers as it shows you the low-level of how network connections work.

Socket programming is a field, wide and open for learning.
Studying or at the least being able to write programs implementing sockets would be the final nail in the coffin for studying networking.
This would be an innovative and progressive step in networking studies.
With that, the author highly suggests the teaching of socket programming to students for a change of scenery.
In our current computer science curriculum, socket programming would be a niche direction and expand the arsenal of the students as programmers.

#heading(numbering: none)[Afterwords]
All of the code written for this journal by the author can be found on GitHub in #link("https://github.com/29-29/socket-prog-journal")[this repository] (https://github.com/29-29/socket-prog-journal).

// APPENDIX ----------------------------------------------

#pagebreak()
#set page(columns: 1)

#heading("Appendix", numbering: none)<appendix>
#counter(figure.where(kind: raw)).update(0)
#set figure(supplement: "Appendix")
#show figure.where(kind: raw): set block(breakable: true)
#[
  #let filename = "server.py"
  #let path = "../multiconn-echo/" + filename
  #figure(
    caption: "Multi-connection Server",
    sourcefile(file: filename, read(path))
  )<app:multiconn-server>
]
#[
  #let filename = "client.py"
  #let path = "../multiconn-echo/" + filename
  #figure(
    caption: "Multi-connection Client",
    sourcefile(file: filename, read(path))
  )<app:multiconn-client>
]
#[
  #let filename = "server.py"
  #let path = "../chat/" + filename
  #figure(
    caption: "Chat Server",
    sourcefile(file: filename, read(path))
  )<app:chat-server>
]
#[
  #let filename = "client.html"
  #let path = "../chat/" + filename
  #figure(
    caption: "Chat Client",
    sourcefile(file: filename, read(path))
  )<app:chat-client>
]

#[
  #let filename = "server.py"
  #let path = "../ping/" + filename
  #figure(
    caption: "Chat Server",
    sourcefile(file: filename, read(path))
  )<app:ping-server>
]
#[
  #let filename = "client.py"
  #let path = "../ping/" + filename
  #figure(
    caption: "Chat Client",
    sourcefile(file: filename, read(path))
  )<app:ping-client>
]
