module CONTROL_UNIT (
    input  wire [4:0] Opcode,
    input  wire       IBit,
    output reg        RegWrite,
    output reg        MemRead,
    output reg        MemWrite,
    output reg        IPRead,
    output reg        IPWrite,
    output reg        Branch,
    output reg        ALUSrc,
    output reg        Link
);
    // OPCODES
    localparam OP_ADD   = 5'd0;
    localparam OP_ADDI  = 5'd1;
    localparam OP_SUB   = 5'd2;
    localparam OP_NEG   = 5'd3;
    localparam OP_NOT   = 5'd4;
    localparam OP_AND   = 5'd5;
    localparam OP_ANDI  = 5'd6;
    localparam OP_OR    = 5'd7;
    localparam OP_ORI   = 5'd8;
    localparam OP_XOR   = 5'd9;
    localparam OP_LSR   = 5'd10;
    localparam OP_ASR   = 5'd11;
    localparam OP_SHL   = 5'd12;
    localparam OP_ROR   = 5'd13;
    localparam OP_MOVI  = 5'd14;
    localparam OP_J     = 5'd15;
    localparam OP_JL    = 5'd16;
    localparam OP_BR    = 5'd17;
    localparam OP_BRL   = 5'd18;
    localparam OP_ST    = 5'd19;
    localparam OP_STR   = 5'd20;
    localparam OP_LD    = 5'd21;
    localparam OP_LDR   = 5'd22;
    localparam OP_LDIP  = 5'd23;
    localparam OP_STIP  = 5'd24;

    always @(*) begin
        // Defaults
        RegWrite = 0;
        MemRead = 0;
        MemWrite = 0;
        IPRead = 0;
        IPWrite = 0;
        Branch = 0;
        ALUSrc = 0;
        Link = 0;
        
        case (Opcode)
            OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR, OP_NEG, OP_NOT: begin
                RegWrite = 1;
                ALUSrc = 0;
            end
            OP_ADDI, OP_ANDI, OP_ORI, OP_MOVI: begin
                RegWrite = 1;
                ALUSrc = 1;
            end
            OP_LSR, OP_ASR, OP_SHL, OP_ROR: begin
                RegWrite = 1;
                // For Shift, if IBit=0 (Imm), use Shamt. If IBit=1 (Reg), use Rc.
                // ALUSrc logic in Top: 0=Reg, 1=Imm.
                // Here, if IBit=0, we want Shamt (which is in instruction, not Imm32).
                // But ALU handles Shamt directly.
                // If IBit=1, we need Rc (Reg). So ALUSrc=0.
                // If IBit=0, we don't use Rc. ALUSrc=0 is fine because ALU will ignore B if IBit=0?
                // No, ALU uses B for shift amount if IBit=1.
                // If IBit=0, ALU uses Shamt.
                // So ALUSrc doesn't matter much for IBit=0, but let's keep it 0.
                ALUSrc = 0; 
            end
            OP_LD, OP_LDR: begin
                RegWrite = 1;
                MemRead = 1;
                ALUSrc = 1;
            end
            OP_ST, OP_STR: begin
                MemWrite = 1;
                ALUSrc = 1;
            end
            OP_LDIP: begin
                IPRead = 1; 
                MemRead = 1;
                // LDIP ipin, imm22. Addr calc needs Imm.
                // Wait, LDIP format: 10111 unused Imm22.
                // Addr = zeroExt(imm22).
                // So ALUSrc=1 (Imm).
                ALUSrc = 1;
            end
            OP_STIP: begin
                IPWrite = 1;
                MemWrite = 1;
                ALUSrc = 1;
            end
            OP_J, OP_BR: begin
                Branch = 1;
            end
            OP_JL, OP_BRL: begin
                Branch = 1;
                Link = 1;
                RegWrite = 1;
            end
        endcase
    end
endmodule
