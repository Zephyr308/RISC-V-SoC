/**********************************************************************
 * sram.v
 *
 * Simple synchronous-write SRAM for FemtoRV32 SoC.
 *
 * Features:
 *   - 32-bit data width
 *   - Byte write enables
 *   - Word aligned addressing
 *   - FPGA BRAM friendly
 *
 * Example mapping:
 *
 *   0x0001_0000 - 0x0001_FFFF
 *
 *********************************************************************/

`timescale 1ns / 1ps

module sram
#(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 32
)
(
    input  wire                  clk,

    input  wire                  enable,

    input  wire [31:0]           addr,

    input  wire [DATA_WIDTH-1:0] wdata,
    input  wire [3:0]            wmask,

    output wire [DATA_WIDTH-1:0] rdata
);


    //------------------------------------------------------------------
    // Memory size
    //
    // ADDR_WIDTH = 16
    //
    // 64KB byte address space
    //
    // 64KB / 4 bytes = 16384 words
    //------------------------------------------------------------------

    localparam WORD_ADDR_WIDTH = ADDR_WIDTH - 2;

    localparam RAM_WORDS =
        (1 << WORD_ADDR_WIDTH);


    //------------------------------------------------------------------
    // Memory array
    //------------------------------------------------------------------

    reg [DATA_WIDTH-1:0] mem [0:RAM_WORDS-1];


    //------------------------------------------------------------------
    // Word address
    //------------------------------------------------------------------

    wire [WORD_ADDR_WIDTH-1:0] word_addr;

    assign word_addr =
        addr[WORD_ADDR_WIDTH+1:2];


    //------------------------------------------------------------------
    // Read port
    //
    // FemtoRV32 performs aligned accesses.
    //------------------------------------------------------------------

    assign rdata =
        enable ?
        mem[word_addr] :
        32'h00000000;



    //------------------------------------------------------------------
    // Write port
    //
    // Byte write enables:
    //
    // wmask[0] -> bits 7:0
    // wmask[1] -> bits 15:8
    // wmask[2] -> bits 23:16
    // wmask[3] -> bits 31:24
    //------------------------------------------------------------------

    always @(posedge clk)
    begin

        if(enable)
        begin

            if(wmask[0])
                mem[word_addr][7:0]
                    <= wdata[7:0];

            if(wmask[1])
                mem[word_addr][15:8]
                    <= wdata[15:8];

            if(wmask[2])
                mem[word_addr][23:16]
                    <= wdata[23:16];

            if(wmask[3])
                mem[word_addr][31:24]
                    <= wdata[31:24];

        end

    end


endmodule
