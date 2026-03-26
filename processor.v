							   // Lara Abu Asfour 1221484
// Tasneem Shelleh 1220439 
// Woroud Hamayel 1220357
//--------------------------------------------------------------

// Regester file

module reg_file (
    input clk,
    input reset,
    input RegWr,
    input [3:0] addr_read1,
    input [3:0] addr_read2,
    input [3:0] addr_write,
    input [31:0] bus_write,
    output [31:0] bus_read1,
    output [31:0] bus_read2
);

    reg [31:0] regs [15:0];

    // Reset or Write Logic
    always @(posedge clk) begin
        if (reset) begin
            regs[0]  <= 32'h00000000;
            regs[1]  <= 32'h0000000A;
            regs[2]  <= 32'h00000014;
            regs[3]  <= 32'h0000001E;
            regs[4]  <= 32'h00000005;
            regs[5]  <= 32'h000000FF;
            regs[6]  <= 32'h000000AA;
            regs[7]  <= 32'h00000055;
            regs[8]  <= 32'h00000003;
            regs[9]  <= 32'h00000000;
            regs[10] <= 32'h00000002;
            regs[11] <= 32'h00000000;
            regs[12] <= 32'h00000000;
            regs[13] <= 32'h00000000;
            regs[14] <= 32'h00000000;
            regs[15] <= 32'h00000000;
        end else if (RegWr) begin
            regs[addr_write] <= bus_write;
            $display("WB: Reg[%0d] <= %08h", addr_write, bus_write);
        end
    end

    assign bus_read1 = regs[addr_read1];
    assign bus_read2 = regs[addr_read2];

endmodule



//regFile testbench 
`timescale 1ns / 1ps

module tb_reg_file;

    reg clk = 0;
    reg reset;
    reg RegWr;
    reg [3:0] addr_read1, addr_read2, addr_write;
    reg [31:0] bus_write;
    wire [31:0] bus_read1, bus_read2;

    reg_file uut (
        .clk(clk),
        .reset(reset),
        .RegWr(RegWr),
        .addr_read1(addr_read1),
        .addr_read2(addr_read2),
        .addr_write(addr_write),
        .bus_write(bus_write),
        .bus_read1(bus_read1),
        .bus_read2(bus_read2)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=== Starting reg_file testbench ===");

        // Step 1: Reset registers
        reset = 1;
        RegWr = 0;
        #20;
        reset = 0;

        // Step 2: Read initial values
        addr_read1 = 4'd1;
        addr_read2 = 4'd2;
        #10;
        $display("Initial R1 = %h, R2 = %h", bus_read1, bus_read2);

        // Step 3: Write to R3
        addr_write = 4'd3;
        bus_write = 32'hDEADBEEF;
        RegWr = 1;
        #10;
        RegWr = 0;

        addr_read1 = 4'd3;
        #10;
        $display("After write, R3 = %h", bus_read1);

        // Step 4: Write/Overwrite R5
        addr_write = 4'd5;
        bus_write = 32'h11111111;
        RegWr = 1;
        #10;
        bus_write = 32'h22222222;
        #10;
        RegWr = 0;

        addr_read1 = 4'd5;
        #10;
        $display("Final R5 = %h", bus_read1); 

        // Step 5: Reset again to restore defaults
        #10;
        reset = 1;
        #10;
        reset = 0;
        #10;

        $display("After second reset:");
        for (int i = 0; i < 16; i = i + 1)
            $display("R%0d = %08h", i, uut.regs[i]);

        $display("=== Finished reg_file testbench ===");
        $finish;
    end

endmodule


//-----------------------------------------------------------------------------

//ALU  
module ALU (
input [2:0] opcode,
input signed [31:0] a, b,
output reg signed [31:0] result,
output reg zero,
output reg isPos,
output reg isNeg
);

parameter OR_OP = 3'b000, ADD_OP = 3'b001, SUB_OP = 3'b010, CMP_OP = 3'b011;

always @(*) begin
    case (opcode)
        OR_OP:  result = a | b;
        ADD_OP: result = a + b;
        SUB_OP: result = a - b;
        CMP_OP: begin
            if (a == b) result = 0;
            else if (a < b) result = -1;
            else result = 1;
        end
        default: result = 32'b0;
    endcase

    zero  = (result == 0);
    isPos = (result[31] == 0) && (result != 0);
    isNeg = (result[31] == 1);
end		   
endmodule 

//tb	   
`timescale 1ns / 1ps

module ALU_tb;

    // Inputs
    reg [2:0] opcode;
    reg signed [31:0] a, b;

    // Outputs
    wire signed [31:0] result;
    wire zero, isPos, isNeg;

    // Instantiate the ALU
    ALU uut (
        .opcode(opcode),
        .a(a),
        .b(b),
        .result(result),
        .zero(zero),
        .isPos(isPos),
        .isNeg(isNeg)
    );

    initial begin
        $display("=== Starting ALU testbench ===");

        // Test OR
        opcode = 3'b000; a = 32'hA5A5A5A5; b = 32'h5A5A5A5A;
        #10; $display("OR:   a=%h, b=%h => result=%h | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        // Test ADD
        opcode = 3'b001; a = 10; b = 20;
        #10; $display("ADD:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        // Test SUB
        opcode = 3'b010; a = 15; b = 15;
        #10; $display("SUB:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        opcode = 3'b010; a = 30; b = 15;
        #10; $display("SUB:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        opcode = 3'b010; a = 10; b = 20;
        #10; $display("SUB:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        // Test CMP
        opcode = 3'b011; a = 10; b = 10;
        #10; $display("CMP:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        opcode = 3'b011; a = -5; b = 0;
        #10; $display("CMP:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        opcode = 3'b011; a = 5; b = -10;
        #10; $display("CMP:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        // Default (invalid opcode)
        opcode = 3'b111; a = 5; b = 5;
        #10; $display("UNK:  a=%0d, b=%0d => result=%0d | zero=%b, isPos=%b, isNeg=%b", a, b, result, zero, isPos, isNeg);

        $display("=== Finished ALU testbench ===");
        $finish;
    end

endmodule

//------------------------------------------------------------------------

