# ESP-Blink

A blinking LED on an ESP32, written **without any SDK**. No ESP-IDF, no Arduino,
no framework: a hand-written linker script, a hand-written boot stub, and direct
writes to the hardware registers.

The point is not the LED. The point is to understand what a vendor SDK does for
you, by doing it yourself once.

## What is actually hand-written here

Everything in this repository, the C included. There is no SDK, no HAL and no
libc — nothing to call that would do the work for you.

- **The linker script** — memory map read from the ESP32 Technical Reference
  Manual (chapter 3, Table 3.3-2), sections placed in IRAM and DRAM.
- **The boot stub** — `boot.s` sets the stack pointer before the first C call,
  then jumps into the C code. Nothing does this for you: the boot ROM hands over
  with `a1` (the stack pointer) undefined.
- **The C code** — `blink.c` is the whole program: `init_esp` disarms the
  watchdogs and routes GPIO2, `blink` toggles the pin. Every step is a write to
  a register address taken from the manual; there is no `gpio_set_level()` to
  call, only `0x3FF4_4024` and the write-only set and clear registers.
- **The watchdog shutdown** — the boot ROM arms two watchdogs and never disarms
  them. Each has *two* enable bits, which is the part nobody expects.

## Files

| File | Role |
|---|---|
| `boot.s` | Entry point: stack setup, then call into C |
| `blink.c` | Watchdog shutdown, GPIO init, blink loop |
| `linker_script.ld` | Memory layout, entry symbol, stack top symbol |
| `Makefile` | Build, image generation, flash |

## Requirements

- `xtensa-esp32-elf-gcc` (Espressif crosstool-NG, tested with 12.2.0)
- `esptool` 5.x (`pip install esptool`)
- An ESP32 board, and membership of the `dialout` group

Note: the generic `xtensa-esp-elf` toolchain is built **big-endian** and will
silently produce code this chip cannot run. Use `xtensa-esp32-elf`.

## Build and flash

```sh
make            # compile, link, generate the flash image
make flash      # write it to the board
```

## How it boots

1. The chip's boot ROM reads a header at flash offset `0x1000` (magic `0xE9`,
   segment table, entry point, checksum).
2. It copies the segments to their load addresses and jumps to the entry point.
3. `_start` in `boot.s` loads the stack top into `a1`, then calls `init_esp`.
4. `init_esp` disarms the watchdogs, routes GPIO2 and enables its output.
5. `blink` toggles the pin forever.

## Memory used

| Region | Address | Size |
|---|---|---|
| IRAM (code, literals) | `0x4008_0000` | 128 KB |
| DRAM (data, stack) | `0x3FFA_E000` | 200 KB |
| Stack top | `0x3FFE_0000` | — |

## Watchdogs

Both are armed by the boot ROM. Each has a general enable and a separate
"flash boot protection" enable, whose reset value is `1`:

| Controller | Config register | Protection register | Bits to clear |
|---|---|---|---|
| RTC | `0x3FF4_808C` | `0x3FF4_80A4` | 31 and 10 |
| TIMG0 | `0x3FF5_F048` | `0x3FF5_F064` | 31 and 14 |

The unlock key is `0x50D83AA1`; write `0` afterwards to lock again.

## Gotchas worth knowing

- `GPIO_OUT_W1TS` and `GPIO_OUT_W1TC` are **write-only**. Never read-modify-write
  them: the read returns nothing useful.
- The IO_MUX register addresses do **not** follow the GPIO numbering. Read the
  summary table, never compute `base + n * 4`.
- The entry point must be 4-byte aligned, which is why `boot.s` is listed before
  `blink.c` in `SRC`.
- On this board the flash must be written in **DOUT** mode; QIO produced a
  checksum error at boot.
- A delay loop needs a `volatile` counter, otherwise GCC removes it at `-O2`.
- Every output section needs **input patterns** inside its braces. An empty `{}`
  collects nothing, and the matching code silently becomes an orphan section.

## Next

- UART driver, to get a working `printf` and stop debugging blind.
- I2C, then a BME280 sensor.

## License

MIT
