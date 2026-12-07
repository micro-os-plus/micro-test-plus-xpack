/* 
 * DO NOT EDIT! Automatically generated from template file:
 * build-helper/templates/common/_micro-os-plus/tests/platforms/nucleo-h745zi-cm7-cubemx/device-stm32h745zi/linker-scripts/mem-liquid.ld
 *
 * The STM32H745xx memory map, for the Cortex-M7 core: the first 1 MB flash bank
 * and the 512 KB AXI SRAM.
 * The memory sections are defined in the `startup` package.
 */
MEMORY
{
  RAM (xrw)  : ORIGIN = 0x24000000, LENGTH = 512K
  FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 1024K
}
