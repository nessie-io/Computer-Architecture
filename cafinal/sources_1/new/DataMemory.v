`timescale 1ns / 1ps

module DataMemory (
    input  wire        clk,
    input  wire        rst,       // Driven by BTNC: resets RAM and LED register
    input  wire        memRead,
    input  wire        memWrite,
    input  wire [31:0] addr,
    input  wire [31:0] writeData,
    input  wire [15:0] sw,        // Physical Basys 3 switches (MMIO 0x10000000)
    output reg  [31:0] readData,
    output wire [15:0] leds       // Physical Basys 3 LEDs     (MMIO 0x10000004)
);
    // 512 words (2,048 bytes) of RAM: 0x00000000 - 0x000007FC
    reg [31:0] ram [0:511];
    // Memory-mapped LED output register
    reg [15:0] led_reg;

    wire is_sw_addr  = (addr == 32'h10000000);
    wire is_led_addr = (addr == 32'h10000004);
    wire is_ram_addr = (addr[31:11] == 21'd0); // Covers byte addresses 0..2047

    integer i;

    // Synchronous write & BTNC full memory reset
    always @(posedge clk) begin
        if (rst) begin
            led_reg <= 16'h0000;
            for (i = 0; i < 512; i = i + 1)
                ram[i] <= 32'h00000000;
        end else if (memWrite) begin
            if (is_led_addr)
                led_reg <= writeData[15:0];
            else if (is_ram_addr)
                ram[addr[10:2]] <= writeData;
        end
    end

    // Combinational read with MMIO address decoding
    always @(*) begin
        if (memRead) begin
            if (is_sw_addr)
                readData = {16'h0000, sw};
            else if (is_led_addr)
                readData = {16'h0000, led_reg};
            else if (is_ram_addr)
                readData = ram[addr[10:2]];
            else
                readData = 32'h00000000;
        end else begin
            readData = 32'h00000000;
        end
    end

    // LEDs come strictly from the memory-mapped register inside DataMemory
    assign leds = led_reg;
endmodule