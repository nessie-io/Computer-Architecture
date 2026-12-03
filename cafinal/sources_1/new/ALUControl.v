`timescale 1ns / 1ps

module ALUControl (
    input  wire [1:0] aluOp,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    output reg  [3:0] aluCtrl
);
    always @(*) begin
        case (aluOp)
            2'b00: aluCtrl = 4'b0010; // ADD (lw, sw, jalr)

            2'b01: begin // Branch comparisons
                case (funct3)
                    3'b000, 3'b001: aluCtrl = 4'b0110; // BEQ / BNE -> SUB
                    3'b100, 3'b101: aluCtrl = 4'b0111; // BLT [NEW] / BGE -> SLT
                    3'b110, 3'b111: aluCtrl = 4'b1000; // BLTU / BGEU -> SLTU
                    default:        aluCtrl = 4'b0110;
                endcase
            end

            2'b10: begin // R-type
                case (funct3)
                    3'b000:  aluCtrl = funct7_5 ? 4'b0110 : 4'b0010; // SUB / ADD
                    3'b111:  aluCtrl = 4'b0000; // AND
                    3'b110:  aluCtrl = 4'b0001; // OR
                    3'b100:  aluCtrl = 4'b0011; // XOR
                    3'b010:  aluCtrl = 4'b0111; // SLT
                    3'b011:  aluCtrl = 4'b1000; // SLTU
                    3'b001:  aluCtrl = 4'b0100; // SLL
                    3'b101:  aluCtrl = 4'b0101; // SRL
                    default: aluCtrl = 4'b0010;
                endcase
            end

            2'b11: begin // I-type ALU
                case (funct3)
                    3'b000:  aluCtrl = 4'b0010; // ADDI
                    3'b111:  aluCtrl = 4'b0000; // ANDI [NEW]
                    3'b110:  aluCtrl = 4'b0001; // ORI
                    3'b100:  aluCtrl = 4'b0011; // XORI
                    3'b010:  aluCtrl = 4'b0111; // SLTI
                    3'b011:  aluCtrl = 4'b1000; // SLTIU
                    3'b001:  aluCtrl = 4'b0100; // SLLI
                    3'b101:  aluCtrl = 4'b0101; // SRLI
                    default: aluCtrl = 4'b0010;
                endcase
            end

            default: aluCtrl = 4'b0010;
        endcase
    end
endmodule