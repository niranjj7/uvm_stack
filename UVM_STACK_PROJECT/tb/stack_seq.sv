// No imports - included inside stack_pkg

// DPI-C imports - connect SV to C socket bridge
import "DPI-C" function void dpi_connect();
import "DPI-C" function void dpi_disconnect();
import "DPI-C" function int  dpi_get_transaction(
    output bit       push,
    output bit       pop,
    output bit [7:0] data_in
);

class stack_seq extends uvm_sequence #(stack_txn);

  `uvm_object_utils(stack_seq)

  function new(string name = "stack_seq");
    super.new(name);
  endfunction

  task body();
    stack_txn tx;
    bit       push, pop;
    bit [7:0] data_in;
    int       valid;

    // Connect to Python server
    dpi_connect();
    `uvm_info("SEQ", "Connected to Python stimulus server", UVM_NONE)

    // Keep fetching transactions until Python sends DONE
    forever begin
      valid = dpi_get_transaction(push, pop, data_in);

      if (valid == 0) begin
        `uvm_info("SEQ", "Received DONE from Python. Ending sequence.", UVM_NONE)
        break;
      end

      tx = stack_txn::type_id::create("tx");
      start_item(tx);
      tx.push    = push;
      tx.pop     = pop;
      tx.data_in = data_in;
      finish_item(tx);

      `uvm_info("SEQ", $sformatf("Sent txn: push=%0b pop=%0b data_in=0x%02h",
                tx.push, tx.pop, tx.data_in), UVM_MEDIUM)
    end

    // Disconnect from Python server
    dpi_disconnect();
    `uvm_info("SEQ", "Disconnected from Python server", UVM_NONE)

  endtask

endclass