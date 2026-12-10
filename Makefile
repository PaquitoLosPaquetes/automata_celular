all:
	ghc -02 main.hs -o prog

clean:
	rm -f *.hi *.o prog
