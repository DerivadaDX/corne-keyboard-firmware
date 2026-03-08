.PHONY: version build

build:
	./build.sh

version:
	npx standard-version --skip.commit=true --skip.tag=true
