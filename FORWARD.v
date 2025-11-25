// FORWARD.v
// [용도] 데이터 해저드 해결을 위한 포워딩(우회) 선택 유닛.
//  - EX 단계의 ALU 입력 A/B에 대해 EX/MEM, MEM/WB 스테이지의 최신값을 우선 제공합니다.
//  - 결과적으로 불필요한 스톨을 줄이고 파이프라인 효율을 높입니다.
module FORWARD (
    input  wire        exmem_regwrite,
    input  wire [4:0]  exmem_rd,
    input  wire        memwb_regwrite,
    input  wire [4:0]  memwb_rd,
    input  wire [4:0]  idex_rs1,
    input  wire [4:0]  idex_rs2,
    output reg  [1:0]  forwardA,
    output reg  [1:0]  forwardB
);
    always @* begin
        forwardA = 2'b00;
        forwardB = 2'b00;
        // A 경로(결과 → rs1)
        if (exmem_regwrite && exmem_rd != 5'd0 && exmem_rd == idex_rs1)
            forwardA = 2'b10; // EX/MEM 우선
        else if (memwb_regwrite && memwb_rd != 5'd0 && memwb_rd == idex_rs1)
            forwardA = 2'b01; // MEM/WB 보조
        // B 경로(결과 → rs2)
        if (exmem_regwrite && exmem_rd != 5'd0 && exmem_rd == idex_rs2)
            forwardB = 2'b10;
        else if (memwb_regwrite && memwb_rd != 5'd0 && memwb_rd == idex_rs2)
            forwardB = 2'b01;
    end
endmodule
