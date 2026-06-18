"""
stimulus_server.py
------------------
Runs BEFORE QuestaSim simulation starts.
Listens on TCP port 5000 and sends push/pop transactions
to the UVM testbench one at a time via socket.

Transaction format sent to SV (one line per transaction):
  PUSH,<data>     e.g.  PUSH,42
  POP,0           e.g.  POP,0
  DONE,0          signals end of stimulus
"""

import socket
import time
import random

HOST = '127.0.0.1'
PORT = 5000

def generate_transactions():
    """
    Build the list of transactions to send.
    Modify this function to change stimulus pattern.
    """
    txns = []

    # 1. Push 8 values (fill the stack)
    for _ in range(8):
        data = random.randint(0, 255)
        txns.append(f"PUSH,{data}")
        print(f"  [Python] Queued: PUSH {data:#04x}")

    # 2. Pop all 8 values
    for _ in range(8):
        txns.append("POP,0")
        print(f"  [Python] Queued: POP")

    # 3. Random mix of 10 transactions
    for _ in range(10):
        if random.random() > 0.5:
            data = random.randint(0, 255)
            txns.append(f"PUSH,{data}")
            print(f"  [Python] Queued: PUSH {data:#04x}")
        else:
            txns.append("POP,0")
            print(f"  [Python] Queued: POP")

    # End marker
    txns.append("DONE,0")
    return txns

def main():
    print(f"[Python] Stimulus server starting on {HOST}:{PORT}")
    print(f"[Python] Waiting for UVM testbench to connect...")

    transactions = generate_transactions()
    print(f"[Python] {len(transactions)-1} transactions ready.\n")

    # Create server socket
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind((HOST, PORT))
    server.listen(1)

    conn, addr = server.accept()
    print(f"[Python] UVM connected from {addr}")

    for txn in transactions:
        # Wait for a request from SV ("REQ\n")
        data = conn.recv(1024).decode().strip()
        if data == "REQ":
            msg = txn + "\n"
            conn.sendall(msg.encode())
            print(f"[Python] Sent: {txn}")

    conn.close()
    server.close()
    print("[Python] All transactions sent. Server closed.")

if __name__ == "__main__":
    main()