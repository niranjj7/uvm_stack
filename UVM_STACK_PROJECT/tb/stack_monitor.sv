// No imports - this file is included inside stack_pkg
class stack_monitor extends uvm_monitor;

  virtual stack_if         vif;
  uvm_analysis_port #(stack_txn) ap;

  `uvm_component_utils(stack_monitor)

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual stack_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "stack_monitor: No virtual interface in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    stack_txn tx;
    forever begin
      // Wait for an active operation
      @(posedge vif.clk);
      if (vif.push || vif.pop) begin
        // Sample outputs one cycle later (DUT is clocked)
        @(posedge vif.clk);
        tx          = stack_txn::type_id::create("tx");
        tx.push     = vif.push;
        tx.pop      = vif.pop;
        tx.data_in  = vif.data_in;
        tx.data_out = vif.data_out;
        tx.full     = vif.full;
        tx.empty    = vif.empty;
        ap.write(tx);
      end
    end
  endtask

endclass