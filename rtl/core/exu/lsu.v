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
    input clk_i,
    input rst_ni,

    input         req_valid_i,
    input  [3:0]  op_i,
    input  [31:0] base_i, offset_i,
    input  [31:0] sdata_i,

    output        rsp_valid_o,
    output [31:0] ldata_o,
    
    // Memory Request
    input         mem_req_ready_i,
    output        mem_req_valid_o,
    output [31:0] mem_req_addr_o,
    output        mem_req_wen_o,
    output [31:0] mem_req_wdata_o,
    output [3:0]  mem_req_wstrb_o,

    // Memory Response
    input         mem_rsp_valid_i,
    output        mem_rsp_ready_o,
    input  [31:0] mem_rsp_rdata_i,
    input         mem_rsp_error_i
);

    lsu_agu agu(base_i,offset_i, mem_req_addr_o);

    wire op_lb  = op_i == 4'b0001;
    wire op_lh  = op_i == 4'b0010;
    wire op_lw  = op_i == 4'b0011;
    wire op_lbu = op_i == 4'b0100;
    wire op_lhu = op_i == 4'b0101;
    wire op_sb  = op_i == 4'b1000;
    wire op_sh  = op_i == 4'b1001;
    wire op_sw  = op_i == 4'b1010;

    assign mem_req_wdata_o = op_sb ? sdata_i << (mem_req_addr_o[1:0] << 8):
                           op_sh ? sdata_i << (mem_req_addr_o[1:0] << 8):
                           op_sw ? sdata_i:
                                   32'd0;

    assign mem_req_we_o = op_sb | op_sh | op_sw;

    assign mem_req_wstrb_o = op_sb ? 4'b0001 << mem_req_addr_o[1:0]:
                             op_sh ? 4'b0011 << mem_req_addr_o[1:0]:
                             op_sw ? 4'b1111:
                                     4'b0000;

    assign ldata_o = op_lb  ? {{24{mem_rsp_rdata_i[7]}}, mem_rsp_rdata_i[7:0]}:
                     op_lh  ? {{16{mem_rsp_rdata_i[15]}}, mem_rsp_rdata_i[15:0]}:
                     op_lw  ? mem_rsp_rdata_i[31:0]:
                     op_lbu ? {24'd0, mem_rsp_rdata_i[7:0]}:
                     op_lhu ? {16'd0, mem_rsp_rdata_i[15:0]}:
                              '0;


endmodule

module lsu_agu(
    input  [31:0] base_i,
    input  [31:0] offset_i,
    output [31:0] addr
);

    assign addr = base_i + offset_i;

endmodule
