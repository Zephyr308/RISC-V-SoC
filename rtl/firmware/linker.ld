/**********************************************************************
 * linker.ld
 *
 * Memory layout for FemtoRV32 SoC
 *
 *********************************************************************/


ENTRY(_start)


MEMORY
{

    ROM (rx) :
    ORIGIN = 0x00000000,
    LENGTH = 64K


    RAM (rwx) :
    ORIGIN = 0x00010000,
    LENGTH = 64K

}



SECTIONS
{


    /*
     * Program code and constants
     */

    .text :
    {

        KEEP(*(.init))

        *(.text*)

        *(.rodata*)

    } > ROM



    /*
     * Initialized variables
     */

    .data :
    {

        _data_start = .;

        *(.data*)

        _data_end = .;

    } > RAM AT > ROM



    /*
     * Zero initialized variables
     */

    .bss :
    {

        _bss_start = .;

        *(.bss*)

        *(COMMON)

        _bss_end = .;

    } > RAM



    /*
     * Stack
     *
     * grows downward
     */

    .stack :

    {

        . = ALIGN(16);

        _stack_top = ORIGIN(RAM) + LENGTH(RAM);

    } > RAM



}