//instruction memory
module instruction_memory (
    input [31:0] addr,
    output reg [31:0] instruction
);
    reg [31:0] memory [0:65535]; // 64K instructions

    initial begin
    // Format: memory[address] = 32'h<hex instruction>;

    // R-Type instructions: OR R1, R2, R3 / ADD R4, R1, R5 / SUB R6, R1, R2
    memory[0] = 32'h0048C000; // OR   R1 = R2 | R3
    memory[1] = 32'h0914A001; // ADD  R4 = R1 + R5
    memory[2] = 32'h0C490002; // SUB  R6 = R1 - R2

    // I-Type immediate: ORI R7, R4, #15 / ADDI R8, R4, #5
    memory[3] = 32'h111E000F; // ORI  R7 = R4 | 15
    memory[4] = 32'h14200005; // ADDI R8 = R4 + 5

    // LDW/SDW: Assume base in R10
    memory[5] = 32'h208A0002; // LDW R1, [R10 + 2]
    memory[6] = 32'h248A0004; // SDW R1, [R10 + 4]

    // CMP R9 = R8 CMP R7 ? CMP = 011 opcode
    memory[7] = 32'h1C431003; // CMP R9 = R8 ? R7

    // Branches (assuming CMP just set result)
    memory[8] = 32'h28890003; // BZ  R9 == 0 ? PC + 3
    memory[9] = 32'h2C890004; // BGZ R9 > 0 ? PC + 4
    memory[10]= 32'h30890005; // BLZ R9 < 0 ? PC + 5

    // JUMP, CLL, JR (we use Imm = 16)
    memory[11]= 32'h38800010; // J   0x10
    memory[12]= 32'h3C800010; // CLL 0x10
    memory[13]= 32'h34800000; // JR (assumes address in R0)

    // Fill extra memory with NOPs if needed
    memory[14]= 32'h00000000;
    memory[15]= 32'h00000000;  
memory[16] = 32'h1428000A; // ADDI R10 = R0 + 10 (base for LDW/SDW)  
	memory[17] = 32'h142000EE; // ADDI R8 = R0 + 0xEE ? ????? ?? ?????? ???? ?????? ?? ??? ?? J ?? CLL

memory[18] = 32'h3C800011; // CLL 0x11 ? ???? PC+1 ??? R14? ????? ????? ?? R14

memory[19] = 32'h142E0000; // ADDI R14 = R0 + 0 ? ??????? ??? ??????

memory[20] = 32'h34D00000; // JR R13

memory[21] = 32'h14200099; // ADDI R8 = R0 + 0x99 ? ???????? ??? JR ?????? ?? ???? ?????
 memory[22] = 32'h142D000A; // ADDI R13 = R0 + 10


			

    end


        assign instruction = memory[addr];
endmodule

//tb 
`timescale 1ns / 1ps

module tb_instruction_memory;

    reg [31:0] addr;
    wire [31:0] instruction;

    // Instantiate instruction memory
    instruction_memory uut (
        .addr(addr),
        .instruction(instruction)
    );

    initial begin
        $display("=== Starting instruction_memory testbench ===");
        $display("Time\tAddr\t\tInstruction");

        // Test multiple instruction addresses
        for (int i = 0; i < 23; i = i + 1) begin
            addr = i;
            #1; // Wait for assignment to propagate
            $display("%0dns\t0x%08h\t0x%08h", $time, addr, instruction);
        end

        $display("=== Finished instruction_memory testbench ===");
        $finish;
    end

endmodule


//-----------------------------------------------------------------

//data memory									
module data_memory (
    input clk,
    input MemRd,
    input MemWr,
    input [31:0] addr,
    input [31:0] data_in,
    output reg [31:0] data_out
);
    reg [31:0] memory [0:65535];	 // 64K word-addressable memory

    initial begin
    // Let’s fill some test data at specific addresses

    memory[0]  = 32'hAAAAAAAA; // ãÌÑÏ ÈíÇäÇÊ ãÑÌÚíÉ
    memory[1]  = 32'hBBBBBBBB;
    memory[2]  = 32'h00000011; // ? åÐå ÊõÓÊÎÏã Ýí LDW R1 ? [R10 + 2]
    memory[3]  = 32'h00000022; // ? ááÌÒÁ ÇáËÇäí ãä LDW (R1+1)

    memory[4]  = 32'h00000033; // ? SDW R1 ? [R10 + 4]
    memory[5]  = 32'h00000044; // ? SDW R2 ? [R10 + 5]

    memory[10] = 32'h000000AA; // íãßä æÖÚ ÞíãÉ áÜ R10 ? base register 
	memory[11] = 32'h00000099; // ÊÃßíÏ ßÊÇÈÉ LDW R1 ? ÈÚÏ ÊäÝíÐ LDW ÑÇÞÈ ÇáÞíãÉ
memory[12] = 32'h00000088; // ÊÃßíÏ ßÊÇÈÉ R1+1 ? ãä LDW

end

	//read
    always @(*) begin
        if (MemRd)
            data_out = memory[addr];
    end
	//write
    always @(posedge clk) begin
        if (MemWr)
            memory[addr] <= data_in;
    end				 
	always @(posedge clk) begin
    if (MemWr)
        $display("MEM WRITE: Mem[%0d] <= %h", addr, data_in);
end

always @(*) begin
    if (MemRd)
        $display("MEM READ: Mem[%0d] => %h", addr, data_out);
end

endmodule

//tb
`timescale 1ns / 1ps

module tb_data_memory;

    reg clk = 0;
    reg MemRd, MemWr;
    reg [31:0] addr;
    reg [31:0] data_in;
    wire [31:0] data_out;

    // Instantiate the module
    data_memory uut (
        .clk(clk),
        .MemRd(MemRd),
        .MemWr(MemWr),
        .addr(addr),
        .data_in(data_in),
        .data_out(data_out)
    );

    // Generate a 10ns clock
    always #5 clk = ~clk;

    initial begin
        $display("=== Starting data_memory testbench ===");

        // Step 1: Read from preloaded address
        MemRd = 1; MemWr = 0;
        addr = 32'd2;
        #1; // wait combinational read
        $display("Read Mem[2] = %h (Expected: 00000011)", data_out);

        addr = 32'd3;
        #1;
        $display("Read Mem[3] = %h (Expected: 00000022)", data_out);

        // Step 2: Write to a new address
        MemRd = 0; MemWr = 1;
        addr = 32'd20;
        data_in = 32'hCAFEBABE;
        #10; // rising edge

        addr = 32'd21;
        data_in = 32'hDEADBEEF;
        #10;

        // Step 3: Read back written values
        MemWr = 0; MemRd = 1;
        addr = 32'd20;
        #1;
        $display("Read Mem[20] = %h (Expected: CAFEBABE)", data_out);

        addr = 32'd21;
        #1;
        $display("Read Mem[10] = %h (Expected: DEADBEEF)", data_out);

        $display("=== Finished data_memory testbench ===");
        $finish;
    end

