// No imports - this file is included inside stack_pkg
class stack_test extends uvm_test;

  stack_env env;

  `uvm_component_utils(stack_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = stack_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    stack_seq seq;
    phase.raise_objection(this);
    seq = stack_seq::type_id::create("seq");
    seq.start(env.agent.seqr);
    #50;
    phase.drop_objection(this);
  endtask

endclass