// No imports - this file is included inside stack_pkg
class stack_driver extends uvm_driver #(stack_txn);

  virtual stack_if vif;

  `uvm_component_utils(stack_driver)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual stack_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "stack_driver: No virtual interface in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    stack_txn tx;
    // Initialise all driven signals
    vif.push    <= 0;
    vif.pop     <= 0;
    vif.data_in <= 0;
    forever begin
      seq_item_port.get_next_item(tx);
      // Drive on rising edge
      @(posedge vif.clk);
      vif.push    <= tx.push;
      vif.pop     <= tx.pop;
      vif.data_in <= tx.data_in;
      // Hold for one cycle then deassert
      @(posedge vif.clk);
      vif.push <= 0;
      vif.pop  <= 0;
      seq_item_port.item_done();
    end
  endtask

endclass