.PHONY: manuscript paper check

manuscript:
	cd ms && latexmk -xelatex -interaction=nonstopmode -halt-on-error streetaqi.tex

paper:
	Rscript --vanilla scripts/01_summarize.R
	Rscript --vanilla scripts/02_figures.R
	Rscript --vanilla scripts/03_tables.R
	$(MAKE) manuscript

check: paper
	Rscript --vanilla scripts/check.R
