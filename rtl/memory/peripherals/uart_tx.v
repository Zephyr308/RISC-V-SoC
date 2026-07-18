/**********************************************************************
 * uart_tx.v
 *
 * UART transmitter engine.
 *
 * Format:
 *
 *      1 start bit
 *      8 data bits
 *      1 stop bit
 *
 *      LSB first
 *
 *********************************************************************/

`timescale 1ns / 1ps

module uart_tx
#(
    parameter CLOCK_FREQ = 50_000_000,
    parameter BAUD_RATE  = 115200
)
(
    input  wire       clk,
    input  wire       reset,

    //--------------------------------------------------------------
    // Transmit interface
    //--------------------------------------------------------------

    input  wire       start,
    input  wire [7:0] data,

    output reg        busy,

    //--------------------------------------------------------------
    // Serial output
    //--------------------------------------------------------------

    output reg        tx
);


    //--------------------------------------------------------------
    // Baud generator
    //--------------------------------------------------------------

    localparam BAUD_DIV =
        CLOCK_FREQ / BAUD_RATE;


    localparam BAUD_WIDTH =
        $clog2(BAUD_DIV);


    reg [BAUD_WIDTH-1:0] baud_counter;



    //--------------------------------------------------------------
    // UART state machine
    //--------------------------------------------------------------

    localparam IDLE  = 4'd0;
    localparam START = 4'd1;
    localparam DATA0 = 4'd2;
    localparam DATA1 = 4'd3;
    localparam DATA2 = 4'd4;
    localparam DATA3 = 4'd5;
    localparam DATA4 = 4'd6;
    localparam DATA5 = 4'd7;
    localparam DATA6 = 4'd8;
    localparam DATA7 = 4'd9;
    localparam STOP  = 4'd10;


    reg [3:0] state;

    reg [7:0] tx_data;



    //--------------------------------------------------------------
    // Baud tick
    //--------------------------------------------------------------

    wire baud_tick =
        (baud_counter == BAUD_DIV-1);



    //--------------------------------------------------------------
    // UART engine
    //--------------------------------------------------------------

    always @(posedge clk)
    begin

        if(!reset)
        begin
            state        <= IDLE;
            baud_counter <= 0;
            tx           <= 1'b1;
            busy         <= 1'b0;
            tx_data      <= 8'h00;
        end


        else
        begin


            case(state)


                //--------------------------------------------------
                // Idle line is high
                //--------------------------------------------------

                IDLE:
                begin

                    tx <= 1'b1;
                    busy <= 1'b0;
                    baud_counter <= 0;


                    if(start)
                    begin
                        tx_data <= data;
                        busy <= 1'b1;
                        state <= START;
                    end

                end



                //--------------------------------------------------
                // Start bit
                //--------------------------------------------------

                START:
                begin

                    tx <= 1'b0;

                    if(baud_tick)
                    begin
                        baud_counter <= 0;
                        state <= DATA0;
                    end
                    else
                        baud_counter <= baud_counter + 1;

                end



                //--------------------------------------------------
                // Data bits
                //--------------------------------------------------

                DATA0,
                DATA1,
                DATA2,
                DATA3,
                DATA4,
                DATA5,
                DATA6,
                DATA7:
                begin

                    tx <= tx_data[state-DATA0];


                    if(baud_tick)
                    begin

                        baud_counter <= 0;

                        if(state == DATA7)
                            state <= STOP;
                        else
                            state <= state + 1;

                    end
                    else
                        baud_counter <= baud_counter + 1;

                end



                //--------------------------------------------------
                // Stop bit
                //--------------------------------------------------

                STOP:
                begin

                    tx <= 1'b1;


                    if(baud_tick)
                    begin
                        baud_counter <= 0;
                        state <= IDLE;
                    end
                    else
                        baud_counter <= baud_counter + 1;

                end



                default:
                    state <= IDLE;


            endcase

        end

    end


endmodule
