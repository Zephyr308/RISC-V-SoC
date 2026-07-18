/**********************************************************************
 * timer.v
 *
 * Simple hardware timer peripheral.
 *
 * Features:
 *
 *   - 32-bit free-running counter
 *   - Enable/disable control
 *   - Programmable compare register
 *
 * Future:
 *   - Interrupt output
 *   - RISC-V machine timer support
 *
 *********************************************************************/

`timescale 1ns / 1ps


module timer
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
    // Optional future interrupt
    //--------------------------------------------------------------

    output wire irq
);



    //--------------------------------------------------------------
    // Registers
    //--------------------------------------------------------------

    reg [31:0] counter;

    reg [31:0] compare;

    reg        enable;



    //--------------------------------------------------------------
    // Counter
    //--------------------------------------------------------------

    always @(posedge clk)
    begin

        if(!reset)
        begin

            counter <= 32'h00000000;

        end


        else if(enable)
        begin

            counter <= counter + 1'b1;

        end

    end



    //--------------------------------------------------------------
    // Register writes
    //--------------------------------------------------------------

    always @(posedge clk)
    begin

        if(!reset)
        begin

            compare <= 32'hFFFFFFFF;

            enable  <= 1'b0;

        end


        else if(cs && wr)
        begin


            case(addr[4:2])


                //--------------------------------------------------
                // COMPARE
                //--------------------------------------------------

                3'b001:
                begin

                    if(wmask[0])
                        compare[7:0] <= wdata[7:0];

                    if(wmask[1])
                        compare[15:8] <= wdata[15:8];

                    if(wmask[2])
                        compare[23:16] <= wdata[23:16];

                    if(wmask[3])
                        compare[31:24] <= wdata[31:24];

                end



                //--------------------------------------------------
                // CONTROL
                //--------------------------------------------------

                3'b010:
                begin

                    if(wmask[0])
                        enable <= wdata[0];

                end


                default:
                    ;

            endcase


        end

    end



    //--------------------------------------------------------------
    // Register reads
    //--------------------------------------------------------------

    always @(*)
    begin

        rdata = 32'h00000000;


        if(cs && rd)
        begin


            case(addr[4:2])


                //--------------------------------------------------
                // VALUE
                //--------------------------------------------------

                3'b000:

                    rdata = counter;



                //--------------------------------------------------
                // COMPARE
                //--------------------------------------------------

                3'b001:

                    rdata = compare;



                //--------------------------------------------------
                // CONTROL
                //--------------------------------------------------

                3'b010:

                    rdata =
                    {
                        31'h00000000,
                        enable
                    };


                default:

                    rdata = 32'h00000000;


            endcase


        end

    end



    //--------------------------------------------------------------
    // Future interrupt support
    //--------------------------------------------------------------

    assign irq =
        enable &&
        (counter >= compare);



endmodule
