`include "../../define.vh"

module regfile(
    input clk,
    input rst_n,

    input            wen,
    input  [4:0]     waddr,
    input  [`DW-1:0] wdata,

    input  [4:0]     raddr0,
    output [`DW-1:0] rdata0,

    input  [4:0]     raddr1,
    output [`DW-1:0] rdata1
);
    wire [`DW-1:0] dout_q[31:0];

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin: dff_for_regfile
            if (i == 0) begin: x0_reg
                assign dout_q[0] = `DW'd0;
            end
            else begin: normal_reg
                wire lden = wen & (waddr == i);
                dfflr#(`DW) dff(clk, rst_n, lden, wdata, dout_q[i]);
            end

        end
    endgenerate

    assign rdata0 = dout_q[raddr0];
    assign rdata1 = dout_q[raddr1];
    
endmodule
