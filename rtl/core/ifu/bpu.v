`include "../../define.vh"

module bpu(
    input [`DW-1:0] offset,
    output branch_taken
);
    assign branch_taken = $signed(offset) < 0;

endmodule
