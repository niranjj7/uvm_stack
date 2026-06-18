/*
 * socket_bridge.c
 * ---------------
 * DPI-C bridge between SystemVerilog (UVM) and Python socket server.
 * Compiled by QuestaSim alongside the SV code.
 *
 * SV calls:
 *   dpi_connect()              -- connect to Python server once
 *   dpi_get_transaction(push, pop, data_in)  -- request next txn
 *   dpi_disconnect()           -- close socket at end
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
  #include <winsock2.h>
  #pragma comment(lib, "ws2_32.lib")
  typedef SOCKET sock_t;
  #define CLOSE_SOCK(s) closesocket(s)
#else
  #include <sys/socket.h>
  #include <arpa/inet.h>
  #include <unistd.h>
  typedef int sock_t;
  #define CLOSE_SOCK(s) close(s)
#endif

#include "svdpi.h"

#define HOST "127.0.0.1"
#define PORT 5000
#define BUF  256

static sock_t client_sock = -1;

/* Called once from SV to connect to Python server */
void dpi_connect() {
#ifdef _WIN32
    WSADATA wsa;
    WSAStartup(MAKEWORD(2,2), &wsa);
#endif
    struct sockaddr_in srv;
    client_sock = socket(AF_INET, SOCK_STREAM, 0);
    srv.sin_family      = AF_INET;
    srv.sin_port        = htons(PORT);
    srv.sin_addr.s_addr = inet_addr(HOST);

    int attempts = 0;
    while (connect(client_sock, (struct sockaddr*)&srv, sizeof(srv)) < 0) {
        printf("[DPI-C] Waiting for Python server... attempt %d\n", ++attempts);
#ifdef _WIN32
        Sleep(500);
#else
        usleep(500000);
#endif
        if (attempts > 20) {
            printf("[DPI-C] ERROR: Could not connect to Python server!\n");
            exit(1);
        }
    }
    printf("[DPI-C] Connected to Python stimulus server.\n");
}

/*
 * Called once per transaction from SV sequence.
 * Returns 1 if valid transaction, 0 if DONE (end of stimulus).
 * Output args: push, pop, data_in are written back to SV.
 */
int dpi_get_transaction(svBitVecVal* push,
                        svBitVecVal* pop,
                        svBitVecVal* data_in) {
    char buf[BUF];

    /* Send request to Python */
    send(client_sock, "REQ\n", 4, 0);

    /* Receive response */
    memset(buf, 0, BUF);
    recv(client_sock, buf, BUF-1, 0);

    /* Strip newline */
    buf[strcspn(buf, "\r\n")] = 0;

    printf("[DPI-C] Received: %s\n", buf);

    if (strncmp(buf, "DONE", 4) == 0) {
        return 0;  /* Signal end to SV */
    }

    char op[8];
    int  val = 0;
    sscanf(buf, "%[^,],%d", op, &val);

    if (strcmp(op, "PUSH") == 0) {
        *push    = 1;
        *pop     = 0;
        *data_in = (svBitVecVal)val;
    } else {
        *push    = 0;
        *pop     = 1;
        *data_in = 0;
    }

    return 1;  /* Valid transaction */
}

/* Called once from SV at end of test */
void dpi_disconnect() {
    if (client_sock >= 0) {
        CLOSE_SOCK(client_sock);
#ifdef _WIN32
        WSACleanup();
#endif
        printf("[DPI-C] Socket closed.\n");
    }
}