`include "../../define.vh"

module ifetch(
    input clk_i,
    input rst_ni,

    input  [31:0] pc_cur_i,

    // Memory Request
    input         mem_req_ready_i,
    output        mem_req_valid_o,
    output [31:0] mem_req_addr_o,

    // Memory Response
    output        mem_rsp_ready_o,
    input         mem_rsp_valid_i,
    input  [31:0] mem_rsp_rdata_i,
    input         mem_rsp_error_i,

    output [31:0] instr_o
);

endmodule
