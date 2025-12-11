import socket
import time

HOST = "127.0.0.1"
PORT = 65432

message = b"PING"

with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
  start_time = time.time()

  s.sendto(message, (HOST,PORT))
  print(f"Sent: {message.decode()}")

  data, addr = s.recvfrom(1024)
  end_time = time.time()
  rtt_ms = (end_time - start_time) * 1000

  print(f"Received reply from {addr}: {data.decode()}")
  print(f"Delay (RTT): {rtt_ms:.2f} ms")
