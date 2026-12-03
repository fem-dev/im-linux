```python
import os
import pty
import json
import uuid
import fcntl
import struct
import termios
import asyncio
import signal
import subprocess

from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import HTMLResponse
import uvicorn

app = FastAPI()

HTML = r"""
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Terminal</title>

<link rel="stylesheet"
href="https://cdn.jsdelivr.net/npm/xterm/css/xterm.css">

<script src="https://cdn.jsdelivr.net/npm/xterm/lib/xterm.js"></script>
<script src="https://cdn.jsdelivr.net/npm/xterm-addon-fit/lib/xterm-addon-fit.js"></script>

<style>
* { box-sizing:border-box; }

body {
    margin:0;
    background:#101010;
    color:#ddd;
    font-family:Consolas,monospace;
    height:100vh;
    overflow:hidden;
}

.top {
    height:38px;
    background:#181818;
    border-bottom:1px solid #292929;
    display:flex;
    align-items:center;
    padding:0 15px;
    font-size:12px;
    color:#888;
}

.dot {
    width:8px;
    height:8px;
    background:#888;
    border-radius:50%;
    margin-right:8px;
}

#terminal {
    height:calc(100vh - 38px);
    padding:12px;
    opacity:0;
    transform:translateY(12px);
    animation:enter .5s ease forwards;
}

@keyframes enter {
    to { opacity:1; transform:translateY(0); }
}

#start {
    position:fixed;
    inset:38px 0 0;
    background:#101010;
    padding:35px;
    z-index:5;
}

button {
    background:#222;
    border:1px solid #444;
    color:#ddd;
    padding:9px 15px;
    cursor:pointer;
    font-family:inherit;
}

button:hover { background:#333; }

.muted { color:#777; font-size:12px; }
</style>
</head>

<body>

<div class="top">
    <span class="dot"></span>
    <span id="title">SYSTEM TERMINAL</span>
</div>

<div id="start">
    <div id="intro"></div>
    <p class="muted">PRESS ENTER TO OPEN A NEW TERMINAL</p>
    <button onclick="newTerminal()">NEW TERMINAL</button>
</div>

<div id="terminal"></div>

<script>
const params = new URLSearchParams(location.search);
const isTerminal = location.pathname.startsWith("/terminal/");

function typeText(element, text, speed=28) {
    return new Promise(resolve => {
        let i=0;
        function next() {
            if(i < text.length) {
                element.textContent += text[i++];
                setTimeout(next,speed);
            } else resolve();
        }
        next();
    });
}

async function newTerminal() {
    const id = crypto.randomUUID();
    window.open("/terminal/"+id, "_blank");
}

if(!isTerminal) {
    const intro = document.getElementById("intro");

    (async()=>{
        await typeText(intro, "INITIALIZING SYSTEM...\n", 35);
        await typeText(intro, "ENVIRONMENT READY.\n", 30);
        await typeText(intro, "TERMINAL SERVICE ONLINE.\n\n", 30);
    })();

    document.addEventListener("keydown", e=>{
        if(e.key==="Enter" && !e.repeat) newTerminal();
    });

} else {
    document.getElementById("start").remove();

    const id = location.pathname.split("/").pop();
    document.getElementById("title").textContent =
        "TERMINAL / " + id.slice(0,8);

    const term = new Terminal({
        cursorBlink:true,
        fontSize:14,
        fontFamily:"Consolas, monospace",
        theme:{
            background:"#101010",
            foreground:"#cccccc",
            cursor:"#cccccc",
            selectionBackground:"#444444"
        }
    });

    const fit = new FitAddon.FitAddon();
    term.loadAddon(fit);
    term.open(document.getElementById("terminal"));
    fit.fit();

    const wsProtocol = location.protocol==="https:" ? "wss:" : "ws:";
    const ws = new WebSocket(
        wsProtocol+"//"+location.host+"/ws/"+id
    );

    ws.onopen = ()=>{
        term.write("\r\n");
        term.write("\x1b[90mConnecting to shell...\x1b[0m\r\n");
        ws.send(JSON.stringify({
            type:"resize",
            cols:term.cols,
            rows:term.rows
        }));
    };

    ws.onmessage = event => {
        term.write(event.data);
    };

    ws.onclose = ()=>{
        term.write("\r\n\x1b[90mConnection closed.\x1b[0m\r\n");
    };

    term.onData(data=>{
        if(ws.readyState===WebSocket.OPEN) {
            ws.send(JSON.stringify({
                type:"input",
                data:data
            }));
        }
    });

    window.addEventListener("resize",()=>{
        fit.fit();
        if(ws.readyState===WebSocket.OPEN) {
            ws.send(JSON.stringify({
                type:"resize",
                cols:term.cols,
                rows:term.rows
            }));
        }
    });
}
</script>

</body>
</html>
"""


@app.get("/")
async def home():
    return HTMLResponse(HTML)


@app.get("/terminal/{terminal_id}")
async def terminal(terminal_id: str):
    return HTMLResponse(HTML)


@app.websocket("/ws/{terminal_id}")
async def shell(websocket: WebSocket, terminal_id: str):
    await websocket.accept()

    master, slave = pty.openpty()

    process = subprocess.Popen(
        ["/bin/bash", "-i"],
        stdin=slave,
        stdout=slave,
        stderr=slave,
        start_new_session=True,
        cwd=os.getcwd()
    )

    os.close(slave)

    loop = asyncio.get_running_loop()
    queue = asyncio.Queue()

    def read_output():
        try:
            data = os.read(master, 4096)
            if data:
                loop.call_soon_threadsafe(queue.put_nowait, data)
        except OSError:
            loop.call_soon_threadsafe(queue.put_nowait, None)

    loop.add_reader(master, read_output)

    async def sender():
        while True:
            data = await queue.get()
            if data is None:
                break
            await websocket.send_text(data.decode("utf-8", errors="replace"))

    async def receiver():
        while True:
            message = json.loads(await websocket.receive_text())

            if message["type"] == "input":
                os.write(master, message["data"].encode())

            elif message["type"] == "resize":
                size = struct.pack(
                    "HHHH",
                    message["rows"],
                    message["cols"],
                    0, 0
                )
                fcntl.ioctl(master, termios.TIOCSWINSZ, size)

    sender_task = asyncio.create_task(sender())
    receiver_task = asyncio.create_task(receiver())

    try:
        done, pending = await asyncio.wait(
            [sender_task, receiver_task],
            return_when=asyncio.FIRST_COMPLETED
        )

    except WebSocketDisconnect:
        pass

    finally:
        loop.remove_reader(master)

        sender_task.cancel()
        receiver_task.cancel()

        try:
            os.killpg(process.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass

        process.wait()
        os.close(master)


if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=6767)
```
