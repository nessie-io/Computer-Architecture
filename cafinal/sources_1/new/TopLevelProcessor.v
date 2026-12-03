

module TopLevelProcessor #(
    parameter SIM_MODE = 0 // 0 = 1 MHz clock for Basys 3 FPGA, 1 = direct clock for sim
)(
    input  wire        clk,    // 100 MHz Basys 3 clock (W5)
    input  wire        btnC,   // Center button (U18): Processor + Memory Reset
    input  wire [15:0] sw,     // Basys 3 slide switches
    output wire [15:0] led     // Basys 3 LEDs (driven from DataMemory MMIO)
);
    // ---------------------------------------------------------
    // 1 MHz Processor Clock Generator (100 MHz / 100 = 1 MHz)
    // Intentionally NOT gated by btnC so synchronous reset works
    // ---------------------------------------------------------
    reg [5:0] clk_cnt  = 6'd0;
    reg       clk_1MHz = 1'b0;

    always @(posedge clk) begin
        if (clk_cnt == 6'd49) begin
            clk_cnt  <= 6'd0;
            clk_1MHz <= ~clk_1MHz;
        end else begin
            clk_cnt <= clk_cnt + 6'd1;
        end
    end

    wire clk_proc = SIM_MODE ? clk : clk_1MHz;

    // ---------------------------------------------------------
    // Datapath Wires
    // ---------------------------------------------------------
    wire [31:0] pc_out, pc_plus4, branch_target, jalr_target, pc_next;
    wire [31:0] instruction, imm_out;
    wire [31:0] readData1, readData2, alu_b, alu_result, mem_readData;
    reg  [31:0] writeBackData;

    wire        regWrite, aluSrc, memRead, memWrite, branch, jump, jalr;
    wire [1:0]  resultSrc, aluOp;
    wire [3:0]  aluCtrl;
    wire        zero, lt_flag;

    wire [2:0]  funct3   = instruction[14:12];
    wire        funct7_5 = instruction[30];

    // ---------------------------------------------------------
    // Branch Decision Logic (supports BEQ, BNE, BLT [NEW], BGE)
    // ---------------------------------------------------------
    reg branch_taken;
    always @(*) begin
        if (branch) begin
            case (funct3)
                3'b000:  branch_taken = zero;     // BEQ
                3'b001:  branch_taken = ~zero;    // BNE
                3'b100:  branch_taken = lt_flag;  // BLT [NEW]
                3'b101:  branch_taken = ~lt_flag; // BGE
                3'b110:  branch_taken = lt_flag;  // BLTU
                3'b111:  branch_taken = ~lt_flag; // BGEU
                default: branch_taken = 1'b0;
            endcase
        end else begin
            branch_taken = 1'b0;
        end
    end

    // Next-PC Selection
    wire [31:0] pc_branch_or_seq;
    wire        take_branch_or_jal = branch_taken | jump;
    assign jalr_target = {alu_result[31:1], 1'b0};

    mux2 PC_MUX_1 (
        .in0 (pc_plus4),
        .in1 (branch_target),
        .sel (take_branch_or_jal),
        .out (pc_branch_or_seq)
    );

    mux2 PC_MUX_2 (
        .in0 (pc_branch_or_seq),
        .in1 (jalr_target),
        .sel (jalr),
        .out (pc_next)
    );

    // ---------------------------------------------------------
    // Core Module Instantiations
    // ---------------------------------------------------------
    ProgramCounter PC (
        .clk     (clk_proc),
        .rst     (btnC),
        .pc_next (pc_next),
        .pc_out  (pc_out)
    );

    pcAdder PC_ADD4 (
        .pc_in    (pc_out),
        .pc_plus4 (pc_plus4)
    );

    branchAdder BR_ADD (
        .pc_in         (pc_out),
        .imm_in        (imm_out),
        .branch_target (branch_target)
    );

    InstructionMemory IM (
        .pc_addr     (pc_out),
        .instruction (instruction)
    );

    ControlUnit CU (
        .opcode    (instruction[6:0]),
        .regWrite  (regWrite),
        .aluSrc    (aluSrc),
        .memRead   (memRead),
        .memWrite  (memWrite),
        .branch    (branch),
        .jump      (jump),
        .jalr      (jalr),
        .resultSrc (resultSrc),
        .aluOp     (aluOp)
    );

    immGen IG (
        .instruction (instruction),
        .imm_out     (imm_out)
    );

    RegisterFile RF (
        .clk       (clk_proc),
        .rst       (btnC),
        .regWrite  (regWrite),
        .rs1       (instruction[19:15]),
        .rs2       (instruction[24:20]),
        .rd        (instruction[11:7]),
        .writeData (writeBackData),
        .readData1 (readData1),
        .readData2 (readData2)
    );

    mux2 ALU_SRC_MUX (
        .in0 (readData2),
        .in1 (imm_out),
        .sel (aluSrc),
        .out (alu_b)
    );

    ALUControl ALUC (
        .aluOp    (aluOp),
        .funct3   (funct3),
        .funct7_5 (funct7_5),
        .aluCtrl  (aluCtrl)
    );

    ALU ALU_UNIT (
        .a       (readData1),
        .b       (alu_b),
        .aluCtrl (aluCtrl),
        .result  (alu_result),
        .zero    (zero),
        .lt_flag (lt_flag)
    );

    DataMemory DM (
        .clk       (clk_proc),
        .rst       (btnC),
        .memRead   (memRead),
        .memWrite  (memWrite),
        .addr      (alu_result),
        .writeData (readData2),
        .sw        (sw),
        .readData  (mem_readData),
        .leds      (led)
    );

    // Writeback Mux (00: ALU, 01: Memory, 10: PC+4, 11: LUI Imm)
    always @(*) begin
        case (resultSrc)
            2'b00:   writeBackData = alu_result;
            2'b01:   writeBackData = mem_readData;
            2'b10:   writeBackData = pc_plus4;
            2'b11:   writeBackData = imm_out; // LUI path
            default: writeBackData = alu_result;
        endcase
    end
endmodule