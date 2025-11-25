module MEM_WB_REG (
    input  wire        CLK,
    input  wire        RSTN,
    
    // Data Inputs
    input  wire [31:0] Result_In,
    input  wire [4:0]  Rd_In,
    
    // Control Inputs
    input  wire        RegWrite_In,

    // Outputs
    output reg  [31:0] Result_Out,
    output reg  [4:0]  Rd_Out,
    output reg         RegWrite_Out
);
    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) begin
            Result_Out <= 0; Rd_Out <= 0; RegWrite_Out <= 0;
        end else begin
            Result_Out <= Result_In;
            Rd_Out <= Rd_In;
            RegWrite_Out <= RegWrite_In;
        end
    end
endmodule
