.PHONY: image version build source release diagrams

VIAL_QMK_REF ?= dd43959ae5c08d8a28d38a1acf7b04e86b14a344
IMAGE ?= corne-firmware-builder:$(shell printf '%.12s' '$(VIAL_QMK_REF)')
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
