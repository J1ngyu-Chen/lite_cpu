`include "../../define.vh"

module regfile(
    input clk,
    input rst_n,

    input         wen,
    input  [4:0]  waddr,
    input  [31:0] wdata,

    input  [4:0]  raddr1,
    output [31:0] rdata1,

    input  [4:0]  raddr2,
    output [31:0] rdata2
);
    wire [31:0] dout_q[31:0];

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin: dff_for_regfile
            if (i == 0) begin: x0_reg
                assign dout_q[0] = 32'd0;
            end
            else begin: normal_reg
                wire lden = wen & (waddr == i);

                dfflr#(32) regfile_r(
                    clk,
                    rst_n,
                    lden,
                    wdata,
                    dout_q[i]
                );
            end

        end
    endgenerate

    assign rdata1 = dout_q[raddr1];
    assign rdata2 = dout_q[raddr2];
    
endmodule
