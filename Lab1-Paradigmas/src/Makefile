GHC      := ghc
GHCFLAGS := -Wall -O2
TARGET   := main

.PHONY: all run clean

all: $(TARGET)

$(TARGET): Main.hs
	$(GHC) $(GHCFLAGS) $< -o $@ -package ansi-terminal

run: $(TARGET)
	./$(TARGET)

clean:
	rm -f $(TARGET) *.o *.hi
	find . -name "*.o" -delete
	find . -name "*.hi" -delete