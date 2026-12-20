# Manual Build Atari Shiny Box VCCC 2026
# 
# Super dumb build just to save time typing.
# 
# There is no actual concept of linkage here. 


all: atarishinybox_kenjennings.xex


SOURCES = atarishinybox_kenjennings.asm


clean:
	rm -f *.lab *.lst *.xex


atarishinybox_kenjennings.xex: $(SOURCES)
	mads atarishinybox_kenjennings.asm -o:atarishinybox_kenjennings.xex -p -t:atarishinybox_kenjennings.lab -l:atarishinybox_kenjennings.lst
