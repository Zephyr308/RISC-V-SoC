/**********************************************************************
 * uart.h
 *
 * Bare-metal UART driver for FemtoRV32 SoC
 *
 *********************************************************************/

#ifndef UART_H
#define UART_H


#include <stdint.h>


/*--------------------------------------------------------------------
 * UART registers
 *------------------------------------------------------------------*/

#define UART_BASE      0x10000100UL


#define UART_TXDATA    (*(volatile uint32_t *)(UART_BASE + 0x00))

#define UART_STATUS    (*(volatile uint32_t *)(UART_BASE + 0x04))


/*--------------------------------------------------------------------
 * Wait until transmitter is ready
 *------------------------------------------------------------------*/

static inline void uart_wait_tx(void)
{
    while((UART_STATUS & 0x1) == 0)
    {

    }
}



/*--------------------------------------------------------------------
 * Send one character
 *------------------------------------------------------------------*/

static inline void uart_putchar(char c)
{

    uart_wait_tx();

    UART_TXDATA = (uint32_t)c;

}



/*--------------------------------------------------------------------
 * Send string
 *------------------------------------------------------------------*/

static inline void uart_puts(const char *s)
{

    while(*s)
    {

        uart_putchar(*s);

        s++;

    }

}



/*--------------------------------------------------------------------
 * Send hexadecimal value
 * Useful for debugging CPU/memory
 *------------------------------------------------------------------*/

static inline void uart_hex(uint32_t value)
{

    const char hex[] = "0123456789ABCDEF";


    uart_putchar('0');
    uart_putchar('x');


    for(int i = 7; i >= 0; i--)
    {

        uart_putchar(
            hex[(value >> (i * 4)) & 0xF]
        );

    }

}



#endif
