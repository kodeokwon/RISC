module IF_ID_REG (
    input  wire        CLK,
    input  wire        RSTN,
    input  wire        Stall,
    input  wire        Flush,
    input  wire [31:0] PC_In,
    input  wire [31:0] Instr_In,
    output reg  [31:0] PC_Out,
    output reg  [31:0] Instr_Out
);
    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) begin
            PC_Out    <= 32'b0;
            Instr_Out <= 32'b0;
        end else if (Flush) begin
            PC_Out    <= 32'b0;
            Instr_Out <= 32'b0; // NOP
        end else if (!Stall) begin
            PC_Out    <= PC_In;
            Instr_Out <= Instr_In;
        end
    end
endmodule
