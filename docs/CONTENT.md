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
| Standard | + `wikiversity_en_all_maxi`; LibreTexts math, physics, chemistry, biology | + 7.8 GB N |
| Comprehensive | `wikibooks_en_all_maxi` (replaces nopic); LibreTexts humanities, geology, engineering, business; OpenStax catalog | + 11.4 GB N + OpenStax ~5–15 GB |

Licenses: Wikibooks/Wikiversity CC BY-SA. LibreTexts mostly **CC BY-NC-SA**
(varies per page). OpenStax mostly CC BY 4.0, a few titles CC BY-NC-SA.
OpenStax isn't on Kiwix: Phase 3 decides PDF vs. converting to ZIM. These are
also the inputs for the course builder (Phase 4).

### Practical — medicine, preparedness, repair, food

From NOMAD's categories; each column is one tier.

| Area | Essential | Standard | Comprehensive |
|---|---|---|---|
| Medicine | CDC travel health, NHS medicines, medicine & military-medicine guides — 0.3 GB N | + MedlinePlus, openFDA drug labels — +3.4 GB N | + `wikipedia_en_medicine_maxi`, LibreTexts medicine, LibrePathology — +2.9 GB N |
| Preparedness | Water, food prep, knots guides — 0.15 GB N | + ready.gov (US disaster planning), Outdoors and Ham Radio Stack Exchange — +2.6 GB N | + post-disaster guide, Hundred Rabbits (low-tech living), CD3WD appropriate-technology library, Gutenberg military-science class (LCC U) — +2.6 GB N |
| Repair & DIY | Woodworking, Mechanics Stack Exchange — 0.4 GB N | + DIY Stack Exchange — +1.9 GB N | + iFixit — +3.3 GB N |
| Food & growing | Two cookbook sites — 0.05 GB N | + Gardening, Cooking Stack Exchange — +1.2 GB N | + Learn Self-Reliance, Gutenberg agriculture class (LCC S) — +7.9 GB N |

NOMAD's preparedness tiers also include about 9.5 GB N of **YouTube prepper
video collections** (Canadian Prepper, Urban Prepper). They're left out of
the tiers above: video, one creator's views, and licenses set per creator.
They can go in the optional Media pack if wanted.

**Health content is reference, not medical advice;** the Ask preset must say so
when answering health questions. Licenses vary per source (government works,
CC BY-SA for Stack Exchange, various for guides): recorded per item in the
manifest.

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

### Media (optional — Phase 3 decision)

| Item | Size | License |
|---|---|---|
| TED-Ed | 6.4 GB N | CC BY-NC-ND |
| TED conference talks | 18.1 GB N | CC BY-NC-ND |
| LibriVox audiobooks | varies, large | Public domain |

### Maps (Phase 5)

| Coverage | Size | License |
|---|---|---|
| US regional PMTiles (9 regions, from NOMAD's maps repo) | 19.7 GB total N | OpenStreetMap data, ODbL; attribution required |
| World, low zoom | ~1 GB ~ | ODbL |

### Learning platform (Phase 5 decision)

Kolibri (MIT) with channels such as Khan Academy (CC BY-NC-SA), CK-12
(CC BY-NC) and PhET (CC BY). App ~1 GB; channels from 100 MB to hundreds of GB
with video.

## Example installs

| Profile | Packs × tiers | Approx. disk |
|---|---|---|
| Lifeboat (portable) | Core Essential + Practical Essential + Technical Essential + one map region | ~5–10 GB |
| Home default (recommended) | Core Comprehensive, Learning Standard, Practical Standard, Technical Standard, Books Standard | ~165 GB |
| Everything | All packs Comprehensive + media + US maps | ~330 GB |

## License handling

- Every manifest item records its license and an NC (non-commercial) flag.
- Wikimedia content requires **attribution and share-alike**: the article view
  and exported documents show the source and license.
- NC items (LibreTexts, Khan Academy, CK-12, TED) are fine for home use. The
  catalog makes it possible to build an install without them.
- `LICENSES-CONTENT.md` is generated from the catalog in Phase 3.
- Pack lists seeded from NOMAD's catalog are credited to Project NOMAD
  (Apache-2.0); NOMAD's name and logo are not used.
