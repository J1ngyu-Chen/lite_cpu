module bpu
  import config_pkg::*;
(
    input  logic [PhysAddrWidth-1:0] base,
    input  logic [PhysAddrWidth-1:0] offset,

    output logic                     pred_taken,
    output logic [PhysAddrWidth-1:0] pred_target
);

    assign pred_taken = $signed(offset) < 'd0;

    assign pred_target = base + offset;

endmodule
