module datapath(
    input  logic        clk, reset,
    input  logic        memtoreg, pcsrc,
    input  logic        alusrc, regdst,
    input  logic        regwrite, jump,
    input  logic [2:0]  alucontrol,
    output logic        zero,
    output logic [31:0] pc,
    input  logic [31:0] instr,
    output logic [31:0] aluout, writedata,
    input  logic [31:0] readdata
);

    logic [4:0]  writereg;
    logic [31:0] pcnext, pcnextbr, pcplus4, pcbranch;
    logic [31:0] signimm, signimm_sl2;
    logic [31:0] srca, srcb;
    logic [31:0] result;
  
    always_ff @(posedge clk, posedge reset) begin
        if (reset) pc <= 32'b0;
        else       pc <= pcnext;
    end
  
    assign pcplus4 = pc + 32'd4;
    assign signimm = {{16{instr[15]}}, instr[15:0]};
    assign signimm_sl2 = signimm << 2;
    assign pcbranch = pcplus4 + signimm_sl2;
    assign pcnextbr = pcsrc ? pcbranch : pcplus4;
    assign pcnext = jump ? {pcplus4[31:28], instr[25:0], 2'b00} : pcnextbr;
    assign writereg = regdst ? instr[15:11] : instr[20:16];
    assign result = memtoreg ? readdata : aluout;
  
    regfile rf(
        .clk(clk),
        .we3(regwrite),
        .ra1(instr[25:21]),
        .ra2(instr[20:16]),
        .wa3(writereg),
        .wd3(result),
        .rd1(srca),
        .rd2(writedata)
    );
    assign srcb = alusrc ? signimm : writedata;
    alu my_alu(
        .srca(srca),
        .srcb(srcb),
        .alucontrol(alucontrol),
        .aluout(aluout),
        .zero(zero)
    );
endmodule

module regfile(
    input  logic        clk,
    input  logic        we3,
    input  logic [4:0]  ra1, ra2, wa3,
    input  logic [31:0] wd3,
    output logic [31:0] rd1, rd2
);
    logic [31:0] rf[31:0];
    always_ff @(posedge clk) begin
        if (we3) rf[wa3] <= wd3;
    end

    assign rd1 = (ra1 != 0) ? rf[ra1] : 0;
    assign rd2 = (ra2 != 0) ? rf[ra2] : 0;
endmodule

module alu(
    input  logic [31:0] srca, srcb,
    input  logic [2:0]  alucontrol,
    output logic [31:0] aluout,
    output logic        zero
);
    always_comb begin
        case (alucontrol)
            3'b000: aluout = srca & srcb;     
            3'b001: aluout = srca | srcb;       
            3'b010: aluout = srca + srcb;       
            3'b100: aluout = srca & ~srcb;     
            3'b101: aluout = srca | ~srcb;     
            3'b110: aluout = srca - srcb;      
            3'b111: aluout = (srca < srcb) ? 1 : 0;
            default: aluout = 32'bx;
        endcase
    end
    assign zero = (aluout == 32'b0);
endmodule