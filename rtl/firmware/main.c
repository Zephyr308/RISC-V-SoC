/**********************************************************************
 * main.c
 *
 * FemtoRV32 SoC test firmware
 *
 * Functions tested:
 *
 *   - UART "Hello world"
 *   - GPIO LED toggle
 *   - SRAM variables
 *   - Timer delay
 *
 *********************************************************************/


#include <stdint.h>

#include "uart.h"
#include "gpio.h"



/*--------------------------------------------------------------------
 * Timer registers
 *------------------------------------------------------------------*/

#define TIMER_BASE      0x10000200UL


#define TIMER_VALUE     (*(volatile uint32_t *)(TIMER_BASE + 0x00))

#define TIMER_COMPARE   (*(volatile uint32_t *)(TIMER_BASE + 0x04))

#define TIMER_CONTROL   (*(volatile uint32_t *)(TIMER_BASE + 0x08))



/*--------------------------------------------------------------------
 * Global variables
 *
 * These test SRAM:
 *
 * .data -> initialized data
 * .bss  -> zero initialized data
 *------------------------------------------------------------------*/


uint32_t counter = 0x12345678;


uint32_t led_state;



/*--------------------------------------------------------------------
 * Timer delay
 *
 * CPU clock independent.
 *
 * Uses hardware timer.
 *------------------------------------------------------------------*/

static void delay(uint32_t cycles)
{

    uint32_t start;


    start = TIMER_VALUE;


    while((TIMER_VALUE - start) < cycles)
    {

    }

}



/*--------------------------------------------------------------------
 * Main program
 *------------------------------------------------------------------*/

int main(void)
{


    //--------------------------------------------------------------
    // Start UART
    //--------------------------------------------------------------

    uart_puts("\n");

    uart_puts("FemtoRV32 SoC boot\n");

    uart_puts("------------------\n");

    uart_puts("Hello, world!\n");



    //--------------------------------------------------------------
    // Print SRAM test value
    //--------------------------------------------------------------

    uart_puts("SRAM test value: ");

    uart_hex(counter);

    uart_puts("\n");



    //--------------------------------------------------------------
    // Configure GPIO
    //--------------------------------------------------------------

    gpio_set_direction(0xff);


    gpio_write(0x00);



    //--------------------------------------------------------------
    // Enable timer
    //--------------------------------------------------------------

    TIMER_CONTROL = 1;



    uart_puts("Starting LED blink\n");



    //--------------------------------------------------------------
    // Main loop
    //--------------------------------------------------------------

    while(1)
    {


        //----------------------------------------------------------
        // Toggle LED
        //----------------------------------------------------------

        led_state ^= 1;


        gpio_write(led_state);



        //----------------------------------------------------------
        // Wait
        //----------------------------------------------------------

        delay(500000);



    }



    return 0;

}
