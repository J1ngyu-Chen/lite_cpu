`include "../../define.vh"

module pc_ctrl(
    input clk,
    input rst_n,

    input  op_jal,
    input  op_jalr,
    input  op_branch,
    input  branch_taken,
    input  mispredict,
    input  [`DW-1:0] pc_cur,
    input  [`DW-1:0] base, offset,
    output [`DW-1:0] pc_next
);
    
    wire cnt_done;
    wire cnt_clear = op_jalr & cnt_done;
    pc_ctrl_cnt cnt(clk, rst_n, cnt_clear, cnt_done);


    wire sel0 = (op_jalr & !cnt_done) | mispredict;
    wire sel1 = op_jalr &  cnt_done;
    wire sel2 = op_jal  | (op_branch & branch_taken);
    
    assign pc_next = sel0 ? pc_cur:
                     sel1 ? base   + offset:
                     sel2 ? pc_cur + offset:
                            pc_cur + 4;

endmodule


module pc_ctrl_cnt (
    input clk,
    input rst_n,

    input  clear,
    output done
);
    wire [1:0] cnt_d, cnt_q;

    assign cnt_d = clear ? 2'd0:
                   done  ? cnt_q:
                           cnt_q + 1;

    pc_ctrl_cnt_spec_dff cnt_r(clk, rst_n, cnt_d, cnt_q);

    assign done = cnt_q == 2;

endmodule

module pc_ctrl_cnt_spec_dff(
    input clk,
    input rst_n,

    input  [1:0] dnxt,
    output [1:0] qout
);
    reg [1:0] qout_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            qout_r <= 2'b10;
        else
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule
