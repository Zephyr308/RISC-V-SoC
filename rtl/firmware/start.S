/**********************************************************************
 * start.S
 *
 * Bare-metal RISC-V startup code
 *
 * Executed immediately after CPU reset.
 *
 *********************************************************************/

.section .init
.global _start


_start:


    /*
     * Setup stack pointer
     *
     * Stack grows downward.
     * _stack_top is defined by linker.ld
     */

    la sp, _stack_top



    /*
     * Copy initialized data
     *
     * Source:
     *      _data_load_start
     *
     * Destination:
     *      _data_start
     *
     * End:
     *      _data_end
     */


    la t0, _data_start
    la t1, _data_end
    la t2, _data_load_start


copy_data:


    beq t0, t1, clear_bss


    lw  t3, 0(t2)

    sw  t3, 0(t0)


    addi t0, t0, 4

    addi t2, t2, 4


    j copy_data




    /*
     * Clear BSS
     *
     * C requires global variables
     * without initial values to be zero.
     */


clear_bss:


    la t0, _bss_start

    la t1, _bss_end


zero_loop:


    beq t0, t1, call_main


    sw zero, 0(t0)


    addi t0, t0, 4


    j zero_loop




    /*
     * Enter C program
     */


call_main:


    call main



    /*
     * main() should never return.
     * If it does, stop here.
     */


hang:


    j hang
