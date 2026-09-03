# Generated Sources

This directory is reserved for checked-in Ada runtime sources emitted by
Ada-based shaping generation tools.

Normal library builds include this directory but do not invoke generators.
Generated files must be byte-for-byte reproducible from checked source inputs,
project-owned `.shaping` definitions, and pinned source manifests.

The checked-in generated runtime packages currently include:

* `Shaping.Generated`: private generated namespace root;
* `Shaping.Generated.Unicode_Data`: Unicode 17.0.0 shaping and normalization
  property data;
* `Shaping.Generated.Script_Registry`: Unicode script support classifications.
* `Shaping.Generated.OpenType_Head`: OpenType 1.9.1 `head` table codec.
* `Shaping.Generated.OpenType_Fvar`: OpenType 1.9.1 `fvar` table codec.
* `Shaping.Generated.OpenType_Avar`: OpenType 1.9.1 `avar` table codec.
* `Shaping.Generated.OpenType_Mvar`: OpenType 1.9.1 `MVAR` table codec.
* `Shaping.Generated.OpenType_Hvar`: OpenType 1.9.1 `HVAR` table codec.
* `Shaping.Generated.OpenType_Vvar`: OpenType 1.9.1 `VVAR` table codec.
* `Shaping.Generated.OpenType_Gvar`: OpenType 1.9.1 `gvar` table codec.
* `Shaping.Generated.OpenType_CBLC`: OpenType 1.9.1 `CBLC` table codec.
* `Shaping.Generated.OpenType_Sbix`: OpenType 1.9.1 `sbix` table codec.
* `Shaping.Generated.OpenType_CBDT`: OpenType 1.9.1 `CBDT` table codec.

Public packages call these generated packages internally. The generated
namespace is not part of the stable public API.
