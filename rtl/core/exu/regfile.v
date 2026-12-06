`include "../../define.vh"

module regfile(
    input clk_i,
    input rst_ni,

    input         wen_i,
    input  [4:0]  waddr_i,
    input  [31:0] wdata_i,

    input  [4:0]  raddr1_i,
    output [31:0] rdata1_o,

    input  [4:0]  raddr2_i,
    output [31:0] rdata2_o,

    input  [4:0]  raddr_spec_i,
    output [31:0] rdata_spec_o
);
    wire [31:0] data_q[31:0];

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin: dff_for_regfile
            if (i == 0) begin: x0_reg
                assign data_q[0] = 32'd0;
            end
            else begin: normal_reg
                wire lden = wen_i & (waddr_i == i);

                dfflr#(32) regfile_r(
                    .clk_i,
                    .rst_ni,
                    .lden_i(lden),
                    .d_i   (wdata_i),
                    .q_o   (data_q[i])
                );
            end
        end
    endgenerate

    assign rdata1_o     = data_q[raddr1_i];
    assign rdata2_o     = data_q[raddr2_i];
    assign rdata_spec_o = data_q[raddr_spec_i];
endmodule
