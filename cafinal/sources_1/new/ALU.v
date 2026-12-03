`timescale 1ns / 1ps

module ALU (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  aluCtrl,
    output reg  [31:0] result,
    output wire        zero,
    output wire        lt_flag
);
    always @(*) begin
        case (aluCtrl)
            4'b0000: result = a & b;                                  // AND / ANDI
            4'b0001: result = a | b;                                  // OR / ORI
            4'b0010: result = a + b;                                  // ADD / ADDI
            4'b0011: result = a ^ b;                                  // XOR
            4'b0100: result = a << b[4:0];                            // SLL
            4'b0101: result = a >> b[4:0];                            // SRL
            4'b0110: result = a - b;                                  // SUB
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT / BLT
            4'b1000: result = (a < b) ? 32'd1 : 32'd0;                // SLTU
            default: result = 32'h00000000;
        endcase
    end

    assign zero    = (result == 32'h00000000);
    assign lt_flag = result[0];
endmodule