endmodule


//-------------------------------------------------------------

//extender
module extender (
    input [13:0] imm,
    input sign_ext,
    output reg [31:0] extended
);
    always @(*) begin
        if (sign_ext)
            extended = {{18{imm[13]}}, imm};
        else
            extended = {18'b0, imm};
    end
endmodule

//tb
module tb_extender;

  reg [13:0] imm;
  reg sign_ext; // 0 = zero extend, 1 = sign extend
  wire [31:0] extended;

  extender uut (
    .imm(imm),
    .sign_ext(sign_ext),
    .extended(extended)
  );

  initial begin
    // Case 1: Zero Extend positive immediate
    sign_ext = 0;
    imm = 14'b0000_0001_0011_00; 
    #10;
    $display("Zero Extend 0x%h = %h (Expected: 0000004C)", imm, extended);

    // Case 2: Sign Extend positive value
    sign_ext = 1;
    imm = 14'd50;
    #10;
    $display("Sign Extend 50 = %h (Expected: 00000032)", extended);

    // Case 3: Sign Extend negative value (-1 = 14'h3FFF)
    sign_ext = 1;
    imm = 14'b11111111111111; // -1 in 14-bit
    #10;
    $display("Sign Extend -1 = %h (Expected: FFFFFFFF)", extended);

    // Case 4: Zero Extend for same negative value
    sign_ext = 0;
    #10;
    $display("Zero Extend 0x3FFF = %h (Expected: 00003FFF)", extended);

    $finish;
  end
endmodule
//--------------------------------------------------------------------------	 
module mux2x1 (a0, a1, s, out);	
	
    // parameter 
    parameter bus_width = 32;

    input [(bus_width-1):0] a0, a1;
    input s;
    output reg [(bus_width-1):0] out;	

    always @(*) begin
        if (s == 0)
            out = a0;
        else
            out = a1;
    end

endmodule		 

//tb
`timescale 1ns / 1ps

module tb_mux2x1;

    // Parameters
    parameter WIDTH = 32;

    // Inputs
    reg [WIDTH-1:0] a0, a1;
    reg s;

    // Output
    wire [WIDTH-1:0] out;

    // Instantiate the mux2x1
    mux2x1 #(WIDTH) uut (
        .a0(a0),
        .a1(a1),
        .s(s),
        .out(out)
    );

    initial begin
        $display("=== Starting mux2x1 testbench ===");
        $display("Time\ts\tA0\t\tA1\t\tOUT");

        // Test case 1: s = 0
        a0 = 32'hAAAAAAAA;
        a1 = 32'h55555555;
        s = 0;
        #10;
        $display("%0dns\t%b\t%h\t%h\t%h", $time, s, a0, a1, out);

        // Test case 2: s = 1
        s = 1;
        #10;
        $display("%0dns\t%b\t%h\t%h\t%h", $time, s, a0, a1, out);

        // Test case 3: a0 = 0, a1 = FFFFFFFF, s = 0 then 1
        a0 = 32'h00000000;
        a1 = 32'hFFFFFFFF;
        s = 0;
        #10;
        $display("%0dns\t%b\t%h\t%h\t%h", $time, s, a0, a1, out);

        s = 1;
        #10;
        $display("%0dns\t%b\t%h\t%h\t%h", $time, s, a0, a1, out);

        $display("=== Finished mux2x1 testbench ===");
        $finish;
    end

endmodule

//----------------------------------------------
	//adder for BTA
module adder (a, b, BTA);

    // define parameters for lengths
    parameter data_width = 32;

    input signed [data_width-1:0] a, b; 
    output reg signed [data_width-1:0] BTA;

    always @(*) begin
        BTA = a + b;
    end

endmodule						  

//tb
`timescale 1ns / 1ps

module tb_adder;

    // Parameters
    parameter data_width = 32;

    // Testbench signals
    reg signed [data_width-1:0] a, b;
    wire signed [data_width-1:0] BTA;

    // Instantiate the adder module
    adder #(data_width) uut (
        .a(a),
        .b(b),
        .BTA(BTA)
    );

    initial begin
        $display("=== Starting adder testbench ===");
        $display("Time\ta\t\tb\t\tBTA");

        // Test 1: positive + positive
        a = 10;
        b = 5;
        #10;
        $display("%0dns\t%0d\t%0d\t%0d", $time, a, b, BTA);

        // Test 2: positive + negative
        a = 20;
        b = -8;
        #10;
        $display("%0dns\t%0d\t%0d\t%0d", $time, a, b, BTA);

        // Test 3: negative + negative
        a = -15;
        b = -5;
        #10;
        $display("%0dns\t%0d\t%0d\t%0d", $time, a, b, BTA);

        // Test 4: zero + value
        a = 0;
        b = 1234;
        #10;
        $display("%0dns\t%0d\t%0d\t%0d", $time, a, b, BTA);

        // Test 5: large values
        a = 32'sd1_000_000_000;
        b = 32'sd1_000_000_000;
        #10;
        $display("%0dns\t%0d\t%0d\t%0d", $time, a, b, BTA);

        $display("=== Finished adder testbench ===");
        $finish;
    end

endmodule

//----------------------------------------------		  
//adder for next pc
module adder_2 (a, next_PC);

    parameter data_width = 32;
    input [data_width-1:0] a;
    output reg [data_width-1:0] next_PC;

    always @(*) 
        next_PC = a + 1;

