// Code your testbench here
// or browse Examples
`timescale 1ns / 1ps

module tb_datapath();
    logic        clk, reset;
    logic        memtoreg, pcsrc;
    logic        alusrc, regdst;
    logic        regwrite, jump;
    logic [2:0]  alucontrol;
    logic [31:0] instr;
    logic [31:0] readdata;

    logic        zero;
    logic [31:0] pc;
    logic [31:0] aluout, writedata;

    datapath uut (
        .clk(clk),
        .reset(reset),
        .memtoreg(memtoreg),
        .pcsrc(pcsrc),
        .alusrc(alusrc),
        .regdst(regdst),
        .regwrite(regwrite),
        .jump(jump),
        .alucontrol(alucontrol),
        .zero(zero),
        .pc(pc),
        .instr(instr),
        .aluout(aluout),
        .writedata(writedata),
        .readdata(readdata)
    );

    always #5 clk = ~clk; 

    initial begin
        $display("Starting Datapath Simulation...");
        clk = 0;
        reset = 1;
        memtoreg = 0; pcsrc = 0; alusrc = 0; regdst = 0;
        regwrite = 0; jump = 0; alucontrol = 3'b000;
        instr = 32'b0; readdata = 32'b0;
        #15;
        reset = 0;

       //addi test
        instr = {6'b001000, 5'd0, 5'd8, 16'd15}; 
        regwrite = 1; alusrc = 1; regdst = 0; memtoreg = 0; 
        alucontrol = 3'b010; 
        
        #10;
        $display("[Time %0t] ADDI $t0, $zero, 15 | PC: %0d | ALUOut: %0d (Expected: 15)", $time, pc, aluout);

        //addi test
        instr = {6'b001000, 5'd0, 5'd9, 16'd25}; 
        
        #10;
        $display("[Time %0t] ADDI $t1, $zero, 25 | PC: %0d | ALUOut: %0d (Expected: 25)", $time, pc, aluout);

        //add test
        instr = {6'b000000, 5'd8, 5'd9, 5'd10, 5'd0, 6'b100000}; 
        regwrite = 1; alusrc = 0; regdst = 1; memtoreg = 0; 
        alucontrol = 3'b010;
        
        #10;
        $display("[Time %0t] ADD $t2, $t0, $t1   | PC: %0d | ALUOut: %0d (Expected: 40)", $time, pc, aluout);

        //branch test
        instr = {6'b000100, 5'd8, 5'd9, 16'd4};
        regwrite = 0;
        pcsrc = 1;
        
        #10;
        $display("[Time %0t] BEQ Taken           | PC: %0d | (Expected PC: 32)", $time, pc);

       //jump test
        instr = {6'b000010, 26'd100}; 
        
        pcsrc = 0; 
        jump = 1;  
        
        #10;
        $display("[Time %0t] JUMP                | PC: %0d | (Expected PC: 400)", $time, pc);
        #20 $display("Simulation Finished.");
        $finish;
    end

endmodule