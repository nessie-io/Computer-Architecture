`timescale 1ns / 1ps

module tb_TopLevel;
    reg         clk;
    reg         btnC;
    reg  [15:0] sw;
    wire [15:0] led;

    // Instantiate with SIM_MODE=1 to bypass 100x clock divider in simulation
    TopLevelProcessor #(.SIM_MODE(1)) uut (
        .clk  (clk),
        .btnC (btnC),
        .sw   (sw),
        .led  (led)
    );

    // 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    // Helper signals for waveform inspection
    wire [31:0] pc_dbg     = uut.pc_out;
    wire [31:0] sp_dbg     = uut.RF.regs[2];
    wire [31:0] a0_dbg     = uut.RF.regs[10];
    wire [31:0] mem0_dbg   = uut.DM.ram[0];

    initial begin
        clk  = 0;
        btnC = 1;
        sw   = 16'd5;

        // Hold reset for 3 cycles
        repeat (3) @(posedge clk);
        btnC = 0;

        // Test 1: 5! = 120
        repeat (250) @(posedge clk);
        $display("Test 1 (n=5):   RAM[0]=%0d | LED=%0d (Expected: 120) | sp=%0d", mem0_dbg, led, sp_dbg);

        // Test 2: 4! = 24
        sw = 16'd4;
        repeat (200) @(posedge clk);
        $display("Test 2 (n=4):   RAM[0]=%0d | LED=%0d (Expected: 24)  | sp=%0d", mem0_dbg, led, sp_dbg);

        // Test 3: 7! = 5040
        sw = 16'd7;
        repeat (350) @(posedge clk);
        $display("Test 3 (n=7):   RAM[0]=%0d | LED=%0d (Expected: 5040)| sp=%0d", mem0_dbg, led, sp_dbg);

        // Test 4: 0! = 1 (verifies BLT base case)
        sw = 16'd0;
        repeat (50) @(posedge clk);
        $display("Test 4 (n=0):   RAM[0]=%0d | LED=%0d (Expected: 1)   | sp=%0d", mem0_dbg, led, sp_dbg);

        // Test 5: Upper switches high (0xFFF3 -> masked to 3 by ANDI -> 3! = 6)
        sw = 16'hFFF3;
        repeat (150) @(posedge clk);
        $display("Test 5 (ANDI):  RAM[0]=%0d | LED=%0d (Expected: 6)   | sp=%0d", mem0_dbg, led, sp_dbg);

        // Test 6: Verify BTNC clears Data Memory RAM[0] and LEDs
        btnC = 1;
        repeat (3) @(posedge clk);
        $display("Test 6 (BTNC):  RAM[0]=%0d | LED=%0d (Expected: 0)", mem0_dbg, led);

        $finish;
    end
endmodule