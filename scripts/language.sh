#!/bin/sh
# Read the compositor's real keyboard group, rather than the Xwayland group.
exec python3 - <<'PYCODE'
import json, os, socket, struct, sys

def read_exact(sock, size):
    result = b''
    while len(result) < size:
        chunk = sock.recv(size - len(result))
        if not chunk:
            raise OSError('Wayfire disconnected')
        result += chunk
    return result

try:
    with socket.socket(socket.AF_UNIX) as sock:
        sock.settimeout(2)
        sock.connect(os.environ['WAYFIRE_SOCKET'])
        payload = json.dumps({'method': 'wayfire/get-keyboard-state', 'data': {}}).encode()
        sock.sendall(struct.pack('<I', len(payload)) + payload)
        size = struct.unpack('<I', read_exact(sock, 4))[0]
        if size > 65536:
            raise ValueError('Invalid reply size')
        state = json.loads(read_exact(sock, size))
        index = state['layout-index']
        print(('EN', 'RU')[index] if index in (0, 1) else state['layout'])
except (OSError, KeyError, ValueError) as error:
    print('--')
    print(f'Wayfire keyboard state: {error}', file=sys.stderr)
PYCODE
