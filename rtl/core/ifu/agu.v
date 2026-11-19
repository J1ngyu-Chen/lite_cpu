/*
    00 default
    01 jal
    10 br
*/

module agu(
    input clk,
    input rst_n,
    input en,
    
    input  [1:0]  op,
    input  [63:0] base,
    input  [63:0] offset,
    input         branch_taken,
    output [63:0] pc
);
    wire [63:0] pc_d;

    assign pc_d = (op == 2'b01)                ? base + offset:
                  (op == 2'b10 & branch_taken) ? pc + offset:
                                                 pc + 64'd4;

    dfflr#(64) dff_pc(clk, rst_n, en, pc_d, pc);

endmodule
