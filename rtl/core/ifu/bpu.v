module bpu(
    input clk,
    input rst_n,
    input en,

    input [63:0] offset,
    output branch_taken
);
    assign branch_taken = $signed(offset) < 0;

endmodule
