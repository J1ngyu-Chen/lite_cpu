`include "../../define.vh"

module pc(
    input clk,
    input rst_n,
    input en,
    
    input  [31:0] pc_next,
    output [31:0] pc_cur
);
    dfflr#(32) pc_r(clk, rst_n, en, pc_next, pc);

endmodule
