# Guide

This document outlines how to run the code made for the socket programming journal.

## Echo

The server echoes whatever the client sends to it.

Change directory to the `echo` directory with the following command. Make sure you're in the same directory for the following commands.

```bash
cd echo
```

Run the server

```bash
py ./server.py
```

On another terminal, run the client.

```bash
py ./client.py
```

## Multi-connection Echo

The server handles multiple clients and echoes the client's input back to itself. Running one client also emulates multiple connections to the server.

Change directory to `multiconn-echo`

```bash
cd multiconn-echo
```

Run the server

> NOTE: there's problems with using `CTRL+C` to quit this program, you may have to dispose of the terminal as well to terminate the server.

```bash
py ./server.py
```

On a separate terminal, run the client

```bash
py ./client.py
```

## Chat

A web client connects and sends messages to the server. For this one, you have to be within the virtual environment because the `websockets` module isn't built into Python, but I baked it into the virtual environment.

Change directory to `chat`

```bash
cd chat
```

Activate the virtual environment

```bash
# on most shells
./.venv/Scripts/activate

# on Windows particularly
./.venv/Scripts/activate.bat
```

Run the server

```bash
py ./server.py
```

Open the client or multiple clients on the browser, and chat away.
