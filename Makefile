GHC = ghc
TARGET = prog

all:
	$(GHC) main.hs -o $(TARGET)

clean:
	rm -f *.o *.hi $(TARGET)