module stack_dut(
  input clk, reset,
  input push, pop,
  input [7:0] data_in,
  output reg [7:0] data_out,
  output reg full, empty
);
  reg [7:0] stack[0:7];
  integer sp;
  always @(posedge clk or posedge reset) begin
    if(reset) begin
      sp = -1;
      empty = 1;
      full = 0;
    end else begin
      if(push && !full) begin
        sp = sp + 1;
        stack[sp] = data_in;
      end
      if(pop && !empty) begin
        data_out = stack[sp];
        sp = sp - 1;
      end
      empty = (sp == -1);
      full  = (sp == 7);
    end
  end
endmodule