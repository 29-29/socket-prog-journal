import asyncio
import websockets

clients = set()

async def handle(ws):
  clients.add(ws)
  try:
    async for msg in ws:
      await asyncio.gather(*[
        c.send(msg) for c in clients if c != ws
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
