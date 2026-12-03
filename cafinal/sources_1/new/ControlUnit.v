`timescale 1ns / 1ps

module ControlUnit (
    input  wire [6:0] opcode,
    output reg        regWrite,
    output reg        aluSrc,
    output reg        memRead,
    output reg        memWrite,
    output reg        branch,
    output reg        jump,
    output reg        jalr,
    output reg  [1:0] resultSrc, // 00: ALU, 01: Mem, 10: PC+4, 11: Imm (LUI)
    output reg  [1:0] aluOp      // 00: ADD, 01: Branch, 10: R-type, 11: I-type ALU
);
    always @(*) begin
        // Safe defaults
        regWrite  = 1'b0;
        aluSrc    = 1'b0;
        memRead   = 1'b0;
        memWrite  = 1'b0;
        branch    = 1'b0;
        jump      = 1'b0;
        jalr      = 1'b0;
        resultSrc = 2'b00;
        aluOp     = 2'b00;

        case (opcode)
            7'b0110011: begin // R-type (add, sub, and, or, slt, etc.)
                regWrite  = 1'b1;
                aluSrc    = 1'b0;
                resultSrc = 2'b00;
                aluOp     = 2'b10;
            end
            7'b0010011: begin // I-type ALU (addi, ANDI [NEW], ori, etc.)
                regWrite  = 1'b1;
                aluSrc    = 1'b1;
                resultSrc = 2'b00;
                aluOp     = 2'b11;
            end
            7'b0000011: begin // Load (lw)
                regWrite  = 1'b1;
                aluSrc    = 1'b1;
                memRead   = 1'b1;
                resultSrc = 2'b01;
                aluOp     = 2'b00;
            end
            7'b0100011: begin // Store (sw)
                aluSrc    = 1'b1;
                memWrite  = 1'b1;
                aluOp     = 2'b00;
            end
            7'b1100011: begin // Branch (beq, bne, BLT [NEW], bge)
                branch    = 1'b1;
                aluSrc    = 1'b0;
                aluOp     = 2'b01;
            end
            7'b0110111: begin // LUI [NEW]
                regWrite  = 1'b1;
                resultSrc = 2'b11; // Select imm_out directly for writeback
            end
            7'b1101111: begin // JAL
                regWrite  = 1'b1;
                jump      = 1'b1;
                resultSrc = 2'b10; // Write PC+4 to rd
            end
            7'b1100111: begin // JALR
                regWrite  = 1'b1;
                aluSrc    = 1'b1;
                jalr      = 1'b1;
                resultSrc = 2'b10; // Write PC+4 to rd
                aluOp     = 2'b00; // ALU computes rs1 + imm
            end
        endcase
    end
endmodule