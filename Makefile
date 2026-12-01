.PHONY: version build release

build:
	./build.sh

version:
	npx commit-and-tag-version --skip.commit=true --skip.tag=true

release:
	bash tools/release.sh
