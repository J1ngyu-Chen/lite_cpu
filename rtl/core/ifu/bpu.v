`include "../../define.vh"

module bpu(
    input  [31:0] base_i, offset_i,
    output        pred_taken_o,
    output [31:0] pred_target_o
);

    assign pred_taken_o = $signed(offset_i) < 0;

    assign pred_target_o = base_i + offset_i;

endmodule
