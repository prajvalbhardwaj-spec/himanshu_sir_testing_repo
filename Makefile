# Makefile for common tasks.
.PHONY: run seed lint

run:
	bash ./start.sh

seed:
	python3 seed.py
