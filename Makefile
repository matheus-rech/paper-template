# paper-template
CONFIG ?= configs/nph_triad.yml
NAME   := $(notdir $(basename $(CONFIG)))

.PHONY: help setup validate paper docx smoke site clean

help:
	@echo "make setup                      Install R dependencies"
	@echo "make validate                   Check every config for missing keys"
	@echo "make paper CONFIG=configs/x.yml Render the analysis to output/x.html"
	@echo "make docx  CONFIG=configs/x.yml Render the analysis to Word"
	@echo "make smoke                      Render every config (portability check)"
	@echo "make site                       Build the coauthor guide locally"
	@echo "make clean                      Remove render artefacts"

setup:
	Rscript R/00_setup_packages.R

validate:
	python3 scripts/validate_configs.py

paper: validate
	quarto render paper_template.qmd -P config:$(CONFIG) --to html
	mv output/paper_template.html output/$(NAME).html
	@echo "-> output/$(NAME).html"

docx: validate
	quarto render paper_template.qmd -P config:$(CONFIG) --to docx
	mv output/paper_template.docx output/$(NAME).docx
	@echo "-> output/$(NAME).docx"

smoke:
	./smoke_test.sh

site:
	quarto render docs
	@echo "-> docs/_site/index.html"

clean:
	rm -rf .quarto output/*.html output/*.docx output/*.rds figures/* docs/_site
