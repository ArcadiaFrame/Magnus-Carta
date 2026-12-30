# Content

What the library holds, grouped into **packs** (topics) and **tiers** (depth),
NOMAD-style. Content files are **never** committed; Phase 3 scripts install
them from manifests and record each item in the catalog.

**Rule: only openly licensed or public-domain content.** No shadow libraries
or scraped copyrighted material, however useful.

## Sources of the numbers

- Sizes marked **N** come from Project NOMAD's curated catalog
  (`collections/*.json` in Crosstalk-Solutions/project-nomad, Apache-2.0,
  spec versions Mar–Aug 2026). They are real file sizes for the releases
  listed there.
- Sizes marked **~** are rough estimates; replace them when measured.
- ZIM names omit the `_YYYY-MM` date suffix. Always check
  <https://download.kiwix.org/zim/> before downloading; names and sizes change
  with each release.

## Tiers

| Tier | Meaning |
|---|---|
| **Essential** | Small, high-value core: what you'd want on a laptop |
| **Standard** | The everyday working library |
| **Comprehensive** | Everything worth keeping in that pack |

Tiers are cumulative within a pack: Standard includes Essential.

## Packs

### Dev set (testing only)

| ZIM | Size | License |
|---|---|---|
| `wikipedia_en_100_mini` | a few MB (N: ships in NOMAD's repo) | CC BY-SA 4.0 |
| `wikipedia_en_ray_charles_maxi` | a few MB ~ (verify name) | CC BY-SA 4.0 |

### Core — general reference

| Tier | Contents | Size |
|---|---|---|
| Essential | `wikipedia_en_top_mini` (top ~100k articles, intro + infobox) | 0.3 GB N |
| Standard | `wikipedia_en_all_nopic` (all articles, no images); Wiktionary nopic | 52.7 GB N + ~6 GB |
| Comprehensive | `wikipedia_en_all_maxi` (all articles with images, replaces nopic); Wiktionary maxi; Wikiquote; Wikivoyage | 124 GB N + ~12 GB |

Alternatives for younger readers: Simple English Wikipedia (~3 GB maxi),
Wikipedia for Schools (~4 GB). License: CC BY-SA 4.0 (Wikimedia).

### Learning — textbooks and courses

| Tier | Contents | Size |
|---|---|---|
| Essential | `wikibooks_en_all_nopic` | 3.4 GB N |
| Standard | + `wikiversity_en_all_maxi` | under +7.8 GB N (NOMAD's figure includes LibreTexts) |
| Comprehensive | `wikibooks_en_all_maxi` (replaces nopic); OpenStax catalog (CC BY titles only) | under +11.4 GB N + OpenStax ~5–15 GB |

Licenses: Wikibooks/Wikiversity CC BY-SA. OpenStax mostly CC BY 4.0; its few
CC BY-NC-SA titles are skipped. LibreTexts (mostly CC BY-NC-SA) is left out
under the fully-open rule below.
OpenStax isn't on Kiwix: Phase 3 converts its PDFs with Docling and packs them into a ZIM (or keeps PDFs only). These are
also the inputs for the course builder (Phase 4).

### Practical — back to basics, DIY and skills

Text-and-picture know-how for doing things yourself: repair, building,
growing and cooking food, basic health, and low-tech living. Based on NOMAD's
categories, minus its video collections (see "No bulk video" below). Each
column is one tier.

| Area | Essential | Standard | Comprehensive |
|---|---|---|---|
| Repair & DIY | Woodworking, Mechanics Stack Exchange — 0.4 GB N | + DIY Stack Exchange — +1.9 GB N | + iFixit repair guides — +3.3 GB N |
| Skills & how-to | Wikibooks how-to shelves (in Learning) | + Appropedia (appropriate technology, CC BY-SA) — size TBD | + more Wikibooks/Wikiversity how-to and trade courses (in Learning) |
| Food & growing | Two cookbook sites — 0.05 GB N | + Gardening, Cooking Stack Exchange — +1.2 GB N | + Gutenberg agriculture class (LCC S: farming, gardening, animal husbandry) — +4.3 GB N |
| Basics & low-tech | Water, food preparation, knots guides — 0.15 GB N | + ready.gov (US disaster planning), Outdoors and Ham Radio Stack Exchange — +2.6 GB N | + post-disaster guide, Hundred Rabbits (low-tech living), CD3WD appropriate-technology library — +1.4 GB N |
| Health | CDC travel health, NHS medicines, field-medicine guides — 0.3 GB N | + MedlinePlus, openFDA drug labels — +3.4 GB N | + `wikipedia_en_medicine_maxi`, LibrePathology (license to check) — +2.9 GB N |

Appropedia isn't in NOMAD's catalog: confirm its Kiwix name and size in
Phase 3. wikiHow is left out (non-commercial license). **Health content is reference, not medical advice;** the
Ask preset must say so when answering health questions. Licenses vary per
source (government works, CC BY-SA for Stack Exchange, various for guides):
recorded per item in the manifest.

### Technical — computing and electronics

| Tier | Contents | Size |
|---|---|---|
| Essential | freeCodeCamp; DevDocs for Python, JavaScript, HTML, CSS | 0.02 GB N |
| Standard | + Arduino, Raspberry Pi Stack Exchange; DevDocs for Node, React, Git | +0.5 GB N |
| Comprehensive | + Electronics, Robotics Stack Exchange; DevDocs for Docker, Bash | +4.3 GB N |

### Books — literature and primary sources

| Tier | Contents | Size |
|---|---|---|
| Essential | Wikisource (English) nopic | ~2 GB |
| Standard | Project Gutenberg subsets by Library of Congress class (as NOMAD does) | ~1–4 GB per class N |
| Comprehensive | `gutenberg_en_all`; Wikisource maxi | ~70 GB + ~10 GB |

Gutenberg texts are public domain in the US; Project Gutenberg's trademark
terms apply to their packaging. Wikisource: CC BY-SA / public domain.

### No bulk video

The library is text and pictures. We don't host video collections: no TED
(6–18 GB each), no YouTube channel archives such as NOMAD's prepper series
(~9.5 GB N) or Learning Self-Reliance (~3.8 GB N, appears to be a video
channel). Images inside ZIMs (Wikipedia maxi, iFixit) are kept. Audiobooks
(LibriVox) aren't planned either; revisit only if wanted.

### Maps (Phase 5)

| Coverage | Size | License |
|---|---|---|
| US regional PMTiles (9 regions, from NOMAD's maps repo) | 19.7 GB total N | OpenStreetMap data, ODbL; attribution required |
| World, low zoom | ~1 GB ~ | ODbL |

### Learning platform (Phase 5 decision)

Kolibri (MIT) with channels such as PhET (CC BY); Khan Academy (CC BY-NC-SA)
and CK-12 (CC BY-NC) are excluded by the fully-open rule. App ~1 GB; channels range from 100 MB to
hundreds of GB, mostly video. Given the no-bulk-video rule, only text or
interactive channels (e.g. PhET simulations) would fit, if Kolibri is added at all.

## Example installs

| Profile | Packs × tiers | Approx. disk |
|---|---|---|
| Lifeboat (portable) | Core Essential + Practical Essential + Technical Essential + one map region | ~5–10 GB |
| Home default (**chosen**) | Core Comprehensive, Learning Standard, Practical Standard, Technical Standard, Books Standard; English; no NC items | ~155–165 GB |
| Everything | All packs Comprehensive + US maps | ~290 GB + Appropedia |

## License handling

- Every manifest item records its license and an NC (non-commercial) flag.
- Wikimedia content requires **attribution and share-alike**: the article view
  and exported documents show the source and license.
- **Fully open only (owner's call):** no non-commercial (NC) or no-derivatives
  content, so LibreTexts, wikiHow, Khan Academy, CK-12 and OpenStax's NC titles
  are out. The manifest's NC flag makes the fetch script refuse such items.
- **English only** for now.
- `LICENSES-CONTENT.md` is generated from the catalog in Phase 3.
- Pack lists seeded from NOMAD's catalog are credited to Project NOMAD
  (Apache-2.0); NOMAD's name and logo are not used.
