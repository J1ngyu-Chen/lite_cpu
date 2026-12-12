`include "../../define.svh"

module bpu(
    input  logic [31:0] base,
    input  logic [31:0] offset,

    output logic        pred_taken,
    output logic [31:0] pred_target
);

    assign pred_taken = $signed(offset) < 'd0;

    assign pred_target = base + offset;

endmodule
