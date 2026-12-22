# Changelog

All notable changes to this project will be documented in this file. See [commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version) for commit guidelines.

## [2.6.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.5.0...v2.6.0) (2026-12-22)

### Features

* **keymap:** se agregaron F6 y F7 a la capa Raise y se reordenaron las teclas de función ([3011eed](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/3011eedebfec1982d09511cf0389df4a1edd56ab))
* **keymap:** se reemplazó Tab por un Mod-Tap con AltGr en las cuatro capas ([f0ced74](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/f0ced74ed986a927649e366085d61c35b5511b46))
* **keymap:** se renombraron las capas a Letters, Nav, Sym y Numpad ([80cace6](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/80cace698e57870b6ac590b3871b244a3aa64cc0))

### Code Refactoring

* **diagramas:** se reorganizó el generador y se redactaron las descripciones en estilo impersonal ([089a40a](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/089a40a2381a128fd13bac3d04903faf73f11132))

### Chores

* **licencias:** se agregó la licencia gplv3 y se documentó la descarga del código fuente del firmware ([b6cd3e0](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/b6cd3e077806e2922f0952cc29f96ffe9fd8d393))
* **release:** se automatizó el empaquetado y la publicación de las fuentes correspondientes al firmware ([cbad534](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/cbad534360c8d12a6cab5c2e1c8d9a536f8c3db1))
* **release:** se incorporó la validación de cambios de firmware al versionado y se configuraron las secciones del changelog ([a65a823](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/a65a8238e2c53ff994343a2fcf6300b4983b2a95))
* **tooling:** se migró la compilación del firmware a una imagen de docker ([6745770](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/674577019f143f59c5afca9ebf65b9ab32fa9fb7))

## [2.5.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.4.0...v2.5.0) (2026-12-01)

### Features

* **keymap:** asignación de nuevas teclas en capa 1 ([d8bc459](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/d8bc4591ed7ff4f45ce2ae7b4f60d1d16e596a95))
* **keymap:** asignación de tecla nueva en capa 1 ([31d17ff](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/31d17ff4c4868e547ea474e5f30b4d55cd42c49f))
* **keymap:** remoción de teclas para control de luz en capa 3 ([e383dbd](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/e383dbd88f7d4539141b24c4aed8b9cccf8b3019))
* **tooling:** se agregó la publicación de firmware con make release ([78ba63f](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/78ba63f31a81073570e8f0846b0f4a560d8fcd41))

## [2.4.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.3.0...v2.4.0) (2026-03-08)


### Features

* **keymap:** actualización de layout del teclado numérico ([b5863e6](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/b5863e6929f6b86c99be6de1ee83d79022e1503c))
* **keymap:** asignación de nuevas teclas en capa 1 y 2. ([1a48ff2](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/1a48ff20eb6c21c336308f0eba96ccb37889e59e))
* **keymap:** reemplazo de KC_RALT por KC_ESC ([75f1924](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/75f1924923ba1821f9c45166b5d523ccc57bfb64))


### Bug Fixes

* **build:** se corrige ruta de VIAL_QMK_DIR ([dd216b9](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/dd216b99eaf925cc081131a7be219625c705f4c4))

## [2.3.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.2.0...v2.3.0) (2026-01-04)


### Features

* **keymap:** actualización de layout y mejora en definición de combinaciones quantum ([8d8896a](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/8d8896ac0ef9bb17e0d76b9d0000d1ae9377669e))
* **oled-secundario:** cambio de logo del fabricante por uno mío ([8ef685d](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/8ef685d8c83f6bdb10e0a1f7ce8af6c227c436e9))

## [2.2.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.1.0...v2.2.0) (2025-12-12)


### Features

* **keymaps:** actualización de layout ([5ea035a](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/5ea035aa2000521287e185dae7f0f2ce7a4ba18e))

## [2.1.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v2.0.0...v2.1.0) (2025-12-11)


### Features

* **keymap:** reubicación de KC_LCTL, KC_LSFT y QK_BOOT ([ea92734](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/ea927349643f148b0555f3451674f8bb6a2f8838))

## [2.0.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v1.0.0...v2.0.0) (2025-12-05)


### ⚠ BREAKING CHANGES

* **crkbd:** migración de via a vial ([ecdfae5](hhttps://github.com/DerivadaDX/corne-keyboard-firmware/commit/ecdfae5b649207459c8ca1c4e548dad8b53bfca5))

## [1.0.0](https://github.com/DerivadaDX/corne-keyboard-firmware/compare/v0.0.0...v1.0.0) (2025-12-05)


Primera versión del firmware, con la que vino el teclado. Tiene instalado Via. ([ca51510](https://github.com/DerivadaDX/corne-keyboard-firmware/commit/ca5151002903067f87066e5a2079284b2de172af))