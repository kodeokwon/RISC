module EX_MEM_REG (
    input  wire        CLK,
    input  wire        RSTN,
    
    // Data Inputs
    input  wire [31:0] PC_In,
    input  wire [31:0] ALUResult_In,
    input  wire [31:0] WriteData_In,
    input  wire [4:0]  Rd_In,
    
    // Control Inputs
    input  wire        RegWrite_In,
    input  wire        MemRead_In,
    input  wire        MemWrite_In,
    input  wire        IPRead_In,
    input  wire        IPWrite_In,
    input  wire        Link_In,

    // Outputs
    output reg  [31:0] PC_Out,
    output reg  [31:0] ALUResult_Out,
    output reg  [31:0] WriteData_Out,
    output reg  [4:0]  Rd_Out,
    
    output reg         RegWrite_Out,
    output reg         MemRead_Out,
    output reg         MemWrite_Out,
    output reg         IPRead_Out,
    output reg         IPWrite_Out,
    output reg         Link_Out
);
    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) begin
            PC_Out <= 0; ALUResult_Out <= 0; WriteData_Out <= 0; Rd_Out <= 0;
            RegWrite_Out <= 0; MemRead_Out <= 0; MemWrite_Out <= 0;
            IPRead_Out <= 0; IPWrite_Out <= 0; Link_Out <= 0;
        end else begin
            PC_Out <= PC_In;
            ALUResult_Out <= ALUResult_In;
            WriteData_Out <= WriteData_In;
            Rd_Out <= Rd_In;
            
            RegWrite_Out <= RegWrite_In;
            MemRead_Out <= MemRead_In;
            MemWrite_Out <= MemWrite_In;
            IPRead_Out <= IPRead_In;
            IPWrite_Out <= IPWrite_In;
            Link_Out <= Link_In;
        end
    end
endmodule