endmodule				  
//tb
`timescale 1ns / 1ps

module tb_adder_2;

    // Parameter
    parameter data_width = 32;

    // Testbench signals
    reg  [data_width-1:0] a;
    wire [data_width-1:0] next_PC;

    // Instantiate the adder_2 module
    adder_2 #(data_width) uut (
        .a(a),
        .next_PC(next_PC)
    );

    initial begin
        $display("=== Starting adder_2 testbench ===");
        $display("Time\ta\t\tnext_PC");

        // Test 1: a = 0
        a = 0;
        #10;
        $display("%0dns\t%h\t%h", $time, a, next_PC);

        // Test 2: a = 5
        a = 32'h00000005;
        #10;
        $display("%0dns\t%h\t%h", $time, a, next_PC);

        // Test 3: a = 0xFFFFFFFF (overflow test)
        a = 32'hFFFFFFFF;
        #10;
        $display("%0dns\t%h\t%h", $time, a, next_PC);

        // Test 4: a = 0x7FFFFFFF (max positive)
        a = 32'h7FFFFFFF;
        #10;
        $display("%0dns\t%h\t%h", $time, a, next_PC);

        $display("=== Finished adder_2 testbench ===");
        $finish;
    end

endmodule

//------------------------------------------------------
module mux4x1 (a0, a1, a2, a3, s, out);

    // parameter
    parameter bus_width = 32;

    input [(bus_width-1):0] a0, a1, a2, a3;
    input [1:0] s;
    output reg [(bus_width-1):0] out;

    always @(*) begin
        case (s)
            2'b00: out = a0;
            2'b01: out = a1;
            2'b10: out = a2;
            2'b11: out = a3;
            default: out = a0;
        endcase
    end

endmodule	 
//tb
`timescale 1ns / 1ps

module tb_mux4x1;

    // Parameters
    parameter bus_width = 32;

    // Testbench signals
    reg [bus_width-1:0] a0, a1, a2, a3;
    reg [1:0] s;
    wire [bus_width-1:0] out;

    // Instantiate the mux4x1
    mux4x1 #(bus_width) uut (
        .a0(a0),
        .a1(a1),
        .a2(a2),
        .a3(a3),
        .s(s),
        .out(out)
    );

    initial begin
        $display("=== Starting mux4x1 testbench ===");
        $display("Time\ts\tOUT");

        // Assign values
        a0 = 32'hAAAAAAAA;
        a1 = 32'hBBBBBBBB;
        a2 = 32'hCCCCCCCC;
        a3 = 32'hDDDDDDDD;

        // Test all selector values
        s = 2'b00; #10;
        $display("%0dns\t%2b\t%h", $time, s, out);

        s = 2'b01; #10;
        $display("%0dns\t%2b\t%h", $time, s, out);

        s = 2'b10; #10;
        $display("%0dns\t%2b\t%h", $time, s, out);

        s = 2'b11; #10;
        $display("%0dns\t%2b\t%h", $time, s, out);

        $display("=== Finished mux4x1 testbench ===");
        $finish;
    end

endmodule

//---------------------------------------------------
module flip_flop_toggle (
    input clk,
    input df_reset,
    output reg clknum
);

    always @(posedge clk or posedge df_reset) begin
        if (df_reset)
            clknum <= 0;
        else
            clknum <= ~clknum;
    end
endmodule	   

