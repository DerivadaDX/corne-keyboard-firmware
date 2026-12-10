.PHONY: image version build release

VIAL_QMK_REF ?= dd43959ae5c08d8a28d38a1acf7b04e86b14a344
IMAGE ?= corne-firmware-builder:$(shell printf '%.12s' '$(VIAL_QMK_REF)')

image:
	docker build --build-arg VIAL_QMK_REF=$(VIAL_QMK_REF) -t $(IMAGE) .

build:
	@docker image inspect $(IMAGE) >/dev/null 2>&1 || $(MAKE) image
	IMAGE=$(IMAGE) ./build.sh

version:
	npx commit-and-tag-version --skip.commit=true --skip.tag=true

release:
	bash tools/release.sh
