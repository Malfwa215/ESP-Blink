/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   blink.c                                            :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: me <me@student.42.fr>                      +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/12/18 02:27:22 by me                #+#    #+#             */
/*   Updated: 2026/12/18 03:14:16 by me               ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include <stdint.h>

/*
** Unlocks the watchdog protection register, clears bit b in the configuration
** register, then locks it back.
**   ptr  : configuration register address (WDTCONFIG0)
**   lock : protection register address (WDTWPROTECT)
**   b    : bit number to clear
*/
static void    cut_watchdog(uint32_t ptr, uint32_t lock, uint32_t b)
{
    *(volatile uint32_t *)lock = 0x50d83aa1;
    *(volatile uint32_t *)ptr = *(volatile uint32_t *)ptr & ~(1u << b);
    *(volatile uint32_t *)lock = 0;
}

void	init_esp(void)
{
    /* RTC: armed by the boot ROM, two separate enables */
    cut_watchdog(0x3ff4808c, 0x3ff480a4, 31);    /* RTC_CNTL_WDT_EN      */
    cut_watchdog(0x3ff4808c, 0x3ff480a4, 10);    /* FLASHBOOT_MOD_EN     */
    /* TIMG0: same layout, other base address */
    cut_watchdog(0x3ff5f048, 0x3ff5f064, 31);    /* TIMGn_WDT_EN         */
    cut_watchdog(0x3ff5f048, 0x3ff5f064, 14);    /* FLASHBOOT_MOD_EN     */

    /* GPIO2 IO_MUX: GPIO function (MCU_SEL=2), 20 mA drive (DRV=2) */
    *(volatile uint32_t *)0x3ff49040 = (2u << 12) | (2u << 10);
    /* GPIO2 as an output */
    *(volatile uint32_t *)0x3ff44024 = 1u << 2;
}

static void	delay(volatile uint32_t delta)
{
	while (delta)
		delta--;
}

void blink(void)
{
	while (1)
	{
		/* output high: blue LED on (the board is active-high) */
		*(volatile uint32_t *)0x3ff44008 = 1u << 2;
		delay(500000);
		
		*(volatile uint32_t *)0x3ff4400c = 1u << 2;
		delay(500000);
	}
}
