/**********************************************************************
 * gpio.h
 *
 * Bare-metal GPIO driver for FemtoRV32 SoC
 *
 *********************************************************************/

#ifndef GPIO_H
#define GPIO_H


#include <stdint.h>



/*--------------------------------------------------------------------
 * GPIO registers
 *------------------------------------------------------------------*/

#define GPIO_BASE      0x10000000UL


#define GPIO_OUT       (*(volatile uint32_t *)(GPIO_BASE + 0x00))

#define GPIO_DIR       (*(volatile uint32_t *)(GPIO_BASE + 0x04))

#define GPIO_IN        (*(volatile uint32_t *)(GPIO_BASE + 0x08))



/*--------------------------------------------------------------------
 * Configure GPIO direction
 *
 * 1 = output
 * 0 = input
 *------------------------------------------------------------------*/

static inline void gpio_set_direction(uint32_t mask)
{
    GPIO_DIR = mask;
}



/*--------------------------------------------------------------------
 * Write GPIO outputs
 *------------------------------------------------------------------*/

static inline void gpio_write(uint32_t value)
{
    GPIO_OUT = value;
}



/*--------------------------------------------------------------------
 * Read GPIO inputs
 *------------------------------------------------------------------*/

static inline uint32_t gpio_read(void)
{
    return GPIO_IN;
}



/*--------------------------------------------------------------------
 * Toggle GPIO output bits
 *------------------------------------------------------------------*/

static inline void gpio_toggle(uint32_t mask)
{
    GPIO_OUT ^= mask;
}



#endif
