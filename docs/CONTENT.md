# Content

What the encyclopedia holds, where it comes from, under what license, and how
it is grouped into editions. Content files are **never** committed; Phase 3
scripts download them into `ZIM_DIR` / `DATA_DIR`.

Sizes are rough (early-2026 figures, rounded) and change with every release.
Always check the listing at <https://download.kiwix.org/zim/> before a
download and update this table when real numbers differ a lot.

## Sources

### Kiwix ZIM files (served by kiwix-serve)

Kiwix "flavours": **maxi** = full articles with images, **nopic** = full text
without images, **mini** = intro + infobox only.

| Source | ZIM name pattern | Approx. size | License |
|---|---|---|---|
| Wikipedia (English), maxi | `wikipedia_en_all_maxi_YYYY-MM` | ~110 GB | CC BY-SA 4.0 (text also GFDL); images vary per file |
| Wikipedia (English), nopic | `wikipedia_en_all_nopic_YYYY-MM` | ~50 GB | CC BY-SA 4.0 |
| Wikipedia (English), mini | `wikipedia_en_all_mini_YYYY-MM` | ~12 GB | CC BY-SA 4.0 |
| Wikipedia top-100 test set | `wikipedia_en_100_mini_YYYY-MM` | a few MB | CC BY-SA 4.0 |
| Ray Charles test file | `wikipedia_en_ray_charles_maxi_YYYY-MM` | a few MB | CC BY-SA 4.0 |
| Simple English Wikipedia | `wikipedia_en_simple_all_maxi` / `_nopic` | ~3 GB / ~1 GB | CC BY-SA 4.0 |
| Wikipedia for Schools | `wikipedia_en_for-schools_YYYY-MM` | ~4 GB | CC BY-SA (curated by SOS Children's Villages) |
| Wiktionary (English) | `wiktionary_en_all_maxi` / `_nopic` | ~8 GB / ~6 GB | CC BY-SA 4.0 |
| Wikibooks (English) | `wikibooks_en_all_maxi` / `_nopic` | ~5 GB / ~1.5 GB | CC BY-SA 4.0 |
| Wikisource / Wikiversity / Wikivoyage | `wikisource_en_all_*` etc. | 1–15 GB each | CC BY-SA 4.0 (Wikisource texts often public domain) |
| LibreTexts (per library: bio, chem, math, phys, …) | `libretexts.org_en_<subject>_YYYY-MM` | ~1–5 GB each, ~20 GB all | Mostly **CC BY-NC-SA**; varies per page |
| Project Gutenberg (English) | `gutenberg_en_all_YYYY-MM` | ~70 GB (subsets available) | Public domain in the US; Gutenberg trademark terms apply |

### Non-ZIM sources

| Source | Delivered as | Approx. size | License |
|---|---|---|---|
| OpenStax textbooks | PDF / web HTML per title (or converted to ZIM — Decide) | ~5–15 GB all titles as PDF | Mostly CC BY 4.0; some titles CC BY-NC-SA |
| Kolibri (Learning Equality) | Kolibri server + channels (Khan Academy, CK-12, PhET, …) | App ~1 GB; channels from 100 MB to 100s of GB (video) | Kolibri: MIT. Channels: per channel (e.g. Khan Academy CC BY-NC-SA, CK-12 CC BY-NC, PhET CC BY) |

## Editions

Editions are cumulative: each includes the one above it (except Dev set).

| Edition | Purpose | Contents | Approx. disk |
|---|---|---|---|
| **Dev set** | Build and test the stack quickly | `wikipedia_en_100_mini` + `wikipedia_en_ray_charles_maxi` | < 50 MB |
| **K-12** | Children and secondary school | Wikipedia for Schools, Simple English Wikipedia (maxi), Wiktionary (nopic), selected OpenStax high-school/AP titles, Kolibri with Khan Academy (EN) + PhET channels | ~20–60 GB (mostly Kolibri video) |
| **Undergraduate** | University-level study | K-12 + English Wikipedia nopic, Wikibooks, Wikisource, LibreTexts (all libraries), full OpenStax catalog, Gutenberg subset | ~120–180 GB |
| **Full** | Everything | Undergraduate + English Wikipedia maxi (replaces nopic), Wiktionary maxi, Wikivoyage, full Gutenberg, extra Kolibri channels / languages | ~300–500 GB |

## License notes

- Wikimedia content requires **attribution and share-alike**: article view
  and exported documents must show the source article and license.
- Several sources are **non-commercial** (LibreTexts, Khan Academy, CK-12).
  Fine for personal / household use; they must be marked in manifests so an
  edition without NC content can be built if ever needed.
- Record each item's license in the Phase 3 manifest; generate a
  `LICENSES-CONTENT` listing from the manifests.
