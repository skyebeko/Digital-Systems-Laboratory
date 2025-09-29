`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/11/2025 12:05:59 PM
// Design Name: 
// Module Name: regfile
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module regfile #(
    parameter DATA_WIDTH = 16
) (
    input logic clock,
    input logic [2:0]dr,
    input logic ld_reg,
    input logic  [2:0]sr1,
    input logic  [2:0]sr2,
    input logic reset,
    input logic [15:0]data_in,
    output logic [15:0]sr1out,
    output logic [15:0]sr2out
    
    );
    
    logic [15:0] r0, r1, r2, r3, r4, r5, r6, r7;
    
    always_ff @ (posedge clock) begin 
        if(reset) begin
            r0 <= 0;
            r1 <= 0;
            r2 <= 0;
            r3 <= 0;
            r4 <= 0;
            r5 <= 0;
            r6 <= 0;
            r7 <= 0;
        end
        if (ld_reg) begin
            if (dr == 3'b000) r0 <= data_in;
            else if (dr == 3'b001) r1 <= data_in;
            else if (dr == 3'b010) r2 <= data_in;
            else if (dr == 3'b011) r3 <= data_in;
            else if (dr == 3'b100) r4 <= data_in;
            else if (dr == 3'b101) r5 <= data_in;
            else if (dr == 3'b110) r6 <= data_in;
            else r7 <= data_in;
        end
    end
    always_comb begin
        if (sr1 == 3'b000) sr1out = r0;
        else if (sr1 == 3'b001) sr1out = r1;
        else if (sr1 == 3'b010) sr1out = r2;
        else if (sr1 == 3'b011) sr1out = r3;
        else if (sr1 == 3'b100) sr1out = r4;
        else if (sr1 == 3'b101) sr1out = r5;
        else if (sr1 == 3'b110) sr1out = r6;
        else sr1out = r7;
    end
    always_comb begin
        if (sr2 == 3'b000) sr2out = r0;
        else if (sr2 == 3'b001) sr2out = r1;
        else if (sr2 == 3'b010) sr2out = r2;
        else if (sr2 == 3'b011) sr2out = r3;
        else if (sr2 == 3'b100) sr2out = r4;
        else if (sr2 == 3'b101) sr2out = r5;
        else if (sr2 == 3'b110) sr2out = r6;
        else sr2out = r7;
    end
endmodule
