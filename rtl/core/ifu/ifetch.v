`include "../../define.vh"

module ifetch(
    input clk,
    input rst_n,
    input en,

    input  [31:0] pc_cur,

    // Memory Request
    output        mem_req_valid,
    input         mem_req_ready,
    output [31:0] mem_req_addr,

    // Memory Response
    input         mem_rsp_valid,
    output        mem_rsp_ready,
    input  [31:0] mem_rsp_rdata,
    input         mem_rsp_error,

    output [31:0] instr
);

endmodule
