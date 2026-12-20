LATEXMK ?= latexmk
LATEXMK_FLAGS ?= -bibtex-

SOURCE := report.tex
BUILD_DIR := build
DIST_DIR := dist
PDF := $(DIST_DIR)/report.pdf
CONTENT_TEX := $(wildcard content/*.tex content/*/*.tex content/*/*/*.tex)
FIGURES := $(wildcard figures/*.* figures/*/*.* figures/*/*/*.*)
CODE_FILES := $(wildcard code/* code/*/*)

ifeq ($(OS),Windows_NT)
SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -NonInteractive -Command
MKDIRS = New-Item -ItemType Directory -Force -Path '$(BUILD_DIR)','$(DIST_DIR)' | Out-Null
COPY_PDF = Copy-Item -LiteralPath '$(BUILD_DIR)/report.pdf' -Destination '$(PDF)' -Force
REMOVE_BUILD = if (Test-Path -LiteralPath '$(BUILD_DIR)') { Remove-Item -LiteralPath '$(BUILD_DIR)' -Recurse -Force }
REMOVE_DIST = if (Test-Path -LiteralPath '$(DIST_DIR)') { Remove-Item -LiteralPath '$(DIST_DIR)' -Recurse -Force }
else
MKDIRS = mkdir -p $(BUILD_DIR) $(DIST_DIR)
COPY_PDF = cp $(BUILD_DIR)/report.pdf $(PDF)
REMOVE_BUILD = rm -rf $(BUILD_DIR)
REMOVE_DIST = rm -rf $(DIST_DIR)
endif

.PHONY: all pdf clean distclean
all: pdf
pdf: $(PDF)

$(PDF): $(SOURCE) lab1report.cls references.bib $(CONTENT_TEX) $(FIGURES) $(CODE_FILES)
	$(MKDIRS)
	$(LATEXMK) $(LATEXMK_FLAGS) -xelatex -interaction=nonstopmode -halt-on-error -outdir=$(BUILD_DIR) $(SOURCE)
	$(COPY_PDF)

clean:
	$(REMOVE_BUILD)

distclean: clean
	$(REMOVE_DIST)
