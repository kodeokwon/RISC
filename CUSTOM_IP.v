module CUSTOM_IP (
    input  wire        CLK,
    input  wire        RSTN,
    input  wire [31:0] IPIN,
    input  wire [31:0] CON,
    output reg  [31:0] IPOUT
);

    // CON = 1: Reset Accumulator
    // CON = 2: MAC Operation (Read A, Read B, Acc += A*B)
    // CON = 0: Idle

    reg [31:0] Acc;
    reg [31:0] OpA;
    reg [1:0]  State;

    localparam S_IDLE = 2'd0;
    localparam S_GET_A = 2'd1;
    localparam S_GET_B = 2'd2;

    always @(posedge CLK or negedge RSTN) begin
        if (!RSTN) begin
            Acc <= 0;
            OpA <= 0;
            State <= S_IDLE;
            IPOUT <= 0;
        end else begin
            // Control Signal Handling
            if (CON == 1) begin
                Acc <= 0;
                State <= S_IDLE;
            end else if (CON == 2) begin
                case (State)
                    S_IDLE: begin
                        OpA <= IPIN; // First cycle: Get A
                        State <= S_GET_B;
                    end
                    S_GET_B: begin
                        // Second cycle: Get B and Accumulate
                        Acc <= Acc + (OpA * IPIN);
                        State <= S_IDLE; // Go back to wait for next pair
                    end
                    default: State <= S_IDLE;
                endcase
            end else begin
                State <= S_IDLE;
            end
            
            IPOUT <= Acc;
        end
    end

endmodule
