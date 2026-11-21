`include "../../define.vh"

module pc(
    input clk,
    input rst_n,
    input en,
    
    input  [`DW-1:0] pc_next,
    output [`DW-1:0] pc_cur
);
    dfflr#(`DW) pc_r(clk, rst_n, en, pc_next, pc);

endmodule