//tb
`timescale 1ns / 1ps

module tb_flip_flop_toggle;

    reg clk = 0;
    reg df_reset;
    wire clknum;

    // Instantiate the Unit Under Test
    flip_flop_toggle uut (
        .clk(clk),
        .df_reset(df_reset),
        .clknum(clknum)
    );

    // Generate clock with 10ns period
    always #5 clk = ~clk;

    initial begin
        $display("=== Starting flip_flop_toggle testbench ===");
        $display("Time\tclk\tdf_reset\tclknum");

        // Initial values
        df_reset = 1; #10;
        df_reset = 0;

        // Observe toggle behavior for several cycles
        repeat (6) begin
            #10; // let clock toggle
            $display("%0dns\t%b\t%b\t\t%b", $time, clk, df_reset, clknum);
        end

        // Apply df_reset again
        df_reset = 1; #10;
        df_reset = 0;

        // Continue toggling
        repeat (4) begin
            #10;
            $display("%0dns\t%b\t%b\t\t%b", $time, clk, df_reset, clknum);
        end

        $display("=== Finished flip_flop_toggle testbench ===");
        $finish;
    end

endmodule


//-------------------------------------------------	   

// Corrected Main Control Unit
module MainControl(
    input  [5:0] opcode,
    input  [2:0] state,
    input        evenc,      // 1 = even register, 0 = odd register

    output reg MemRead,
    output reg MemWrite,
    output reg MemtoReg,
    output reg RegWrite,
    output reg RegDst,
    output reg ALUSrc,
    output reg [1:0] PCsrc,
    output reg       PCWrite,
    output reg       IorD,        // Memory address source
    output reg       IRWrite,     // Instruction register write
    output reg       Branch,
    output reg       Jump,
    output reg       Exception,
    output reg [2:0] ALUOp,
	output reg DFreset

);

    // FSM states
    parameter IFETCH     = 3'd0,
              IDECODE    = 3'd1,
              EXECUTE    = 3'd2,
              MEM_ACCESS = 3'd3,
              WRITE_BACK = 3'd4,
              BRANCH     = 3'd5;

    // Opcodes
    parameter OR_OP = 6'd0,  ADD_OP = 6'd1,  SUB_OP = 6'd2,  CMP_OP = 6'd3,
              ORI   = 6'd4,  ADDI   = 6'd5,  LW     = 6'd6,  SW     = 6'd7,
              LDW   = 6'd8,  SDW    = 6'd9,  BZ     = 6'd10, BGZ    = 6'd11,
              BLZ   = 6'd12, JR     = 6'd13, JUMP   = 6'd14, CALL   = 6'd15;

    always @(*) begin
        // Default values
        MemRead   = 0; MemWrite  = 0; MemtoReg  = 0; RegWrite  = 0;
        RegDst    = 0; ALUSrc    = 0; PCsrc     = 2'b00; 
        PCWrite   = 0; IorD      = 0; IRWrite   = 0; Branch    = 0;
        Jump      = 0; Exception = 0; ALUOp     = 3'b100;DFreset = 1; // NOP

        case(state)
            IFETCH: begin
                MemRead  = 1;           // Read instruction from memory
                IorD     = 0;           // Use PC for memory address
                IRWrite  = 1;           // Write to instruction register
                // PCWrite handled by PC_control module
            end

            IDECODE: begin
                case(opcode)
                    CALL: begin
                        // Save return address (PC+1) to R14
                        RegWrite = 1;
                        RegDst   = 1;        // Write to Rt (should be R14)
                        ALUSrc   = 1;        // Use immediate (but we want PC+1)
                        ALUOp    = 3'b001;   // ADD operation
                        // Note: This might need special handling for PC+1
                    end
                    LDW, SDW: begin
                        Exception = ~evenc;  // Exception if odd register
                    end
                    // Jump and JR handled by PC_control
                endcase
            end

            EXECUTE: begin
                case(opcode)
                    OR_OP: begin
                        ALUOp = 3'b000;      // OR operation
                    end
                    ADD_OP: begin
                        ALUOp = 3'b001;      // ADD operation
                    end
                    SUB_OP: begin
                        ALUOp = 3'b010;      // SUB operation
                    end
                    CMP_OP: begin
                        ALUOp = 3'b011;      // Compare operation
                    end
                    ORI: begin
                        ALUSrc = 1;          // Use immediate
                        ALUOp  = 3'b000;     // OR operation
                    end
                    ADDI: begin
                        ALUSrc = 1;          // Use immediate
                        ALUOp  = 3'b001;     // ADD operation
                    end
                    LW, SW, LDW, SDW: begin
                        ALUSrc = 1;          // Use immediate (offset)
                        ALUOp  = 3'b001;     // ADD for address calculation
                    end
                    BZ, BGZ, BLZ: begin
                        ALUOp = 3'b011;      // Compare operation (sets flags)
                    end
                endcase
            end

            MEM_ACCESS: begin
                IorD = 1;                    // Use ALU result for memory address
                case(opcode)
                    LW, LDW: begin
                        MemRead = 1;
                    end
                    SW, SDW: begin
                        MemWrite = 1;
                    end
                endcase
            end

            WRITE_BACK: begin
                case(opcode)
                    OR_OP, ADD_OP, SUB_OP, CMP_OP, ORI, ADDI: begin
                        RegWrite = 1;        // Write ALU result
                        MemtoReg = 0;        // Use ALU result
                        RegDst   = 0;        // Write to Rd
                    end
                    LW: begin
                        RegWrite = 1;        // Write memory data
                        MemtoReg = 1;        // Use memory data
                        RegDst   = 0;        // Write to Rd
                    end
                    LDW: begin
                        RegWrite = 1;        // Write memory data
                        MemtoReg = 1;        // Use memory data
                        // RegDst handling for LDW: Rd in first cycle, Rd+1 in second
                        RegDst = evenc ? 0 : 1;  // First cycle: Rd, Second cycle: Rd+1
                    end
                    SDW: begin
                        // SDW doesn't write back to registers
                        RegWrite = 0;
                    end
                    SW: begin
                        // SW doesn't write back to registers
                        RegWrite = 0;
                    end
                endcase
            end

            BRANCH: begin
                Branch = 1;
                // PCsrc and PCWrite handled by PC_control module
            end

        endcase
		case (state)
    IDECODE: begin
        case (opcode)
            LDW, SDW: begin
                Exception = ~evenc;
                DFreset = 0;  // allow toggle during LDW/SDW
            end
            default: begin
                DFreset = 1;  // force reset for other instructions
            end
        endcase
    end
    default: DFreset = 1; // default
endcase
    end
endmodule	

//main control tb 
`timescale 1ns / 1ps

