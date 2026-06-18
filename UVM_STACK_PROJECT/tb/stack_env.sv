// No imports - this file is included inside stack_pkg
class stack_env extends uvm_env;
 
  stack_agent      agent;
  stack_scoreboard sb;
 
  `uvm_component_utils(stack_env)
 
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
 
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = stack_agent::type_id::create("agent", this);
    sb    = stack_scoreboard::type_id::create("sb",    this);
  endfunction
 
  function void connect_phase(uvm_phase phase);
    agent.mon.ap.connect(sb.imp);
  endfunction
 
endclass