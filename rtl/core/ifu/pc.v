`include "../../define.vh"

module pc(
    input clk_i,
    input rst_ni,
    
    input  [31:0] pc_next_i,
    output [31:0] pc_cur_o
);
    dffr #(
        .Width(32)
     ) dffr (
        .clk_i,
        .rst_ni,
        .d_i   (pc_next_i),
        .q_o   (pc_cur_o)
    );

endmodule
