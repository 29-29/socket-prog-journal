import asyncio
import websockets
import json

clients = set()
user_id_counter = 0

async def handle(ws):
  global user_id_counter
  user_id_counter += 1
  username = f"User{user_id_counter}"
  ws.username = username

  clients.add(ws)
  print(f"[{username}] with uuid:{ws.id} connected from {ws.remote_address}")
  await ws.send(json.dumps({"type": "username","data": username}))

  try:
    async for msg in ws:
      msgObj = json.loads(msg)
      # print(msgObj["content"])
      await asyncio.gather(*[
        c.send(json.dumps({"type": "chat","data": msgObj["content"],"sender": username})) for c in clients if c != ws
      ])
  except websockets.exceptions.ConnectionClosed:
    pass
  finally:
    clients.remove(ws)

async def main():
  async with websockets.serve(handle, "localhost", 65432):
    print("Server running at ws://localhost:65432")
    await asyncio.Future()

if __name__ == "__main__":
  asyncio.run(main())
