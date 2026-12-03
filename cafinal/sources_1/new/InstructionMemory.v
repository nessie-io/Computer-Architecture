`timescale 1ns / 1ps

module InstructionMemory (
    input  wire [31:0] pc_addr,
    output wire [31:0] instruction
);
    reg [31:0] mem [0:63];
    integer i;

    initial begin
        for (i = 0; i < 64; i = i + 1)
            mem[i] = 32'h00000013; // NOP (addi x0, x0, 0)
        $readmemh("instructionsMem.mem", mem);
    end

    assign instruction = mem[pc_addr[7:2]];
endmodule