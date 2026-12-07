/* 
 * DO NOT EDIT! Automatically generated from template file:
 * build-helper/templates/common/_micro-os-plus/tests/platforms/nucleo-h745zi-cm4-cubemx/device-stm32h745zi/linker-scripts/mem-liquid.ld
 *
 * The STM32H745xx memory map, for the Cortex-M4 core: the second 1 MB flash bank
 * and the 288 KB of D2 domain SRAM.
 * The memory sections are defined in the `startup` package.
 */
MEMORY
{
  RAM (xrw)  : ORIGIN = 0x10000000, LENGTH = 288K
  FLASH (rx) : ORIGIN = 0x08100000, LENGTH = 1024K
}
