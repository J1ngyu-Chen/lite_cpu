`include "../../define.vh"

module pc(
    input clk_i,
    input rst_ni,
    
    input  [31:0] pc_next,
    output [31:0] pc_cur
);
    dffr #(
        .Width(32)
     ) dffr (
        .clk_i,
        .rst_ni,
        .d_i   (pc_next),
        .q_o   (pc_cur)
    );

endmodule
