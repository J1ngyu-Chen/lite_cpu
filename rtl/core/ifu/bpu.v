`include "../../define.vh"

module bpu(
    input [31:0] offset,
    output branch_taken
);
    assign branch_taken = $signed(offset) < 0;

endmodule
