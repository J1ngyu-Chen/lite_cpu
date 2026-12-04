module dff #(
    parameter Width = 1
) (
    input clk_i,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i) begin
        r <= d_i;
    end

    assign q_o = r; 

endmodule

module dffl#(Width = 1) (
    input clk_i,
    input lden_i,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i) begin
        if (lden_i)
            r <= d_i;
    end

    assign q_o = r;

endmodule

module dffr#(Width = 1) (
    input clk_i,
    input rst_ni,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni)
            r <= {Width{1'b0}};
        else
            r <= d_i;
    end

    assign q_o = r;

endmodule

module dfflr#(Width = 1) (
    input clk_i,
    input rst_ni,
    input lden_i,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni)
            r <= {Width{1'b0}};
        else if (lden_i)
            r <= d_i;
    end

    assign q_o = r;

endmodule

module dffrs#(Width = 1) (
    input clk_i,
    input rst_ni,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni)
            r <= {Width{1'b1}};
        else
            r <= d_i;
    end

    assign q_o = r;

endmodule

module dfflrs#(Width = 1) (
    input clk_i,
    input rst_ni,
    input lden_i,

    input  [Width-1:0] d_i,
    output [Width-1:0] q_o
);
    reg [Width-1:0] r;

    always @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni)
            r <= {Width{1'b1}};
        else if (lden_i)
            r <= d_i;
    end

    assign q_o = r;

endmodule
