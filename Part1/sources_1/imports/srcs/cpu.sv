//------------------------------------------------------------------------------
// Company: 		 UIUC ECE Dept.
// Engineer:		 Stephen Kempf
//
// Create Date:    
// Design Name:    ECE 385 Given Code - SLC-3 core
// Module Name:    SLC3
//
// Comments:
//    Revised 03-22-2007
//    Spring 2007 Distribution
//    Revised 07-26-2013
//    Spring 2015 Distribution
//    Revised 09-22-2015 
//    Revised 06-09-2020
//	  Revised 03-02-2021
//    Xilinx vivado
//    Revised 07-25-2023 
//    Revised 12-29-2023
//	  Revised  6-28-2024
//------------------------------------------------------------------------------

module cpu (
    input   logic        clk,
    input   logic        reset,

    input   logic        run_i,
    input   logic        continue_i,
    input   logic [15:0] sw_i,

    output  logic [15:0] hex_display_debug,
    output  logic [15:0] led_o,
    output  logic [7:0]  hex_seg_o,
    output  logic [3:0]  hex_grid_o,

    input   logic [15:0] mem_rdata,
    output  logic [15:0] mem_wdata,
    output  logic [15:0] mem_addr,
    output  logic        mem_mem_ena,
    output  logic        mem_wr_ena
);

    
    // Internal control signals
    logic ld_mar; 
    logic ld_mdr; 
    logic ld_ir; 
    logic ld_ben; 
    logic ld_cc; 
    logic ld_reg; 
    logic ld_pc; 
    logic ld_led;

    logic gate_pc;
    logic gate_mdr;
    logic gate_alu; 
    logic gate_marmux;

    logic [1:0] pcmux;
    logic       drmux;
    logic       sr1mux;
    logic       sr2mux;
    logic       addr1mux;
    logic [1:0] addr2mux;
    logic [1:0] aluk;
    logic       mio_en;
    logic [2:0] dr_in;
    logic [15:0] pc_in;
    // CPU-internal datapath signals
    logic [15:0] mdr_in;
    logic [15:0] mar; 
    logic [15:0] mdr;
    logic [15:0] ir;
    logic [15:0] pc;
    logic [15:0] bus;
    logic ben;
    logic [15:0] alu;
    logic [15:0] marmux;
    logic [15:0] pc_inc;
    logic [2:0] nzp;
    logic [2:0] nzp2;
    logic [15:0] addr1data;
    logic [15:0] addr2data;
    logic [15:0] sr1out, sr2out;
    
    // Memory-mapped I/O bridge wires
    logic [15:0] cpu_mem_rdata;
    logic [15:0] cpu_mem_addr;
    logic        cpu_mem_ena;
    logic        cpu_wr_ena;
    logic [15:0] cpu_mem_wdata;
    logic [2:0]  sr1in;
    logic [15:0] sr2in;
    logic [15:0] mioin;
    // Connect debug outputs
    assign led_o = ir;
    assign hex_display_debug = ir;


    // Instantiate control module
    control cpu_control (
        .clk(clk),
        .reset(reset),
        .ir(ir),
        .ben(ben),
        .continue_i(continue_i),
        .run_i(run_i),

        .ld_mar(ld_mar),
        .ld_mdr(ld_mdr),
        .ld_ir(ld_ir),
        .ld_ben(ld_ben),
        .ld_cc(ld_cc),
        .ld_reg(ld_reg),
        .ld_pc(ld_pc),
        .ld_led(ld_led),

        .gate_pc(gate_pc),
        .gate_mdr(gate_mdr),
        .gate_alu(gate_alu),
        .gate_marmux(gate_marmux),

        .pcmux(pcmux),
        .drmux(drmux),
        .sr1mux(sr1mux),
        .sr2mux(sr2mux),
        .addr1mux(addr1mux),
        .addr2mux(addr2mux),
        .aluk(aluk),
        .mio_en(mio_en),

        .mem_mem_ena(mem_mem_ena),
        .mem_wr_ena(mem_wr_ena)
    );

    // Load registers
    
    load_reg #(.DATA_WIDTH(16)) ir_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_ir),
        .data_i(mdr),
        .data_q(ir)
    );

    load_reg #(.DATA_WIDTH(16)) pc_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_pc),
        .data_i(pc_in),
        .data_q(pc)
    );

    load_reg #(.DATA_WIDTH(16)) mar_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_mar),
        .data_i(bus),  
        .data_q(mar)
    );

    load_reg #(.DATA_WIDTH(16)) mdr_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_mdr),
        .data_i(mioin),  
        .data_q(mdr)
    );
    logic ben_input;
    assign ben_input = (ir[11] & nzp[0])| (ir[10] & nzp[1]) | (ir[9] & nzp[2]);
    
    load_reg #(.DATA_WIDTH(16)) ben_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_ben),
        .data_i(ben_input),  
        .data_q(ben)
    );
    
    load_reg #(.DATA_WIDTH(16)) cc_reg (
        .clk(clk),
        .reset(reset),
        .load(ld_cc),
        .data_i(nzp2),  
        .data_q(nzp)
    );
    
    regfile #(.DATA_WIDTH(16)) reg_file (
        .clock(clk), 
        .reset(reset),
        .dr(dr_in),
        .ld_reg(ld_reg),
        .sr1(sr1in),
        .sr2(ir[2:0]),
        .data_in(bus), 
        .sr1out(sr1out),
        .sr2out(sr2out)
    );
 
