all:
	ghc -O2 main.hs -o prog

clean:
	rm -f *.hi *.o prog
