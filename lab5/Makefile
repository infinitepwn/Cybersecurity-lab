LATEXMK ?= latexmk
LATEXMK_FLAGS ?= -bibtex-

SOURCE := report.tex
BUILD_DIR := build
DIST_DIR := dist
PDF := $(DIST_DIR)/report.pdf
CONTENT_TEX := $(wildcard content/*.tex content/*/*.tex content/*/*/*.tex)
FIGURES := $(wildcard figures/*.* figures/*/*.* figures/*/*/*.*)
CODE_FILES := $(wildcard code/*)

.PHONY: all pdf clean distclean
all: pdf
pdf: $(PDF)

$(PDF): $(SOURCE) lab1report.cls references.bib $(CONTENT_TEX) $(FIGURES) $(CODE_FILES)
	mkdir -p $(BUILD_DIR) $(DIST_DIR)
	$(LATEXMK) $(LATEXMK_FLAGS) -xelatex -interaction=nonstopmode -halt-on-error \
		-outdir=$(BUILD_DIR) $(SOURCE)
	cp $(BUILD_DIR)/report.pdf $(PDF)

clean:
	rm -rf $(BUILD_DIR)

distclean: clean
	rm -rf $(DIST_DIR)
