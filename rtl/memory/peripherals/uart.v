/**********************************************************************
 * uart.v
 *
 * Memory mapped UART peripheral.
 *
 * Register map:
 *
 *   Offset 0x00
 *       TXDATA
 *
 *       write:
 *           send byte
 *
 *
 *   Offset 0x04
 *       STATUS
 *
 *       bit 0:
 *           TX ready
 *
 *********************************************************************/

`timescale 1ns / 1ps


module uart
#(
    parameter CLOCK_FREQ = 50_000_000,
    parameter BAUD_RATE  = 115200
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
    // UART pin
    //--------------------------------------------------------------

    output wire tx
);



    //--------------------------------------------------------------
    // Internal signals
    //--------------------------------------------------------------

    reg       tx_start;

    reg [7:0] tx_buffer;


    wire tx_busy;



    //--------------------------------------------------------------
    // UART transmitter
    //--------------------------------------------------------------

    uart_tx
    #(
        .CLOCK_FREQ(CLOCK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    )
    tx_engine
    (
        .clk(clk),
        .reset(reset),

        .start(tx_start),
        .data(tx_buffer),

        .busy(tx_busy),

        .tx(tx)

    );



    //--------------------------------------------------------------
    // Register write
    //--------------------------------------------------------------

    always @(posedge clk)
    begin

        if(!reset)
        begin

            tx_start  <= 1'b0;
            tx_buffer <= 8'h00;

        end


        else
        begin

            // default
            tx_start <= 1'b0;


            if(cs && wr)
            begin

                case(addr[3:2])


                    //--------------------------------------------------
                    // TXDATA
                    //--------------------------------------------------

                    2'b00:
                    begin

                        if(wmask[0] && !tx_busy)
                        begin

                            tx_buffer <= wdata[7:0];

                            tx_start <= 1'b1;

                        end

                    end


                    default:
                        ;


                endcase

            end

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

            case(addr[3:2])


                //--------------------------------------------------
                // TXDATA
                //--------------------------------------------------

                2'b00:
                    rdata =
                    {
                        24'h000000,
                        tx_buffer
                    };


                //--------------------------------------------------
                // STATUS
                //
                // bit 0 = ready
                //--------------------------------------------------

                2'b01:
                    rdata =
                    {
                        31'h00000000,
                        !tx_busy
                    };


                default:
                    rdata = 32'h00000000;


            endcase

        end

    end


endmodule