module tb_MainControl;

    reg [5:0] opcode;
    reg [2:0] state;
    reg evenc;
    wire MemRead, MemWrite, MemtoReg, RegWrite, RegDst, ALUSrc;
    wire [1:0] PCsrc;
    wire PCWrite, IorD, IRWrite, Branch, Jump, Exception;
    wire [2:0] ALUOp;
    wire DFreset;

    // Instantiate the DUT
    MainControl uut (
        .opcode(opcode),
        .state(state),
        .evenc(evenc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemtoReg(MemtoReg),
        .RegWrite(RegWrite),
        .RegDst(RegDst),
        .ALUSrc(ALUSrc),
        .PCsrc(PCsrc),
        .PCWrite(PCWrite),
        .IorD(IorD),
        .IRWrite(IRWrite),
        .Branch(Branch),
        .Jump(Jump),
        .Exception(Exception),
        .ALUOp(ALUOp),
        .DFreset(DFreset)
    );

    task print_control_signals;
        $display("Time=%0t | Opcode=%0d | State=%0d | Even=%b || RegWrite=%b, MemRead=%b, MemWrite=%b, MemtoReg=%b, ALUSrc=%b, PCWrite=%b, IRWrite=%b, DFreset=%b, Exception=%b, ALUOp=%b",
                  $time, opcode, state, evenc, RegWrite, MemRead, MemWrite, MemtoReg, ALUSrc, PCWrite, IRWrite, DFreset, Exception, ALUOp);
    endtask

    initial begin
        $display("=== Starting MainControl testbench ===");

        // Test LDW with even Rd (evenc = 1)
        opcode = 6'd8; // LDW
        state = 3'd1;  // IDECODE
        evenc = 1;
        #10; print_control_signals();

        // Test LDW with odd Rd (evenc = 0)
        evenc = 0;
        #10; print_control_signals();

        // Test SDW with odd source reg (evenc = 0)
        opcode = 6'd9; // SDW
        state = 3'd1;
        evenc = 0;
        #10; print_control_signals();

        // Test OR in EXECUTE
        opcode = 6'd0;
        state = 3'd2;
        evenc = 1;
        #10; print_control_signals();

        // Test ADDI in EXECUTE
        opcode = 6'd5;
        #10; print_control_signals();

        // Test CLL in IDECODE
        opcode = 6'd15;
        state = 3'd1;
        #10; print_control_signals();

        // Test LDW in WRITE_BACK with even
        opcode = 6'd8;
        state = 3'd4;
        evenc = 1;
        #10; print_control_signals();

        // Test LDW in WRITE_BACK with odd
        evenc = 0;
        #10; print_control_signals();

        // Test SDW in WRITE_BACK (should not write to RegFile)
        opcode = 6'd9;
        evenc = 1;
        #10; print_control_signals();

        $display("=== Finished MainControl testbench ===");
        $finish;
    end

endmodule


//-----------------------------------------
// Corrected ALU Control Unit
module ALU_control (
    input [5:0] opcode,
    input [2:0] state,          // Changed to 3-bit
    output reg [2:0] ALU_opcode
);
    // Define ALU operation codes
    parameter OR_OP  = 3'b000;
    parameter ADD_OP = 3'b001;
    parameter SUB_OP = 3'b010;
    parameter CMP_OP = 3'b011;
    parameter NOP_OP = 3'b100;

    // FSM States - corrected to 3-bit
    parameter IFETCH     = 3'd0,
              IDECODE    = 3'd1,
              EXECUTE    = 3'd2,
              MEM_ACCESS = 3'd3,
              WRITE_BACK = 3'd4,
              BRANCH     = 3'd5;

    always @(*) begin
        ALU_opcode = NOP_OP;  // default
        
        case (state)
            EXECUTE, BRANCH: begin  // Added BRANCH state
                case (opcode)
                    6'd0:  ALU_opcode = OR_OP;   // OR
                    6'd1:  ALU_opcode = ADD_OP;  // ADD
                    6'd2:  ALU_opcode = SUB_OP;  // SUB
                    6'd3:  ALU_opcode = CMP_OP;  // CMP
                    6'd4:  ALU_opcode = OR_OP;   // ORI
                    6'd5:  ALU_opcode = ADD_OP;  // ADDI
                    6'd6:  ALU_opcode = ADD_OP;  // LW
                    6'd7:  ALU_opcode = ADD_OP;  // SW
                    6'd8:  ALU_opcode = ADD_OP;  // LDW
                    6'd9:  ALU_opcode = ADD_OP;  // SDW
                    6'd10: ALU_opcode = CMP_OP;  // BZ
                    6'd11: ALU_opcode = CMP_OP;  // BGZ
                    6'd12: ALU_opcode = CMP_OP;  // BLZ
                    6'd13: ALU_opcode = ADD_OP;  // JR
                    6'd14: ALU_opcode = ADD_OP;  // J
                    6'd15: ALU_opcode = ADD_OP;  // CLL
                    default: ALU_opcode = NOP_OP;
                endcase
            end
            default: ALU_opcode = NOP_OP;
        endcase
    end
endmodule	 
//ALU tb
`timescale 1ns / 1ps

module tb_ALU_control;

    // Inputs
    reg [5:0] opcode;
    reg [2:0] state;

    // Output
    wire [2:0] ALU_opcode;

    // Instantiate the Unit Under Test (UUT)
    ALU_control uut (
        .opcode(opcode),
        .state(state),
        .ALU_opcode(ALU_opcode)
    );

    // For readable output
    function [79:0] get_op_name(input [5:0] op);
        case (op)
            6'd0:  get_op_name = "OR";
            6'd1:  get_op_name = "ADD";
            6'd2:  get_op_name = "SUB";
            6'd3:  get_op_name = "CMP";
            6'd4:  get_op_name = "ORI";
            6'd5:  get_op_name = "ADDI";
            6'd6:  get_op_name = "LW";
            6'd7:  get_op_name = "SW";
            6'd8:  get_op_name = "LDW";
            6'd9:  get_op_name = "SDW";
            6'd10: get_op_name = "BZ";
            6'd11: get_op_name = "BGZ";
            6'd12: get_op_name = "BLZ";
            6'd13: get_op_name = "JR";
            6'd14: get_op_name = "J";
            6'd15: get_op_name = "CLL";
            default: get_op_name = "UNKNOWN";
        endcase
    endfunction

    initial begin
        $display("=== Starting ALU_control testbench ===");
        $display("Time\topcode\tstate\tALU_opcode");

        // Test all opcodes during EXECUTE state
        state = 3'd2;  // EXECUTE
        for (int i = 0; i <= 15; i++) begin
            opcode = i;
            #10;
            $display("%0dns\t%s\t%d\t%03b", $time, get_op_name(opcode), state, ALU_opcode);
        end

        // Test BRANCH state
        state = 3'd5;  // BRANCH
        for (int i = 10; i <= 12; i++) begin
            opcode = i;
            #10;
            $display("%0dns\t%s\t%d\t%03b", $time, get_op_name(opcode), state, ALU_opcode);
        end

        // Test default state (e.g., IFETCH) => should return NOP
        state = 3'd0; opcode = 6'd1; #10;
        $display("%0dns\t%s\t%d\t%03b (expected: NOP)", $time, get_op_name(opcode), state, ALU_opcode);

        $display("=== Finished ALU_control testbench ===");
        $finish;
    end

endmodule

//---------------------------------------------
// Corrected PC Control Unit
module PC_control (
    input [5:0] opcode,
    input zero, isPos, isNeg,
    input [2:0] state,
    input evenc,
    output reg [1:0] PCsrc,
    output reg PCWrite
);			 

//evenc: 0 -> ODD -> second cycle , 1 -> Even -> first cycle 

    // FSM States
    parameter IFETCH     = 3'd0,
              IDECODE    = 3'd1,
              EXECUTE    = 3'd2,
              MEM_ACCESS = 3'd3,
              WRITE_BACK = 3'd4,
              BRANCH     = 3'd5;

    // Opcodes
    parameter J   = 6'd14, CALL = 6'd15, JR  = 6'd13,
              BZ  = 6'd10, BGZ  = 6'd11, BLZ = 6'd12,
              LDW = 6'd8,  SDW  = 6'd9;

    always @(*) begin
        // Default values
        PCWrite = 0;
        PCsrc   = 2'b00;  // Default: PC + 1

        case (state)
            IFETCH: begin
                // In fetch state, we want to increment PC normally
                // But freeze for LDW/SDW second cycle
                if ((opcode == LDW || opcode == SDW) && ~evenc) begin
                    PCWrite = 0;  // Freeze PC for second cycle
                end else begin
                    PCWrite = 1;  // Normal PC increment
                    PCsrc   = 2'b00;  // PC + 1
                end
            end

            IDECODE: begin
                case (opcode)
                    J: begin
                        PCWrite = 1;
                        PCsrc   = 2'b01;  // Jump target from immediate
                    end
                    CALL: begin
                        PCWrite = 1;
                        PCsrc   = 2'b01;  // Jump target from immediate
                        // Note: Return address saving handled in main control
                    end
                    JR: begin
                        PCWrite = 1;
                        PCsrc   = 2'b11;  // Use register value (BusA) - input 3 of MUX
                    end
                    default: begin
                        PCWrite = 0;  // Don't update PC in decode for other instructions
                    end
                endcase
            end

            EXECUTE: begin
                // No PC updates during execute phase for most instructions
                PCWrite = 0;
            end

            MEM_ACCESS: begin
                // No PC updates during memory access
                PCWrite = 0;
            end

            WRITE_BACK: begin
                // Normal PC increment after instruction completion
                // Exception: LDW/SDW may need to stay for second cycle
                if ((opcode == LDW || opcode == SDW) && ~evenc) begin
                    PCWrite = 0;  // Stay for second cycle
                end else begin
                    PCWrite = 1;
                    PCsrc   = 2'b00;  // PC + 1
                end
            end

            BRANCH: begin
                PCWrite = 1;
                
                case (opcode)
                    BZ: begin
                        PCsrc = zero ? 2'b10 : 2'b00;  // Branch if zero
                    end
                    BGZ: begin
                        PCsrc = isPos ? 2'b10 : 2'b00;  // Branch if positive
                    end
                    BLZ: begin
                        PCsrc = isNeg ? 2'b10 : 2'b00;  // Branch if negative
                    end
                    default: begin
                        PCsrc = 2'b00;  // Default to PC + 1
                    end
                endcase
            end

            default: begin
                PCWrite = 1;
                PCsrc   = 2'b00;
            end
        endcase
    end

endmodule	   	   
//PC tb
`timescale 1ns / 1ps

module tb_PC_control;

    reg [5:0] opcode;
    reg zero, isPos, isNeg;
    reg [2:0] state;
    reg evenc;
    wire [1:0] PCsrc;
    wire PCWrite;

    // Instantiate the Unit Under Test
    PC_control uut (
        .opcode(opcode),
        .zero(zero),
        .isPos(isPos),
        .isNeg(isNeg),
        .state(state),
        .evenc(evenc),
        .PCsrc(PCsrc),
        .PCWrite(PCWrite)
    );

    // Procedure to test one case
    task test_case;
        input [5:0] op;
        input [2:0] st;
        input z, p, n, ev;
        begin
            opcode = op;
            state = st;
            zero = z;
            isPos = p;
            isNeg = n;
            evenc = ev;
            #5; // wait
            $display("Time=%0t ns | Opcode=%0d | State=%0d | Zero=%b Pos=%b Neg=%b | Evenc=%b || PCWrite=%b, PCsrc=%b", 
                     $time, opcode, state, zero, isPos, isNeg, evenc, PCWrite, PCsrc);
        end
    endtask

    initial begin
        $display("=== Starting PC_control testbench ===");

        // IFETCH state tests
        test_case(6'd0, 3'd0, 0, 0, 0, 1);  // Normal instruction, PC should increment
        test_case(6'd8, 3'd0, 0, 0, 0, 0);  // LDW odd: no PC update
        test_case(6'd9, 3'd0, 0, 0, 0, 0);  // SDW odd: no PC update
        test_case(6'd8, 3'd0, 0, 0, 0, 1);  // LDW even: PC should increment

        // IDECODE state
        test_case(6'd14, 3'd1, 0, 0, 0, 1); // JUMP
        test_case(6'd15, 3'd1, 0, 0, 0, 1); // CALL
        test_case(6'd13, 3'd1, 0, 0, 0, 1); // JR
        test_case(6'd1,  3'd1, 0, 0, 0, 1); // Regular instruction: no PC update

        // WRITE_BACK
        test_case(6'd8, 3'd4, 0, 0, 0, 0);  // LDW odd: freeze
        test_case(6'd8, 3'd4, 0, 0, 0, 1);  // LDW even: PC + 1

        // BRANCH state
        test_case(6'd10, 3'd5, 1, 0, 0, 1); // BZ, should branch
        test_case(6'd11, 3'd5, 0, 1, 0, 1); // BGZ, should branch
        test_case(6'd12, 3'd5, 0, 0, 1, 1); // BLZ, should branch
        test_case(6'd10, 3'd5, 0, 0, 0, 1); // BZ not taken

        $display("=== Finished PC_control testbench ===");
        $finish;
    end
endmodule



//===============================================================
//datapath CG
module datapath (
    input clk,
    input reset,
    input [3:0] state,
    input [1:0] clknum,    // from toggle FF for LDW/SDW

    output zero,
    output isPos,
    output isNeg,
    output [5:0] opcode_out, // For control unit
    output [31:0] inst_out, 	// For debugging
	output [31:0] PC_out  
);

    // Program Counter (PC)
    reg [31:0] PC;
    wire [31:0] next_PC;

    // Instruction Register
    reg [31:0] IR;
    wire [31:0] inst;

    // Instruction Fields
    wire [5:0] opcode = IR[31:26];
    wire [3:0] Rd     = IR[25:22];
    wire [3:0] Rs     = IR[21:18];
    wire [3:0] Rt     = IR[17:14];
    wire [13:0] Imm   = IR[13:0];

    assign opcode_out = opcode;
    assign inst_out = IR; 
	assign PC_out = PC;
    wire evenc = ~Rd[0];

    // Control Signals
    wire MemRead, MemWrite, MemtoReg, RegWrite, RegDst, ALUSrc;
    wire [1:0] PCsrc;
    wire PCsrc2, PCWrite, IorD, IRWrite;
    wire Branch, Jump, Exception;
    wire [2:0] ALUOp;
    wire [2:0] ALU_opcode;

    // Instantiate Control Units
    MainControl main_ctrl (
        .opcode(opcode), .state(state[2:0]), .evenc(evenc),
        .MemRead(MemRead), .MemWrite(MemWrite),
        .MemtoReg(MemtoReg), .RegWrite(RegWrite),
        .RegDst(RegDst), .ALUSrc(ALUSrc),
        .PCsrc(PCsrc), .PCWrite(PCWrite),
        .IorD(IorD), .IRWrite(IRWrite),
        .Branch(Branch), .Jump(Jump), .Exception(Exception),
        .ALUOp(ALUOp)
    );

    ALU_control alu_ctrl (
        .opcode(opcode), .state(state[2:0]), .ALU_opcode(ALU_opcode)
    );

    PC_control pc_ctrl (
        .opcode(opcode), .zero(zero), .isPos(isPos), .isNeg(isNeg),
        .state(state[2:0]), .evenc(evenc), .PCsrc(PCsrc), .PCWrite(PCWrite)
    );

    // Instruction Memory
    instruction_memory instr_mem (
        .addr(IorD ? ALU_result : PC),
        .instruction(inst)
    );

    always @(posedge clk) begin
        if (IRWrite)
            IR <= inst;
    end

    // PC Update Logic
    wire [31:0] pc_plus_1, branch_target, jump_target;
    wire [31:0] ext_imm;
    adder_2 pc_increment (.a(PC), .next_PC(pc_plus_1));
    extender ext_unit (.imm(Imm), .sign_ext(1), .extended(ext_imm));
    adder branch_adder (.a(PC), .b(ext_imm), .BTA(branch_target));
    assign jump_target = {PC[31:28], Imm, 4'b0000};

    // MUXes for PC control
    wire [31:0] mux_pc4_out;
    mux4x1 pc_src_mux (
        .a0(pc_plus_1), .a1(branch_target), .a2(jump_target), .a3(32'b0),
        .s(PCsrc), .out(mux_pc4_out)
    );
    wire [31:0] BusA;
    mux2x1 pc_final_mux (
        .a0(mux_pc4_out), .a1(BusA), .s(PCsrc2), .out(next_PC)
    );

    always @(posedge clk) begin
        if (reset)
            PC <= 0;
        else if (PCWrite)
            PC <= next_PC;
    end		   
	always @(posedge clk) begin
    $display("DEBUG: BusA = %h | BusB = %h | ALU_result = %h | BusW = %h", BusA, BusB, ALU_result, BusW);
end


    // Register File
    wire [31:0] BusB, BusW;
    wire [3:0] reg_write_addr;
    reg_file regfile (
        .clk(clk),.reset(reset),.RegWr(RegWrite),
        .addr_read1(Rs), .addr_read2(Rt), .addr_write(reg_write_addr),
        .bus_write(BusW), .bus_read1(BusA), .bus_read2(BusB)
    );
    assign reg_write_addr = (RegDst == 0) ? Rd : Rt;

    // ALU
    wire [31:0] ALU_B_input, ALU_result;
    mux2x1 alu_src_mux (
        .a0(BusB), .a1(ext_imm), .s(ALUSrc), .out(ALU_B_input)
    );
    ALU alu (
        .opcode(ALU_opcode), .a(BusA), .b(ALU_B_input),
        .result(ALU_result), .zero(zero), .isPos(isPos), .isNeg(isNeg)
    );

    // Data Memory
    wire [31:0] MemOut;
    data_memory dmem (
        .clk(clk), .MemRd(MemRead), .MemWr(MemWrite),
        .addr(ALU_result), .data_in(BusB), .data_out(MemOut)
    );

    // Write Back MUX
    mux2x1 wb_mux (
        .a0(ALU_result), .a1(MemOut), .s(MemtoReg), .out(BusW)
    );

endmodule					

//testbench
`timescale 1ns / 1ps

module tb_datapath;

    reg clk = 0;
    reg reset;
    reg [3:0] state;
    reg [1:0] clknum;

    wire zero, isPos, isNeg;
    wire [5:0] opcode_out;
    wire [31:0] inst_out;	
	wire [31:0] PC_out;

    // Instantiate the datapath
    datapath uut (
        .clk(clk),
        .reset(reset),
        .state(state),
        .clknum(clknum),
        .zero(zero),
        .isPos(isPos),
        .isNeg(isNeg),
        .opcode_out(opcode_out),
        .inst_out(inst_out),
		.PC_out(PC_out)
    );

    // Clock generator (10ns period)
    always #5 clk = ~clk;

    initial begin
        $display("==== Starting datapath simulation ====");
        reset = 1;
        state = 4'd0;
        clknum = 2'b00;
        #10;

        reset = 0;

        // Simulate FSM cycle sequence for a few cycles
        repeat (30) begin
            #10;
            state = state + 1;
            clknum = clknum + 1; // simulate toggle every two cycles
        end

        $display("==== Simulation finished ====");
        $finish;
    end

    always @(posedge clk) begin
        $display("Time=%0t ns | State=%0d | PC=%h | Opcode=%0h | Inst=%h | Zero=%b | IsPos=%b | IsNeg=%b",
         $time, state, PC_out, opcode_out, inst_out, zero, isPos, isNeg);


    end															   
	always @(posedge clk) begin
    $display("Time=%0t ns | State=%0d | PC=%h | Opcode=%0h | Inst=%h | Zero=%b | IsPos=%b | IsNeg=%b",
             $time, state, PC_out, opcode_out, inst_out, zero, isPos, isNeg);

    $display("==== Register File Snapshot ====");
    $display("R0  = %h", uut.regfile.regs[0]);
    $display("R1  = %h", uut.regfile.regs[1]);
    $display("R2  = %h", uut.regfile.regs[2]);
    $display("R3  = %h", uut.regfile.regs[3]);
    $display("R4  = %h", uut.regfile.regs[4]);
    $display("R5  = %h", uut.regfile.regs[5]);
    $display("R6  = %h", uut.regfile.regs[6]);
    $display("R7  = %h", uut.regfile.regs[7]);
    $display("R8  = %h", uut.regfile.regs[8]);
    $display("R9  = %h", uut.regfile.regs[9]);
    $display("R10 = %h", uut.regfile.regs[10]);
    $display("R11 = %h", uut.regfile.regs[11]);
    $display("R12 = %h", uut.regfile.regs[12]);
    $display("R13 = %h", uut.regfile.regs[13]);
    $display("R14 = %h", uut.regfile.regs[14]);
    $display("R15 = %h", uut.regfile.regs[15]);
    $display("===============================");
end


endmodule


