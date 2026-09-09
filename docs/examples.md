# Examples

The `examples/` directory is a subordinate Alire crate named
`shaping_examples`.  Examples are public API consumers: they do not import
`Shaping.Internal` or `Shaping.Generated` packages.

Current examples:

* `basic_shaping` constructs UTF-8 text and an empty feature set.
* `color_inspection` validates a tiny SFNT fixture and inspects CPAL palette
  data through `Shaping.Faces`.
* `variation_inspection` validates a tiny SFNT fixture and inspects fvar axis
  records through `Shaping.Faces`.

Build examples with:

```sh
cd examples
alr build
```
