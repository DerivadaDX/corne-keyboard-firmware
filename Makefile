.PHONY: version build

version:
	npx standard-version --skip.commit=true --skip.tag=true

build:
	./build.sh
