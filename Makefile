.PHONY: image version build source release diagrams lint

VIAL_QMK_REF ?= dd43959ae5c08d8a28d38a1acf7b04e86b14a344
IMAGE ?= corne-firmware-builder:$(shell printf '%.12s' '$(VIAL_QMK_REF)')
SHELLCHECK_IMAGE := koalaman/shellcheck:v0.10.0@sha256:2097951f02e735b613f4a34de20c40f937a6c8f18ecb170612c88c34517221fb
export IMAGE VIAL_QMK_REF TAG

image:
	docker build --build-arg VIAL_QMK_REF=$(VIAL_QMK_REF) -t $(IMAGE) .

build source:
	@docker image inspect $(IMAGE) >/dev/null 2>&1 || $(MAKE) image
	@bash tools/build.sh $@

version:
	bash tools/version.sh

release:
	bash tools/release.sh

diagrams:
	python3 tools/generate-keymap-diagrams.py

lint:
	docker run --rm --network none -v "$(CURDIR)/tools:/mnt/tools:ro" -w /mnt $(SHELLCHECK_IMAGE) tools/*.sh
