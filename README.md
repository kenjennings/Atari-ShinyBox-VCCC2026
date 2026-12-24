# Atari-ShinyBox-VCCC2026
Atari 8-bit WILD demo entry for the VCCC 2026 Christmas contest

---

[![SHINYBOX](https://github.com/kenjennings/Atari-ShinyBox-VCCC2026/blob/main/atarishinybox_kenjennings.png)](https://github.com/kenjennings/Atari-ShinyBox-VCCC2026/blob/master/README.md "ShinyBox")

YOUTUBE:   https://youtu.be/wIh5vHft2Lc

Should run on any Atari 8-bit just like any other .XEX file.

Altirra 4.40 used for testing and screen grabs.

| **Description**  |
| ------- |

A colorful text version of the 2026 VCCC target design. 

Zero AI.  Don't people know how to have fun anymore by themselves?  

The title line uses 8 colors.  All the characters in all the lines making up the shiny box are displayed with a color gradient.  The characters for "CHRIST" have a scrolling gradient.  Each line of the text inside the box has six color gradients displayed on the same line.

---

| **Comments** |
| ------- |

Anyone familiar with the Atari knows the Mode 7 color text mode displays four colors per line.  Getting 8 colors in the title and six gradients working per each line of text in the box requires some tricks.

This is an exercise in register bashing.

It sets up a custom screen of Mode 7 text lines using narrow display mode.  The narrow display requires less ANTIC DMA, so there are a few extra cycles for the CPU.  These cycles are then eaten up by 2-line Player/Missile graphics which impersonate text characters -- the "2026" in the title and the left and right side vertical lines of "+" characters.   

Display List interrupts are not used as the work required to maintain the gradients can't lose time to the overhead of the DLI calls.  Each gradient change is 2 lines tall.  One line is where the CPU reads values from page 0 and populates the color registers.   A lot of this happens during the horizontal blank, so change do not occur when the register is being displayed.   Then during the next line the code is determining the colors to use for the next step in the gradient.   WSYNC are used when necessary to get the cycle into sync and to sip scan lines when needed.  

It is not the best/most efficiently optimized code.  It just got the job done, so I stopped messing with it before I did something stupid to disturb the timing.

---
