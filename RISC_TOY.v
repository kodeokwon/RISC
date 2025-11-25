/*****************************************
    
    Team XX : 
        2024000000    Kim Mina
        2024000001    Lee Minho
*****************************************/

module RISC_TOY (
    input     wire              CLK,
    input     wire              RSTN,
    output    wire              IREQ,
    output    wire    [29:0]    IADDR,
    input     wire    [31:0]    INSTR,
    output    wire              DREQ,
    output    wire    [1:0]     DRW,
    output    wire    [29:0]    DADDR,
    output    wire    [31:0]    DWDATA,
    output    wire    [31:0]    CONSIG,
    input     wire    [31:0]    DRDATA
);

    //================================================================
    // WIRES
    //================================================================
    
    // IF Stage
    reg  [31:0] PC;
    wire [31:0] NextPC;
    wire [31:0] PC_Plus_4 = PC + 4;
    wire        Stall_IF;
    wire        Flush_IFID;
    
    // IF/ID Output
    wire [31:0] IFID_PC;
    wire [31:0] IFID_Instr;

    // ID Stage
    wire [4:0]  Opcode = IFID_Instr[31:27];
    wire [4:0]  Ra     = IFID_Instr[26:22];
    wire [4:0]  Rb     = IFID_Instr[21:17];
    wire [4:0]  Rc     = IFID_Instr[16:12];
    wire [2:0]  Cond   = IFID_Instr[2:0];
    wire        I_Bit  = IFID_Instr[6];
    wire [4:0]  Shamt  = IFID_Instr[4:0];
    
    wire [31:0] RData1, RData2;
    wire [31:0] Imm17_Ext = {{15{IFID_Instr[16]}}, IFID_Instr[16:0]};
    wire [31:0] Imm22_Ext = {{10{IFID_Instr[21]}}, IFID_Instr[21:0]};
    wire [31:0] Imm17_ZeroExt = {15'b0, IFID_Instr[16:0]};
    wire [31:0] Imm22_ZeroExt = {10'b0, IFID_Instr[21:0]};
    
    reg  [31:0] Imm_Selected;

    // Control Signals (ID)
    wire        RegWrite_ID, MemRead_ID, MemWrite_ID, IPRead_ID, IPWrite_ID;
    wire        Branch_ID, ALUSrc_ID, Link_ID;
    wire        Stall_ID, Flush_IDEX;

    // ID/EX Output
    wire [31:0] IDEX_PC, IDEX_RData1, IDEX_RData2, IDEX_Imm;
    wire [4:0]  IDEX_Rd, IDEX_Rs1, IDEX_Rs2, IDEX_Opcode, IDEX_Shamt;
    wire        IDEX_RegWrite, IDEX_MemRead, IDEX_MemWrite, IDEX_IPRead, IDEX_IPWrite;
    wire        IDEX_ALUSrc, IDEX_IBit, IDEX_Link, IDEX_IsBranch;
    wire [2:0]  IDEX_Cond;

    // EX Stage
    wire [31:0] ALUInA;
    wire [31:0] ALUInB_Pre;
    wire [31:0] ALUInB;
    wire [31:0] ALUResult;
    wire [1:0]  ForwardA, ForwardB;
    wire [31:0] BranchTarget;
    wire        TakeBranch;

    // EX/MEM Output
    wire [31:0] EXMEM_PC, EXMEM_ALUResult, EXMEM_WriteData;
    wire [4:0]  EXMEM_Rd;
    wire        EXMEM_RegWrite, EXMEM_MemRead, EXMEM_MemWrite, EXMEM_IPRead, EXMEM_IPWrite, EXMEM_Link;

    // MEM Stage
    wire [31:0] MemReadData = DRDATA;
    wire [31:0] FinalResult;

    // MEM/WB Output
    wire [31:0] MEMWB_Result;
    wire [4:0]  MEMWB_Rd;
    wire        MEMWB_RegWrite;

    //================================================================
    // MODULES
    //================================================================

    // --- HAZARD UNIT ---
    HAZARD HazardUnit (
        .idex_memread (IDEX_MemRead || IDEX_IPRead),
        .idex_rd      (IDEX_Rd),
        .ifid_rs1     ((Opcode == 5'd19 || Opcode == 5'd20) ? Ra : Rb), // ST/STR uses Ra as data src (mapped to Rs1 in ID)
        .ifid_rs2     ((Opcode == 5'd19 || Opcode == 5'd20) ? Rb : Rc), // ST/STR uses Rb as addr src (mapped to Rs2 in ID)
        // Wait, my mapping in ID was:
        // Rs1 = (ST) ? Ra : Rb
        // Rs2 = (ST) ? Rb : Rc
        // So I should match that here for hazard detection.
        .exmem_branch_taken (TakeBranch),
        .stall_if     (Stall_IF),
        .stall_id     (Stall_ID),
        .flush_ifid   (Flush_IFID),
        .flush_idex   (Flush_IDEX)
    );

    // --- FORWARDING UNIT ---
    FORWARD ForwardUnit (
        .exmem_regwrite (EXMEM_RegWrite),
        .exmem_rd       (EXMEM_Rd),
        .memwb_regwrite (MEMWB_RegWrite),
        .memwb_rd       (MEMWB_Rd),
        .idex_rs1       (IDEX_Rs1),
        .idex_rs2       (IDEX_Rs2),
        .forwardA       (ForwardA),
        .forwardB       (ForwardB)
    );

    // --- CONTROL UNIT ---
    CONTROL_UNIT ControlUnit (
        .Opcode   (Opcode),
        .IBit     (I_Bit),
        .RegWrite (RegWrite_ID),
        .MemRead  (MemRead_ID),
        .MemWrite (MemWrite_ID),
        .IPRead   (IPRead_ID),
        .IPWrite  (IPWrite_ID),
        .Branch   (Branch_ID),
        .ALUSrc   (ALUSrc_ID),
        .Link     (Link_ID)
    );

    // --- IF STAGE ---
    assign IREQ = 1'b1;
    assign IADDR = PC[29:0];
    assign NextPC = (TakeBranch) ? BranchTarget : PC_Plus_4;

    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) PC <= 0;
        else if (!Stall_IF) PC <= NextPC;
    end

    // --- IF/ID REGISTER ---
    IF_ID_REG IF_ID (
        .CLK       (CLK),
        .RSTN      (RSTN),
        .Stall     (Stall_ID),
        .Flush     (Flush_IFID || TakeBranch),
        .PC_In     (PC),
        .Instr_In  (INSTR),
        .PC_Out    (IFID_PC),
        .Instr_Out (IFID_Instr)
    );

    // --- ID STAGE ---
    
    // Immediate Selection Logic
    always @(*) begin
        if (Opcode == 5'd15 || Opcode == 5'd16 || Opcode == 5'd20 || Opcode == 5'd22) // J, JL, STR, LDR
            Imm_Selected = Imm22_Ext;
        else if (Opcode == 5'd23 || Opcode == 5'd24) // LDIP, STIP
            Imm_Selected = Imm22_ZeroExt;
        else if (Opcode == 5'd6 || Opcode == 5'd8) // ANDI, ORI
            Imm_Selected = Imm17_Ext; // PDF says SignExt
        else if ((Opcode == 5'd19 || Opcode == 5'd21) && Rb == 5'd31) // ST, LD Absolute
            Imm_Selected = Imm17_ZeroExt;
        else
            Imm_Selected = Imm17_Ext;
    end

    // Register File
    REGFILE #(.AW(5), .ENTRY(32)) RegFile (
        .CLK    (CLK),
        .RSTN   (RSTN),
        .WEN    (~MEMWB_RegWrite),
        .WA     (MEMWB_Rd),
        .DI     (MEMWB_Result),
        .RA0    ((Opcode == 5'd19 || Opcode == 5'd20) ? Ra : Rb), // ST/STR: Ra is data (Src1)
        .RA1    ((Opcode == 5'd19 || Opcode == 5'd20) ? Rb : 
                 (Opcode == 5'd21 || Opcode == 5'd22 || Opcode == 5'd1 || Opcode == 5'd6 || Opcode == 5'd8 || Opcode == 5'd14 ||
                  Opcode == 5'd10 || Opcode == 5'd11 || Opcode == 5'd12 || Opcode == 5'd13) ? Rb : Rc), // I-Type/Shift: Rb is base/src
        .DOUT0  (RData1),
        .DOUT1  (RData2),
        .CONSIG (CONSIG)
    );

    // --- ID/EX REGISTER ---
    ID_EX_REG ID_EX (
        .CLK(CLK), .RSTN(RSTN), .Flush(Flush_IDEX || TakeBranch),
        .PC_In(IFID_PC), .RData1_In(RData1), .RData2_In(RData2), .Imm_In(Imm_Selected),
        .Rd_In(Ra), // Default Dest
        .Rs1_In((Opcode == 5'd19 || Opcode == 5'd20) ? Ra : Rb),
        .Rs2_In((Opcode == 5'd19 || Opcode == 5'd20) ? Rb : 
                (Opcode == 5'd10 || Opcode == 5'd11 || Opcode == 5'd12 || Opcode == 5'd13) ? Rc : Rc),
        .Opcode_In(Opcode), .Shamt_In(Shamt),
        .RegWrite_In(RegWrite_ID), .MemRead_In(MemRead_ID), .MemWrite_In(MemWrite_ID),
        .IPRead_In(IPRead_ID), .IPWrite_In(IPWrite_ID), .ALUSrc_In(ALUSrc_ID),
        .IBit_In(I_Bit), .Cond_In(Cond), .Link_In(Link_ID), .IsBranch_In(Branch_ID),
        
        .PC_Out(IDEX_PC), .RData1_Out(IDEX_RData1), .RData2_Out(IDEX_RData2), .Imm_Out(IDEX_Imm),
        .Rd_Out(IDEX_Rd), .Rs1_Out(IDEX_Rs1), .Rs2_Out(IDEX_Rs2), .Opcode_Out(IDEX_Opcode), .Shamt_Out(IDEX_Shamt),
        .RegWrite_Out(IDEX_RegWrite), .MemRead_Out(IDEX_MemRead), .MemWrite_Out(IDEX_MemWrite),
        .IPRead_Out(IDEX_IPRead), .IPWrite_Out(IDEX_IPWrite), .ALUSrc_Out(IDEX_ALUSrc),
        .IBit_Out(IDEX_IBit), .Cond_Out(IDEX_Cond), .Link_Out(IDEX_Link), .IsBranch_Out(IDEX_IsBranch)
    );

    // --- EX STAGE ---
    
    assign ALUInA = (ForwardA == 2'b10) ? EXMEM_ALUResult :
                    (ForwardA == 2'b01) ? MEMWB_Result : IDEX_RData1;
                    
    assign ALUInB_Pre = (ForwardB == 2'b10) ? EXMEM_ALUResult :
                        (ForwardB == 2'b01) ? MEMWB_Result : IDEX_RData2;

    assign ALUInB = (IDEX_ALUSrc) ? IDEX_Imm : ALUInB_Pre;

    ALU AluInstance (
        .InA    (ALUInA),
        .InB    (ALUInB),
        .Opcode (IDEX_Opcode),
        .Shamt  (IDEX_Shamt),
        .IBit   (IDEX_IBit),
        .Result (ALUResult)
    );

    assign BranchTarget = (IDEX_Opcode == 5'd15 || IDEX_Opcode == 5'd16) ? (IDEX_PC + IDEX_Imm) : ALUInA;

    reg ConditionMet;
    always @(*) begin
        case (IDEX_Cond)
            3'b000: ConditionMet = 0;
            3'b001: ConditionMet = 1;
            3'b010: ConditionMet = (ALUInB_Pre == 0);
            3'b011: ConditionMet = (ALUInB_Pre != 0);
            3'b100: ConditionMet = ($signed(ALUInB_Pre) >= 0);
            3'b101: ConditionMet = ($signed(ALUInB_Pre) < 0);
            default: ConditionMet = 0;
        endcase
    end
    assign TakeBranch = IDEX_IsBranch && ConditionMet;

    // --- EX/MEM REGISTER ---
    EX_MEM_REG EX_MEM (
        .CLK(CLK), .RSTN(RSTN),
        .PC_In(IDEX_PC), .ALUResult_In(ALUResult), .WriteData_In(ALUInA), .Rd_In(IDEX_Rd),
        .RegWrite_In(IDEX_RegWrite), .MemRead_In(IDEX_MemRead), .MemWrite_In(IDEX_MemWrite),
        .IPRead_In(IDEX_IPRead), .IPWrite_In(IDEX_IPWrite), .Link_In(IDEX_Link),
        
        .PC_Out(EXMEM_PC), .ALUResult_Out(EXMEM_ALUResult), .WriteData_Out(EXMEM_WriteData), .Rd_Out(EXMEM_Rd),
        .RegWrite_Out(EXMEM_RegWrite), .MemRead_Out(EXMEM_MemRead), .MemWrite_Out(EXMEM_MemWrite),
        .IPRead_Out(EXMEM_IPRead), .IPWrite_Out(EXMEM_IPWrite), .Link_Out(EXMEM_Link)
    );

    // --- MEM STAGE ---
    assign DREQ = EXMEM_MemRead || EXMEM_MemWrite;
    assign DADDR = EXMEM_ALUResult[29:0];
    assign DWDATA = EXMEM_WriteData;
    assign DRW = (EXMEM_IPWrite) ? 2'b01 :
                 (EXMEM_MemWrite) ? 2'b00 :
                 (EXMEM_IPRead)   ? 2'b11 :
                 (EXMEM_MemRead)  ? 2'b10 : 2'b10;

    assign FinalResult = (EXMEM_Link) ? (EXMEM_PC + 4) :
                         (EXMEM_MemRead && !EXMEM_IPRead) ? MemReadData : EXMEM_ALUResult;

    // --- MEM/WB REGISTER ---
    MEM_WB_REG MEM_WB (
        .CLK(CLK), .RSTN(RSTN),
        .Result_In(FinalResult), .Rd_In(EXMEM_Rd), .RegWrite_In(EXMEM_RegWrite),
        .Result_Out(MEMWB_Result), .Rd_Out(MEMWB_Rd), .RegWrite_Out(MEMWB_RegWrite)
    );

endmodule
