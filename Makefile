.PHONY: version build

build:
	./build.sh

version:
	npx commit-and-tag-version --skip.commit=true --skip.tag=true
