## 0.0.9

 - **REFACTOR**: Cleanup json writer ([#60](https://github.com/luanpotter/charcoal/issues/60)). ([6a1c0d7b](https://github.com/luanpotter/charcoal/commit/6a1c0d7b9994c0d7c86f7b4244746d3d9b224384))
 - **FEAT**: Add immutable collections ([#61](https://github.com/luanpotter/charcoal/issues/61)). ([3288109a](https://github.com/luanpotter/charcoal/commit/3288109add82209d4e40400c9b62faa0f1d63359))

## 0.0.8

 - **FEAT**: Include a Decorder object ([#57](https://github.com/luanpotter/charcoal/issues/57)). ([42573dc7](https://github.com/luanpotter/charcoal/commit/42573dc709f246d0eb29cfe24110ada687e38208))
 - **FEAT**: Standardize charcoal roots ([#55](https://github.com/luanpotter/charcoal/issues/55)). ([6d286532](https://github.com/luanpotter/charcoal/commit/6d286532e09e945d5c5574aa869f2f7ceee2733c))
 - **FEAT**: Generated mixins implement CharcoalEncodable ([#54](https://github.com/luanpotter/charcoal/issues/54)). ([b2529222](https://github.com/luanpotter/charcoal/commit/b252922296ef5de103814d53b6e7934c102d0fa6))

## 0.0.7

 - **PERF**: Speed equals implementation up ([#48](https://github.com/luanpotter/charcoal/issues/48)). ([00c962e9](https://github.com/luanpotter/charcoal/commit/00c962e989a80b710a673fb5581b319a3f9b9549))

## 0.0.6

 - **PERF**: Perform small micro-optimizations; update benchmarks ([#46](https://github.com/luanpotter/charcoal/issues/46)). ([c6f4b18a](https://github.com/luanpotter/charcoal/commit/c6f4b18a7a03026c6355aaa1396d451ba141e9bb))
 - **FIX**: All classes must be final or sealed ([#39](https://github.com/luanpotter/charcoal/issues/39)). ([c4e54f00](https://github.com/luanpotter/charcoal/commit/c4e54f00593a183496eff0b2e1401487eb6b2819))
 - **FIX**: Fix copy getter to better handle nulls ([#37](https://github.com/luanpotter/charcoal/issues/37)). ([1b35ae11](https://github.com/luanpotter/charcoal/commit/1b35ae11c3f07977c06771fd361677acae3c4176))
 - **FIX**: Fixes and cleanups ([#34](https://github.com/luanpotter/charcoal/issues/34)). ([349f27b4](https://github.com/luanpotter/charcoal/commit/349f27b47cc1158cedb5dc0e9ead0cf1f964330c))
 - **FEAT**: Support adapted-to-String map keys ([#44](https://github.com/luanpotter/charcoal/issues/44)). ([43f12184](https://github.com/luanpotter/charcoal/commit/43f1218434ed9a78f4defc69366900e9fbe8b396))
 - **FEAT**: Support empty fields and classes ([#43](https://github.com/luanpotter/charcoal/issues/43)). ([b5939a65](https://github.com/luanpotter/charcoal/commit/b5939a65ca8c0ec5678f28f8128db5a060e8e122))
 - **FEAT**: Disambiguate fields and ctor params ([#42](https://github.com/luanpotter/charcoal/issues/42)). ([eb393e01](https://github.com/luanpotter/charcoal/commit/eb393e014c32d3a863983622354704280c247751))
 - **FEAT**: Support generics ([#41](https://github.com/luanpotter/charcoal/issues/41)). ([a4012674](https://github.com/luanpotter/charcoal/commit/a4012674c596a18f22d7b9c575caf1c29016f996))
 - **FEAT**: Allow hand-written copys to preclude generation ([#40](https://github.com/luanpotter/charcoal/issues/40)). ([b1713459](https://github.com/luanpotter/charcoal/commit/b1713459ccedb05830cc74ac74568af8cd364e96))
 - **FEAT**: Support sealed chains ([#38](https://github.com/luanpotter/charcoal/issues/38)). ([875532ff](https://github.com/luanpotter/charcoal/commit/875532ffb6f8c95ae5301ed73ef61853c75b98f6))
 - **FEAT**: Add copy and copyWith ([#36](https://github.com/luanpotter/charcoal/issues/36)). ([5972b164](https://github.com/luanpotter/charcoal/commit/5972b16481a94dd9d276908c07c90e1f33d47808))
 - **FEAT**: Generate equals, hash code and toString ([#35](https://github.com/luanpotter/charcoal/issues/35)). ([83fea52a](https://github.com/luanpotter/charcoal/commit/83fea52acbfa4224e34d86982c55ab8e9c88e6e2))

## 0.0.5

 - **PERF**: Hand-roll ultra-fast json decode ([#21](https://github.com/luanpotter/charcoal/issues/21)). ([6675ed4b](https://github.com/luanpotter/charcoal/commit/6675ed4bb11e36f8f126d6e762573501ca6ab49d))
 - **FEAT**: Ameliorate adapters and codecs ([#27](https://github.com/luanpotter/charcoal/issues/27)). ([ca7398cd](https://github.com/luanpotter/charcoal/commit/ca7398cdec4feea41c1015ebc4036e2ad08c649f))
 - **FEAT**: Add custom adapters ([#26](https://github.com/luanpotter/charcoal/issues/26)). ([83015240](https://github.com/luanpotter/charcoal/commit/830152401f9874d0947c6bc0b79d33b3f47eb6cd))
 - **FEAT**: Support any sources of default param values ([#25](https://github.com/luanpotter/charcoal/issues/25)). ([9d767f6d](https://github.com/luanpotter/charcoal/commit/9d767f6df8b9f478e46d4891a71aa6daf32f7925))
 - **FEAT**: Allow different omission options ([#24](https://github.com/luanpotter/charcoal/issues/24)). ([8fd7c449](https://github.com/luanpotter/charcoal/commit/8fd7c44918ae0b634362313320883384c8207c54))
 - **FEAT**: Support extension types ([#22](https://github.com/luanpotter/charcoal/issues/22)). ([1a252c66](https://github.com/luanpotter/charcoal/commit/1a252c66805be4f48a1b6ac22850c1e396bbc671))
 - **FEAT**: Support collections ([#18](https://github.com/luanpotter/charcoal/issues/18)). ([267b9ca1](https://github.com/luanpotter/charcoal/commit/267b9ca1ea58573ec7f859d0c0e22d9cf4e032e2))

## 0.0.4

 - **FEAT**: Support nested classes ([#15](https://github.com/luanpotter/charcoal/issues/15)). ([15ad8c9d](https://github.com/luanpotter/charcoal/commit/15ad8c9df1800082d76e57b5572d658f0f3a907f))

## 0.0.3

 - **FEAT**: Support enum fields ([#12](https://github.com/luanpotter/charcoal/issues/12)). ([10a6a7cd](https://github.com/luanpotter/charcoal/commit/10a6a7cd7834603f1915f17699dbe9075e391aa5))

## 0.0.2

 - **FEAT**: Generate JSON-related methods ([#7](https://github.com/luanpotter/charcoal/issues/7)). ([c685e534](https://github.com/luanpotter/charcoal/commit/c685e534a21336b89529938f418017a1e5258990))
 - **FEAT**: Generate base mixin for annotated classes ([#6](https://github.com/luanpotter/charcoal/issues/6)). ([4b622a0e](https://github.com/luanpotter/charcoal/commit/4b622a0e3ed273f7d33d7ba19917651ecd554b0b))
 - **DOCS**: Document libraries and code ([#9](https://github.com/luanpotter/charcoal/issues/9)). ([f9197be9](https://github.com/luanpotter/charcoal/commit/f9197be9d9b99d2d9c959e4ca80b837737183f82))

## 0.0.1

 - **FEAT**: Generate a mixin for each annotated class ([#3](https://github.com/luanpotter/charcoal/issues/3)). ([0ca2a75d](https://github.com/luanpotter/charcoal/commit/0ca2a75d3644df19cd6ba92d98893b76ede73f20))

