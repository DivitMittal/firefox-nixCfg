"""Exercise the MCP stdio handshake against the packaged violentmonkey-mcp binary."""

import json
import socket
import subprocess
import sys


def request(proc, req_id, method, params):
    proc.stdin.write(
        json.dumps({"jsonrpc": "2.0", "id": req_id, "method": method, "params": params}) + "\n"
    )
    proc.stdin.flush()
    line = proc.stdout.readline()
    if not line:
        raise AssertionError(f"No response to {method}: stderr={proc.stderr.read()!r}")
    msg = json.loads(line)
    assert msg.get("id") == req_id, msg
    assert "error" not in msg, msg
    return msg["result"]


def main():
    binary, expected_version = sys.argv[1], sys.argv[2]
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        port = sock.getsockname()[1]

    proc = subprocess.Popen(
        [
            binary,
            "--port",
            str(port),
            "--pair-file",
            f"{sys.argv[3]}/pairing",
            "--browser",
            "firefox {url}",
        ],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    try:
        init = request(
            proc,
            1,
            "initialize",
            {
                "protocolVersion": "2024-11-05",
                "capabilities": {},
                "clientInfo": {"name": "nix-check", "version": "1.0"},
            },
        )
        assert init["serverInfo"]["name"] == "@violentmonkey/mcp", init
        assert init["serverInfo"]["version"] == expected_version, init

        proc.stdin.write(json.dumps({"jsonrpc": "2.0", "method": "notifications/initialized"}) + "\n")
        proc.stdin.flush()

        tools = request(proc, 2, "tools/list", {})
        tool_names = [t["name"] for t in tools["tools"]]
        assert tool_names == ["vm_status"], tool_names

        status = request(proc, 3, "tools/call", {"name": "vm_status", "arguments": {}})["structuredContent"]
        assert status["connected"] is False, status
        assert status["serverVersion"] == expected_version, status
        assert f"port={port}&token=" in status["connectUrl"], status
        assert status["connectCommand"].startswith('firefox "https://violentmonkey.github.io/mcp_connect.html?'), status
        assert status["connectCommand"].endswith('"'), status
    finally:
        proc.stdin.close()
        rc = proc.wait(timeout=10)

    assert rc == 0, f"expected exit 0, got {rc}: {proc.stderr.read()}"
    print("violentmonkey-mcp stdio handshake OK")


if __name__ == "__main__":
    main()
