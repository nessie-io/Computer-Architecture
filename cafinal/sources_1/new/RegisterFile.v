`timescale 1ns / 1ps

module RegisterFile (
    input  wire        clk,
    input  wire        rst,
    input  wire        regWrite,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] writeData,
    output wire [31:0] readData1,
    output wire [31:0] readData2
);
    reg [31:0] regs [0:31];
    integer i;

    assign readData1 = (rs1 == 5'd0) ? 32'h00000000 : regs[rs1];
    assign readData2 = (rs2 == 5'd0) ? 32'h00000000 : regs[rs2];

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'h00000000;
        end else if (regWrite && (rd != 5'd0)) begin
            regs[rd] <= writeData;
        end
    end
endmodule