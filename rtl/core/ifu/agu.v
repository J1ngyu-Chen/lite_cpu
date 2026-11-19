`include "../../define.vh"

module agu(
    input clk,
    input rst_n,
    input en,
    
    input  [`DW-1:0] base,
    input  [`DW-1:0] offset,
    output [`DW-1:0] addr
);
    assign addr = base + offset;

endmodule
