module dff #(
    parameter DW = 1
) (
    input clk,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk) begin
        qout_r <= dnxt;
    end

    assign qout = qout_r; 

endmodule

module dffl#(DW = 1) (
    input clk,
    input lden,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk) begin
        if (lden)
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule

module dffr#(DW = 1) (
    input clk,
    input rst_n,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            qout_r <= {DW{1'b0}};
        else
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule

module dfflr#(DW = 1) (
    input clk,
    input rst_n,
    input lden,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            qout_r <= {DW{1'b0}};
        else if (lden)
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule

module dffrs#(DW = 1) (
    input clk,
    input rst_n,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            qout_r <= {DW{1'b1}};
        else
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule

module dfflrs#(DW = 1) (
    input clk,
    input rst_n,
    input lden,

    input  [DW-1:0] dnxt,
    output [DW-1:0] qout
);
    reg [DW-1:0] qout_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            qout_r <= {DW{1'b1}};
        else if (lden)
            qout_r <= dnxt;
    end

    assign qout = qout_r;

endmodule
