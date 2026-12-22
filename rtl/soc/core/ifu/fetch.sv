module fetch
  import config_pkg::*;
(
    output logic                     in_ready,
    input  logic [PhysAddrWidth-1:0] in_pc,

    // Memory interface
    input  logic                     mem_req_ready,
    output logic                     mem_req_valid,
    output logic [PhysAddrWidth-1:0] mem_req_addr,

    output logic                     mem_rsp_ready,
    input  logic                     mem_rsp_valid,
    input  logic [InstrWidth-1:0]    mem_rsp_rdata,
    input  logic                     mem_rsp_error,

    input  logic                  out_ready,
    output logic                  out_valid,
    output logic [InstrWidth-1:0] out_instr
);
  
    assign in_ready = mem_req_ready;
    assign mem_req_valid = '1;

    assign mem_req_addr = in_pc;

    assign mem_rsp_ready = out_ready;
    assign out_valid = mem_rsp_valid;
    
    assign out_instr = mem_rsp_rdata;

endmodule
