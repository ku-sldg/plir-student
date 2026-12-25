# Student build: generate a Rocq makefile from _CoqProject, then use it.
COQMK := Makefile.coq

all: $(COQMK)
	$(MAKE) -f $(COQMK)

$(COQMK): _CoqProject
	rocq makefile -f _CoqProject -o $(COQMK)

# Build the HTML site into ./site (needs the .glob files from `make`).
docs: all
	./scripts/build-docs.sh

clean:
	@if [ -f $(COQMK) ]; then $(MAKE) -f $(COQMK) cleanall; fi
	rm -f $(COQMK) $(COQMK).conf

%: $(COQMK)
	$(MAKE) -f $(COQMK) $@

.PHONY: all docs clean
