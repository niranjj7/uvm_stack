# UVM Stack Verification Project

A UVM-based verification environment for a simple 8-deep, 8-bit hardware **stack** (LIFO), with stimulus driven from an external **Python server** over a TCP socket via a **DPI-C bridge**.

Instead of generating stimulus inside SystemVerilog, transactions are produced by a Python process and streamed into the UVM sequence at run time. This makes it easy to change test patterns without recompiling the testbench.

## Architecture

```
  Python stimulus_server.py            QuestaSim (UVM testbench)
  ┌──────────────────────┐   TCP/5000  ┌───────────────────────────────┐
  │ generate PUSH/POP/    │ <─────────> │ stack_seq ── DPI-C ── C bridge│
  │ DONE transactions     │  REQ / txn  │     │                         │
  └──────────────────────┘             │  driver → DUT (stack_dut)      │
                                        │  monitor → scoreboard          │
                                        └───────────────────────────────┘
```

1. `stimulus_server.py` starts first, listens on `127.0.0.1:5000`, and queues a stream of `PUSH,<data>` / `POP,0` transactions terminated by `DONE,0`.
2. The UVM sequence (`stack_seq`) calls into the DPI-C bridge (`socket_bridge.c`), which sends `REQ` and receives one transaction at a time.
3. The driver applies each transaction to the DUT through the `stack_if` interface; the monitor and scoreboard check results.

## Directory layout

| Path | Description |
|------|-------------|
| `dut/stack_dut.sv` | Design under test — 8-entry, 8-bit stack with `push`/`pop`, `full`/`empty` flags |
| `tb/` | UVM testbench (agent, driver, monitor, sequencer, sequence, scoreboard, env, test, top, interface, transaction, package) |
| `dpi/socket_bridge.c` | DPI-C bridge connecting SystemVerilog to the Python TCP server |
| `dpi/socket_bridge.dll` | Prebuilt bridge library (Windows) |
| `python/stimulus_server.py` | TCP stimulus generator |
| `UVM_Stack_Project_Documentation_bec.pdf` | Full project documentation |

## DUT summary

`stack_dut` is a synchronous LIFO with:
- 8 entries of 8 bits (`stack[0:7]`)
- inputs: `clk`, `reset`, `push`, `pop`, `data_in[7:0]`
- outputs: `data_out[7:0]`, `full`, `empty`

## Running the simulation

> Requires QuestaSim/ModelSim (with UVM) and Python 3. The DPI bridge must be compiled for your platform (a Windows `.dll` is included).

1. **Start the Python stimulus server first** (it must be listening before simulation connects):
   ```bash
   python python/stimulus_server.py
   ```
2. **Run the UVM testbench** in QuestaSim, compiling the DUT, the `tb/` sources, and the DPI bridge, then `run_test("stack_test")` via `tb/stack_top.sv`. Example flow:
   ```tcl
   vlib work
   vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm.sv \
        dut/stack_dut.sv tb/stack_if.sv tb/stack_pkg.sv tb/stack_top.sv
   # compile dpi/socket_bridge.c into a shared lib and pass with -sv_lib
   vsim -sv_lib dpi/socket_bridge top -do "run -all"
   ```

To change the test pattern, edit `generate_transactions()` in `python/stimulus_server.py` — no SystemVerilog recompilation needed.

## Documentation

See `UVM_Stack_Project_Documentation_bec.pdf` for the complete write-up.