always_comb begin
    if (bus == 16'b0)
        nzp2 = 3'b010;  
    else if (bus[15] == 1)
        nzp2 = 3'b100;  
    else
        nzp2 = 3'b001;  
end

always_comb begin
    if(gate_pc) begin
        bus = pc;
    end else if (gate_mdr) begin
        bus = mdr;
    end else if (gate_alu) begin
        bus = alu;
    end else if (gate_marmux) begin 
        bus = marmux;
    end  else bus = 16'bX;
   
end 

always_comb begin
    if (drmux == 0) begin 
        dr_in = ir[11:9];
    end else begin
        dr_in = 3'b111;
    end
end

always_comb begin
    if (sr1mux == 0) begin 
        sr1in = ir[11:9];
    end else begin
        sr1in = ir[8:6];
    end
end

always_comb begin
    if (mio_en == 0) begin 
        mioin = bus;
    end else begin
        mioin = mem_rdata;
    end
end
always_comb begin
    if (ir[5] == 0) begin 
        sr2in = sr2out;
    end else begin
        sr2in = {16{ir[4:0]}};;
    end
end

always_comb begin 
    if (pcmux === 2'b00) begin 
        pc_in = pc + 1;
    end else if (pcmux == 2'b01) begin
        pc_in = bus;
    end else if (pcmux == 2'b10) begin 
        pc_in = marmux;
    end else pc_in = 16'bX;
end

always_comb begin 
    if (addr1mux == 0) begin
        addr1data = pc;
    end else begin 
        addr1data = sr1out;
    end

    if (addr2mux == 2'b00) begin
        addr2data = 16'h0000;
    end else if (addr2mux == 2'b01) begin 
        addr2data = {16{ir[5:0]}};
    end else if (addr2mux == 2'b10) begin
        addr2data = {6'b111111, ir[9:0]};
    end else begin 
        addr2data = {16{ir[10:0]}};
    end 
    marmux = addr1data + addr2data;
end 

always_comb begin 
    if (aluk == 2'b00) begin
        alu = sr1out + sr2in;
    end else if (aluk == 2'b01) begin
        alu = sr1out & sr2in;
    end else if (aluk == 2'b10) begin 
        alu = ~sr1out;
    end else begin 
        alu = sr1out;
    end
end
   
    assign mem_addr  = mar;
    assign mem_wdata = mdr;

endmodule



