`include "../../define.vh"

/*
    0000 nop
    0001 lb
    0010 lh
    0011 lw
    0100 lbu
    0101 lhu
    1000 sb
    1010 sh
    1011 sw
*/

module lsu(
    input clk,
    input rst_n,
    input en,

    input  [3:0]  op,
    input  [31:0] base, offset,
    output [31:0] ldata,
    input  [31:0] sdata,
    
    // Memory Request
    output        mem_req_valid,
    input         mem_req_ready,
    output [31:0] mem_req_addr,
    output        mem_req_write,
    output [31:0] mem_req_wdata,
    output [3:0]  mem_req_wstrb,

    // Memory Response
    input         mem_rsp_valid,
    output        mem_rsp_ready,
    input  [31:0] mem_rsp_rdata,
    input         mem_rsp_error
);
    lsu_agu agu(base,offset, mem_req_addr);

    wire op_lb  = op == 4'b0001;
    wire op_lh  = op == 4'b0010;
    wire op_lw  = op == 4'b0011;
    wire op_lbu = op == 4'b0100;
    wire op_lhu = op == 4'b0101;
    wire op_sb  = op == 4'b1000;
    wire op_sh  = op == 4'b1001;
    wire op_sw  = op == 4'b1010;

    assign mem_req_wdata = op_sb ? sdata << (mem_req_addr[1:0] << 8):
                           op_sh ? sdata << (mem_req_addr[1:0] << 8):
                           op_sw ? sdata:
                                   32'd0;

    assign mem_req_write = op_sb | op_sh | op_sw;

    assign mem_req_wstrb = op_sb ? 4'b0001 << mem_req_addr[1:0]:
                           op_sh ? 4'b0011 << mem_req_addr[1:0]:
                           op_sw ? 4'b1111:
                                   4'b0000;

    assign ldata = op_lb  ? {{24{mem_rsp_rdata[7]}}, mem_rsp_rdata[7:0]}:
                  op_lh  ? {{16{mem_rsp_rdata[15]}}, mem_rsp_rdata[15:0]}:
                  op_lw  ? mem_rsp_rdata[31:0]:
                  op_lbu ? {24'd0, mem_rsp_rdata[7:0]}:
                  op_lhu ? {16'd0, mem_rsp_rdata[15:0]}:
                           32'b0;


endmodule

module lsu_agu(
    input  [31:0] base,
    input  [31:0] offset,
    output [31:0] addr
);
    assign addr = base + offset;

endmodule
