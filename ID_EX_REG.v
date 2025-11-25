module ID_EX_REG (
    input  wire        CLK,
    input  wire        RSTN,
    input  wire        Flush,
    
    // Data Inputs
    input  wire [31:0] PC_In,
    input  wire [31:0] RData1_In,
    input  wire [31:0] RData2_In,
    input  wire [31:0] Imm_In,
    input  wire [4:0]  Rd_In,
    input  wire [4:0]  Rs1_In,
    input  wire [4:0]  Rs2_In,
    input  wire [4:0]  Opcode_In,
    input  wire [4:0]  Shamt_In,
    
    // Control Inputs
    input  wire        RegWrite_In,
    input  wire        MemRead_In,
    input  wire        MemWrite_In,
    input  wire        IPRead_In,
    input  wire        IPWrite_In,
    input  wire        ALUSrc_In,
    input  wire        IBit_In,
    input  wire [2:0]  Cond_In,
    input  wire        Link_In,
    input  wire        IsBranch_In,

    // Outputs
    output reg  [31:0] PC_Out,
    output reg  [31:0] RData1_Out,
    output reg  [31:0] RData2_Out,
    output reg  [31:0] Imm_Out,
    output reg  [4:0]  Rd_Out,
    output reg  [4:0]  Rs1_Out,
    output reg  [4:0]  Rs2_Out,
    output reg  [4:0]  Opcode_Out,
    output reg  [4:0]  Shamt_Out,
    
    output reg         RegWrite_Out,
    output reg         MemRead_Out,
    output reg         MemWrite_Out,
    output reg         IPRead_Out,
    output reg         IPWrite_Out,
    output reg         ALUSrc_Out,
    output reg         IBit_Out,
    output reg  [2:0]  Cond_Out,
    output reg         Link_Out,
    output reg         IsBranch_Out
);
    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) begin
            PC_Out <= 0; RData1_Out <= 0; RData2_Out <= 0; Imm_Out <= 0;
            Rd_Out <= 0; Rs1_Out <= 0; Rs2_Out <= 0; Opcode_Out <= 0; Shamt_Out <= 0;
            RegWrite_Out <= 0; MemRead_Out <= 0; MemWrite_Out <= 0;
            IPRead_Out <= 0; IPWrite_Out <= 0; ALUSrc_Out <= 0;
            IBit_Out <= 0; Cond_Out <= 0; Link_Out <= 0; IsBranch_Out <= 0;
        end else if (Flush) begin
            // Flush Control Signals
            RegWrite_Out <= 0; MemRead_Out <= 0; MemWrite_Out <= 0;
            IPRead_Out <= 0; IPWrite_Out <= 0; Link_Out <= 0; IsBranch_Out <= 0;
            // Data signals don't necessarily need reset but good practice
            PC_Out <= 0; RData1_Out <= 0; RData2_Out <= 0; Imm_Out <= 0;
            Rd_Out <= 0; Rs1_Out <= 0; Rs2_Out <= 0; Opcode_Out <= 0; Shamt_Out <= 0;
            ALUSrc_Out <= 0; IBit_Out <= 0; Cond_Out <= 0;
        end else begin
            PC_Out <= PC_In;
            RData1_Out <= RData1_In;
            RData2_Out <= RData2_In;
            Imm_Out <= Imm_In;
            Rd_Out <= Rd_In;
            Rs1_Out <= Rs1_In;
            Rs2_Out <= Rs2_In;
            Opcode_Out <= Opcode_In;
            Shamt_Out <= Shamt_In;
            
            RegWrite_Out <= RegWrite_In;
            MemRead_Out <= MemRead_In;
            MemWrite_Out <= MemWrite_In;
            IPRead_Out <= IPRead_In;
            IPWrite_Out <= IPWrite_In;
            ALUSrc_Out <= ALUSrc_In;
            IBit_Out <= IBit_In;
            Cond_Out <= Cond_In;
            Link_Out <= Link_In;
            IsBranch_Out <= IsBranch_In;
        end
    end
endmodule
