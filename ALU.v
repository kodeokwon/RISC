module ALU (
    input  wire [31:0] InA,
    input  wire [31:0] InB,
    input  wire [4:0]  Opcode,
    input  wire [4:0]  Shamt,
    input  wire        IBit,
    output reg  [31:0] Result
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
        case (Opcode)
            OP_ADD, OP_ADDI, OP_LD, OP_LDR, OP_ST, OP_STR, OP_LDIP, OP_STIP: Result = InA + InB;
            OP_SUB: Result = InA - InB;
            OP_NEG: Result = -InB; // NEG ra, rc. Rc is on InB (if routed correctly).
            OP_NOT: Result = ~InB;
            OP_AND, OP_ANDI: Result = InA & InB;
            OP_OR, OP_ORI:   Result = InA | InB;
            OP_XOR:          Result = InA ^ InB;
            OP_MOVI:         Result = InB; // InB holds Imm
            OP_LSR: Result = (IBit) ? (InA >> InB[4:0]) : (InA >> Shamt);
            OP_ASR: Result = (IBit) ? ($signed(InA) >>> InB[4:0]) : ($signed(InA) >>> Shamt);
            OP_SHL: Result = (IBit) ? (InA << InB[4:0]) : (InA << Shamt);
            OP_ROR: begin
                // Rotate Right
                integer shift;
                shift = (IBit) ? InB[4:0] : Shamt;
                Result = (InA >> shift) | (InA << (32 - shift));
            end
            default: Result = 0;
        endcase
    end
endmodule
