// No imports - this file is included inside stack_pkg
class stack_scoreboard extends uvm_scoreboard;

  uvm_analysis_imp #(stack_txn, stack_scoreboard) imp;

  bit [7:0] ref_stack[$];  // reference model (max 8 entries)
  int       pass_count;
  int       fail_count;

  `uvm_component_utils(stack_scoreboard)

  function new(string name, uvm_component parent);
    super.new(name, parent);
    imp = new("imp", this);
  endfunction

  function void write(stack_txn tx);
    // --- PUSH ---
    if (tx.push && ref_stack.size() < 8) begin
      ref_stack.push_back(tx.data_in);
      `uvm_info("SB", $sformatf("PUSH 0x%02h  | depth=%0d",
                tx.data_in, ref_stack.size()), UVM_MEDIUM)
    end

    // --- POP ---
    if (tx.pop && ref_stack.size() > 0) begin
      bit [7:0] expected = ref_stack.pop_back();
      if (expected === tx.data_out) begin
        `uvm_info("SB", $sformatf("POP  PASS  | expected=0x%02h  got=0x%02h",
                  expected, tx.data_out), UVM_MEDIUM)
        pass_count++;
      end else begin
        `uvm_error("SB", $sformatf("POP  FAIL  | expected=0x%02h  got=0x%02h",
                   expected, tx.data_out))
        fail_count++;
      end
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("TEST DONE | PASS=%0d  FAIL=%0d",
              pass_count, fail_count), UVM_NONE)
  endfunction

endclass