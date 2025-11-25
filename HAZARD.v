// HAZARD.v
// [용도] 스톨/플러시 제어 유닛.
//  - Load-Use 해저드: IF/ID 스톨 + ID/EX 버블 주입으로 1사이클 지연 처리합니다.
//  - 제어해저드(분기/점프)는 delay-slot 정책(Top에서 다음 사이클 PC 변경)으로 처리합니다.
module HAZARD (
    // load-use
    input  wire        idex_memread,     // EX 단계의 명령이 Load인지
    input  wire [4:0]  idex_rd,          // EX 단계의 목적지 레지스터
    input  wire [4:0]  ifid_rs1,         // ID 단계 소스1
    input  wire [4:0]  ifid_rs2,         // ID 단계 소스2
    // control hazard hook(옵션; Top에서 사용)
    input  wire        exmem_branch_taken,
    output wire        stall_if,
    output wire        stall_id,
    output wire        flush_ifid,
    output wire        flush_idex
);
    // Load-Use 해저드: EX의 Load가 ID의 피연산자와 충돌하면 1사이클 스톨
    wire load_use = idex_memread &&
                    ( (idex_rd != 5'd0) &&
                      ( (idex_rd == ifid_rs1) || (idex_rd == ifid_rs2) ) );

    assign stall_if   = load_use;  // IF 스톨
    assign stall_id   = load_use;  // ID 스톨
    assign flush_idex = load_use;  // ID/EX 버블 주입
    assign flush_ifid = 1'b0;      // delay-slot 정책: IF/ID는 플러시하지 않음
endmodule
