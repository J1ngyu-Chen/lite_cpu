`include "../../define.svh"

module fetch(
    output logic        pc_ready,
    input  logic [31:0] pc,

    // Memory interface
    input  logic        mem_req_ready,
    output logic        mem_req_valid,
    output logic [31:0] mem_req_addr,

    output logic        mem_rsp_ready,
    input  logic        mem_rsp_valid,
    input  logic [31:0] mem_rsp_rdata,
    input  logic        mem_rsp_error,

    input  logic        instr_ready,
    output logic        instr_valid,
    output logic [31:0] instr
);
  
    assign pc_ready = mem_req_ready;
    assign mem_req_valid = '1;

    assign mem_req_addr = pc;

    assign mem_rsp_ready = instr_ready;
    assign instr_valid = mem_rsp_valid;
    
    assign instr = mem_rsp_rdata;

endmodule
