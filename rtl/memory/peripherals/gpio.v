/**********************************************************************
 * gpio.v
 *
 * Simple memory-mapped GPIO peripheral.
 *
 * Register map (local offsets):
 *
 *   0x00  GPIO_OUT
 *         Output latch
 *
 *   0x04  GPIO_DIR
 *         Direction register
 *         1 = output
 *         0 = input
 *
 *   0x08  GPIO_IN
 *         Input pins
 *
 *********************************************************************/

`timescale 1ns / 1ps

module gpio
#(
    parameter WIDTH = 8
)
(
    input wire clk,
    input wire reset,

    //--------------------------------------------------------------
    // Local bus interface
    //--------------------------------------------------------------

    input  wire        cs,
    input  wire        rd,
    input  wire        wr,

    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    input  wire [3:0]  wmask,

    output reg  [31:0] rdata,


    //--------------------------------------------------------------
    // External GPIO pins
    //--------------------------------------------------------------

    input  wire [WIDTH-1:0] gpio_in,

    output wire [WIDTH-1:0] gpio_out,

    output wire [WIDTH-1:0] gpio_dir
);


    //--------------------------------------------------------------
    // Registers
    //--------------------------------------------------------------

    reg [WIDTH-1:0] out_reg;
    reg [WIDTH-1:0] dir_reg;



    //--------------------------------------------------------------
    // Register write
    //--------------------------------------------------------------

    always @(posedge clk)
    begin

        if(!reset)
        begin
            out_reg <= {WIDTH{1'b0}};
            dir_reg <= {WIDTH{1'b0}};
        end

        else if(cs && wr)
        begin

            case(addr[5:2])

                // GPIO_OUT
                4'h0:
                begin
                    if(wmask[0])
                        out_reg <= wdata[WIDTH-1:0];
                end


                // GPIO_DIR
                4'h1:
                begin
                    if(wmask[0])
                        dir_reg <= wdata[WIDTH-1:0];
                end


                default:
                    ;

            endcase
        end

    end



    //--------------------------------------------------------------
    // Register read
    //--------------------------------------------------------------

    always @(*)
    begin

        rdata = 32'h00000000;


        if(cs && rd)
        begin

            case(addr[5:2])

                // GPIO_OUT
                4'h0:
                    rdata = {{(32-WIDTH){1'b0}},out_reg};


                // GPIO_DIR
                4'h1:
                    rdata = {{(32-WIDTH){1'b0}},dir_reg};


                // GPIO_IN
                4'h2:
                    rdata = {{(32-WIDTH){1'b0}},gpio_in};


                default:
                    rdata = 32'h00000000;

            endcase

        end

    end



    //--------------------------------------------------------------
    // External pins
    //
    // Direction handling:
    //
    // output mode:
    //      pin driven by output latch
    //
    // input mode:
    //      high impedance
    //
    //--------------------------------------------------------------

    assign gpio_out = out_reg;

    assign gpio_dir = dir_reg;


endmodule
