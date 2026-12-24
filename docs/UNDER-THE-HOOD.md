# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `zaxxon.rom` (32,768 bytes, sha1 `d88f33ee40839f87cdce6cc4820e1dd192a01776`):

    make comprueba    # the sha256 of the dump
    make              # the listing, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

The listing, the names and the comments are in Spanish.

## The figures

| | |
|---|---|
| bytes | 32,768 |
| of which, code | 11,331 |
| and data, named | 21,437 |
| unidentified bytes | 0 |
| instructions | 5,327 |
| commented instructions | 2,677 (50.3%) |
| routines and labels | 683 |

## The checks

**434,530 screens** painted from the ROM and compared with the cartridge running: 0 pixels of difference. The eight whole rounds are in there.

The pace is measured on our emulator, not on an MSX.

## The relatives

The sound engine runs in the family. Pieces of it are the same in other Sega games: most of all Champion Boxing, with 468 bytes out of 1,549, and then G.P. World, with 422. The rest of the program resembles none we have looked at.

## The memory

| Zone | What is there |
|---|---|
| 0xE000 | the state of the game |
| 0xE001 | the high score and the points |
| 0xE007 | the round |
| 0xE00B | the ships |
| 0xE00C | the stage |
| 0xE010 | the ship, the shots and the enemies, 16 bytes each |
| 0xE139 | the altitude |
| 0xE140 | where the ground has got to |
| 0xE150 | the ten craters |
| 0xE176 | the fuel |
