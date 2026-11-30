# Updating the statistics

How to bring the `dngstats/` pages up to date after a new session. The
pages are hand-maintained Markdown and no script regenerates them, so
consistency depends on following these rules exactly. When a rule
changes, change it here in the same commit.

This file and `data/` are not site pages: `default.nix` reads only the
`combat/`, `heroes/`, `world/` and `time/` subdirectories.

## Data

`data/` holds every fact behind the pages that was extracted by reading
rather than by counting text. Recomputing from these files reproduces
the current pages. Each item carries a short verbatim `quote` from its
source as evidence. Session paths are repo-relative, exactly as on disk.

| File | Contents | Feeds |
|---|---|---|
| `vanquished.json` | One object per numbered entry of both *Vanquished* appendices, in file order, with the fields listed under [Built from *The Vanquished*](#built-from-the-vanquished) | All Combat pages except What Knocked the Heroes Down |
| `session-events.json` | One object per session, in session order: `downs`, `form_breaks`, `heals`, `rescues`, `wild_shapes`, `dreams`, `treasure`, `holidays` (see [Session events](#session-events)) | Wild Shapes; Knocked Out, Healed and Rescued; What Knocked the Heroes Down; Entombed Dreams; Treasure; Holidays |
| `days.json` | One object per in-world day from Day 1: `date`, `region`, `location`, `sessions`, `basis` (`timeline`, `session` or `inferred`), `note` | Days in Each Region; In-World Days per Session; Real Time and Game Time; Holidays; Kills by Day |
| `sessions.json` | One object per session: `first_day`, `last_day` (null for the Prologue) | In-World Days per Session; Real Time and Game Time |
| `places.json` | One object per Gazetteer entry: `section`, `name`, `status` (`visited` or `heard_of`), `first_session` | Places Visited and Heard Of |

Corrections are applied in the data itself, not at page-writing time:
the `Slasvault` typo is stored as Salsvault, the ooze-hoard diamond
carries its later 1,000 gp value, and Kragor’s two collapses under
Quajath are stored as Ch13 `downs`.

Hero mentions, spotlight, words and session gaps are counted directly
from the session files and have no data file.

## Procedure

1. Read the new session file(s) in full, plus any new or changed entries
   in both `Appendix B — The Vanquished.md` and `Appendix D — Campaign
   Timeline.md`, and the dng2 Gazetteer (`Appendix I`).
2. Extract the per-session facts listed under
   [Session events](#session-events) for the new session. Append them
   to `data/session-events.json` as a new object, with a verbatim quote
   for every item.
3. Extend `data/days.json` to the new last day, add the session to
   `data/sessions.json`, and update `data/places.json` for new or
   newly visited Gazetteer entries.
4. Re-derive `data/vanquished.json` from both appendices: they are
   short, and older entries get edited after the fact. Re-extract an
   older session’s events only if its file changed since the last
   update (`git log -- <file>`).
5. Recount everything from the data files and the session text, over
   all sessions: never patch a total by hand.
6. Update the tables **and every number in the prose**. Intros and
   asides quote totals, maxima, and leaders (“Kragor has the most, with
   24”, “46 foes over 5 days”, “73% of it”). Check each sentence
   against the new tables; rewrite any sentence whose claim stopped
   being true, such as “All five belong to Kragor”.
7. Update the date in `index-template.md` (“up to the session of …”).
8. Verify (see [Verification](#verification)), then commit the data and
   the pages together.

## Sources and precedence

| Fact | Authority |
|---|---|
| Who vanquished what, contributors, place, ending | *The Vanquished* (Appendix B) of each campaign. The appendix wins over the session prose, even when the prose shows extra hits. |
| Everything else that happened in play | The session prose (`dng1/chapters/*.md`, `dng2/sessions/*.md`) |
| Dates of events | Appendix D dates (not its *Day N* labels, see below) |
| Places | dng2 `Appendix I — The Gazetteer.md` |
| Holidays and month lengths | The Exandrian calendar table in dng2 Appendix D |
| Real-world session dates | The date in each session filename |

Skip the `:::summary` block at the top of dng2 sessions when counting
anything textual; it repeats the session.

## Shared definitions

**Heroes** (exact spellings): Kragor, Doctor Pepe, Elara, Scarlet,
Halite, Whisper, Therin. Gerhard has a character page but is an
**ally**. Allies are every other combatant on the party’s side
(Gerhard, Brennik, Vornesh, Aedric, Serath, Hilda, summons such as the
puma Tiny, the Remorhaz crew, Bret). In tables, allies are written
`Name *(ally)*`.

**Sessions** are the dng1 chapter files and the dng2 session files, in
filename order. The Prologue counts as a session.

| Campaign | First file | Others | Short label | Link |
|---|---|---|---|---|
| dng1 | `Prologue` | `Chapter N — <H1>` | `Prologue`, `ChN` | `dng1--prologue.html`, `dng1--chapters-N-<slug of H1>.html` |
| dng2 | `Interlude` | `Session N — <H1>` | `Interlude`, `SN` | `dng2--interlude.html`, `dng2--session-N-<slug of H1>.html` |

The site prefixes dng1 chapters with “Chapters”, so the URL says
`chapters-` while the link text says “Chapter”. A slug is the title
lowercased, with every run of non-alphanumeric characters (including `’`)
replaced by one `-`: “Scarlet’s Wild Shapes” → `scarlet-s-wild-shapes`.

**In-world days**: 3 Thunsheer 835 PD is Day 1. Compute every day number
from its date with the month lengths in the calendar (Horisal 29,
Misuthar 30, Dualahei 30, Thunsheer 31, Unndilar 28, Brussendar 31,
Sydenstar 32, Fessuran 29, Quen’pillar 27, Cuersaar 29, Duscar 32; a
year is 328 days). So 1 Unndilar is Day 30 and 1 Brussendar is Day 58.
The dng2 timeline’s *Day N* labels run one too high from 5 Unndilar on;
ignore them.

**Regions** (one per in-world day, in this vocabulary only): Palebank
Village (incl. Croaker Cave, Rimeflake’s Ravine), The Frigid Depths (at
sea), Eiselcross (Syrinlya, Salsvault, Foren, the wastes), The Road to
Uthodurn, Uthodurn (incl. Kaspien’s Laboratory), The Road South, The
Underdark, The Bleak Plain. Add a region only when the party enters
genuinely new territory, and list it here when you do. A day split
between regions goes to where most of it was spent. A day no source
places directly is assumed to be where the party was the day before.

## Page conventions

- One page per statistic, in `combat/`, `heroes/`, `world/` or `time/`.
  Filename `NN Title.md` (the title with apostrophes dropped). The
  numeric prefix sets the index order.
- The H1 is the page title and determines the URL
  (`dngstats--<slug>.html`). Do not rename a page without fixing every
  link to it.
- Structure: H1 → an intro paragraph with the headline numbers → tables
  → the legend line where short session labels appear → a final paragraph
  that starts `How this was counted:`.
- Legend line, verbatim: `Ch = a chapter of *Dungeons & Gardens I*; S
  = a session of *Dungeons & Gardens II*.`
- Campaign columns are headed `D&G I` / `D&G II`; prose uses
  *Dungeons & Gardens I* / *II*.
- In tables, `·` means zero and `—` means not applicable. Count columns
  are right-aligned.
- Bar columns: `█` repeated `round(value / column max × 20)` times,
  minimum one for any non-zero value, with an empty header.
- Link session labels to their pages. Write `foes`, not `kills`, when a
  count includes surrenders and other non-kill endings.

## Counting rules by page

### Built from *The Vanquished*

For each numbered entry, record (as keys in `data/vanquished.json`):

- `campaign` (`dng1`/`dng2`) and `n`, the entry number
- `title`, the bold name without the place
- `creature`, the creature kind, singular and lower case
- `creature_type`, the D&D 5e creature type
- `count`, the creatures the entry covers
- `location`, the place in parentheses, verbatim apart from known typos
- `outcome`: `killed`, `surrendered`, `tamed`, `accident`, `vanished`,
  `unwitnessed` or `captured`
- `killer` (null if nobody), `killer_is_hero`, and `killing_method`
- `killer_prior_hits`: whether the killer also hit or hindered the foe
  **earlier**
- `contributors`: `[{who, methods}]` for everyone else who harmed or
  hindered it, plus the killer when `killer_prior_hits` is true
- `session` and `day`: the session file and in-world day it fell
- `quote`

Normalize methods: spells in Title Case (`Eldritch Blast`), weapons and
attacks in lower case (`trident`, `crossbow`). Beast-form attacks are
named by the form (`moorbounder claws`), and Vornesh’s and Aedric’s
duplicates are `echo`. Spells that hinder rather than harm (Entangle,
Faerie Fire, Command, Sleep, Silvery Barbs) still count as
contributions. Record known typos in the appendix (`Slasvault`) under
the right place.

**Credited kills** (used by every kill count):

- An entry earns its killer `count` kills.
- Surrendered, tamed, unwitnessed and captured endings earn no kills.
- Accidents and vanishings are credited to whoever caused them (Kaspien
  and Flea are Kragor’s).
- A group entry where the appendix credits the killer with only the
  last of the group earns 1 kill (the Oozes: Therin, 1 of 5).

| Page | Rule |
|---|---|
| Kill Leaderboard | Credited kills per person and campaign; heroes and allies in one table, sorted by total. Footnote what was not counted. |
| Assist Leaderboard | One assist per entry to each contributor other than the killer. Leave out one-off helpers (Remorhaz crew, Bret). *Assists per kill* = assists ÷ credited kills (`—` with none). |
| Kill-Steal Index | One count per entry with credited kills. *Alone*: no other contributors. *Worked for it*: `killer_prior_hits`. *Swooped in*: everything else. Index = swooped ÷ kills. List people with ≥ 3 kills. *Greatest swoops*: top 6 by number of other contributors. |
| Signature Weapons and Spells | Each person’s method counts once per foe, whether it was the killing blow or an earlier hit. Signature = most-used; *Deadliest* = most-used killing method among credited kills, ties listed as `(N each)`; *Also* = the next three. Rows: the 7 heroes, then Gerhard, Vornesh and Brennik. The favourite-spell and favourite-weapon tables (top 8, heroes only) split methods by case. |
| Bestiary | Every entry and every ending, summed by `count`: by type, kinds vanquished ≥ 3 times, and the one-of-a-kind list. |
| Deadliest Places | All foes by `count`. Group `Salsvault, <room>` under Salsvault and `The Underdark…` under The Underdark; then list Salsvault room by room. |
| Unusual Endings | Every entry whose ending is not `killed`, with a one-sentence hand-written account. |
| Heroes and Allies | Credited kills split by heroes and allies, plus each ally’s kills. Ally assists here count every non-hero contributor other than the killer, including the Remorhaz crew and Bret. |
| Kills by Session and by Day | All foes by `count`, any ending. Per session, and the 8 in-world days with the most foes, *Where* being the grouped places of those foes. |
| Toughest Kills | Combatants = contributors ∪ killer. Top 12 entries. Averages and the distribution cover only `killed` entries. A group entry counts as one foe. |

### Session events

Extract these per session. In `data/session-events.json` each item has
a `quote` plus these keys:

| List | Keys |
|---|---|
| `downs` | `who`, `is_hero`, `by`, `by_type`, `how` |
| `form_breaks` | `who`, `form`, `by` |
| `heals` | `who`, `healer`, `how`, `in_combat` |
| `rescues` | `who`, `rescuer`, `from` |
| `wild_shapes` | `form`, `purpose` (plus `who` if not Scarlet) |
| `dreams` | `kind` (`entombed` or `other`), `day`, `summary` |
| `treasure` | `item`, `kind`, `value_gp`, `found_by`, `acquired` (`loot`, `reward`, `gift`), optional `note` |
| `holidays` | `name` |

What each list means:

- **Knock-outs**: a hero or ally drops to 0 HP, is knocked unconscious
  or is left dying. Record who, by what (the creature’s 5e type, or
  `hazard`), and how. Collapses outside a fight count when an attack or
  power caused them (Kragor under Quajath’s psychic assault, ×2 in
  Ch13). Exhaustion, sleep and fainting do not. Ally deaths count as
  allied knock-outs.
- **Form breaks**: a beast form is beaten off while the druid stays
  standing. This is *not* a knock-out. If she then drops as well, it is
  both.
- **Heals**: each healing received, with the healer. That includes
  self-healing (Second Wind, a potion, one’s own spell) but not rest or
  hit dice.
- **Rescues**: someone else saves a hero or ally from immediate harm:
  dug out, pulled free of a grapple, caught or hauled from a fall,
  dragged out of water, carried off while helpless. A heal is never also
  a rescue unless the text shows a separate act.
- **Wild shapes**: each time Scarlet *takes* a beast form. A form carried
  over from the previous session is not counted again.
- **Dreams**: Kragor’s dreams while asleep, with their in-world day.
  *Entombed*: the recurring buried-in-ice-and-earth dream; the dng1
  timeline numbers the first four. Waking visions do not count.
- **Treasure**: valuables gained by loot, reward or gift. Record the kind
  (coin, gem, art, magic item, other) and the value in gp only when the
  story states it (1 pp = 10 gp, 1 sp = 0.1 gp, 1 cp = 0.01 gp,
  electrum 0.5 gp). Purchases and money from selling loot already
  counted are left out. A value revealed in a later session is applied
  back to the original find (the ooze-hoard diamond: 1,000 gp, valued in
  S14).
- **Holidays**: any holiday named or celebrated.

| Page | Rule |
|---|---|
| Scarlet’s Wild Shapes | Transformations by form, with the first session; purposes in four hand-assigned groups: *Fighting*, *Scouting and sneaking*, *Hard labour and travel*, *Escaping a grapple*; and every form break. |
| Knocked Out, Healed and Rescued | Per hero: knock-outs, heals received (incl. self), rescues received, heals given to others, rescues of others (every named rescuer, including inside “the party (…)”, gets one). *Healer and patient*: top 5 pairs, heroes only, no self-heals. *Every rescue*: all rescues, allies marked. |
| What Knocked the Heroes Down | Heroes’ knock-outs only, by foe type and then by foe. Allies go in one sentence. |
| Kragor’s Entombed Dreams | Entombed dreams in order with day, date, session and a one-sentence description; other dreams in a second table. Update the gap figures in the intro. |
| Treasure | Totals cover coin and gems with a stated value only. *Looted* = loot; *Paid to the party* = rewards and gifts. *Biggest hauls*: top 8 valued coin and gem items. List every magic item. *Strangest finds* is a hand-picked list; add to it, don’t churn it. |

### Built from the timeline and the Gazetteer

Keep a day-by-day record from Day 1 to the latest day: date, region,
location, the sessions that played it, and whether it is placed by the
timeline, by the session prose, or inferred. For each session, also
record its first and last in-world day (none for the Prologue).

| Page | Rule |
|---|---|
| Days in Each Region | Days per region, with share, and *The route*: consecutive runs of the same region. |
| In-World Days per Session | *Days played* = last − first + 1. *New days* = last − the highest last day of any earlier session. Name the in-world days that took the most sessions. |
| Real Time and Game Time | Real days run from Ch1 (the first session to play in-world time) to the latest session, divided by in-world days. Rows: D&G I, the break between the campaigns, D&G II, All. *Longest in-world days*: days played in ≥ 2 sessions, top 5 by real days from the first to the last session that played them. Year projection = rate × 328 ÷ 365.25. |
| Holidays | Turn each calendar holiday into a day number. *Lived through* = on or before the latest day, with where the party was. Search every session for each holiday’s name; update “not celebrated one” if that changes. *Coming up*: the next four. |
| Places Visited and Heard Of | One row per Gazetteer entry. *Visited* = at least one hero there during play; anything only talked of, read of, dreamed of, or from before Day 1 is *heard of*. Visited places also record the session they were first visited in. |

### Counted mechanically from the text

| Page | Rule |
|---|---|
| Hero Mentions | Case-sensitive whole words in the story text: `Kragor`, `Pepe` (covers “Doctor Pepe”), `Elara`, `Scarlet` (covers “Scarlet-rat” etc.), `Halite`, `Whisper` (not followed by `s`, not after `Dissonant `), `Therin`. *Most named* lists every hero tied for the top. |
| Spotlight Share | Shares of hero mentions per session and per campaign. *Biggest spotlights*: top 5 single-hero shares among sessions over ~3,000 characters. *Each hero’s biggest spotlight*: among sessions of ≥ 1,500 words. *Most evenly shared*: the lowest top share among sessions that name any hero. |
| Words of the Saga | Strip HTML tags, image markup, link targets and `{…}` attributes. Tokens are letter runs (internal `’`, `'` and `-` allowed), lower-cased, with a trailing `’s` dropped. *Everyday words*: top 15 that are not function words (articles, pronouns, auxiliaries, prepositions, conjunctions, and filler verbs such as *said*, *came*, *made*) and that are capitalized less than half the time. *Not in a dictionary*: words missing from [dwyl `words_alpha.txt`](https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt), mostly lower-case. Merge plurals; drop dialect spellings, sound effects, and weapon compounds (*lookin*, *thunk*, *longsword*); write a short gloss. *Companions and NPCs* (top 12) and *places* (top 7) count capitalized uses only. |
| Time Between Sessions | Gaps between consecutive session dates, Prologue included. Mean and median overall; mean per campaign over gaps inside that campaign; the 3 longest; the shortest; sessions per month; weekday counts. |

## Verification

```bash
make all
cd outputs/out
for f in dngstats--*.html index.html; do
  grep -o 'href="[^"#:]*\.html"' "$f" | sed 's/href="//;s/"$//'
done | sort -u | while read -r l; do [ -f "$l" ] || echo "BROKEN: $l"; done
```

No `BROKEN:` lines means every internal link resolves. Then check that
the cross-page totals agree:

- Bestiary total = Kills by Session total = Deadliest Places total.
- Kill Leaderboard total = Heroes and Allies *Both* row.
- Every session appears in Hero Mentions, Time Between Sessions, and In-World
  Days per Session.

New files under `dngstats/` must be known to git (`git add -N`) before
Nix will build them.

## Known quirks in the sources

- The dng2 timeline’s *Day N* labels are one too high from 5 Unndilar
  on (it gives 4 Unndilar as Day 33 and 5 Unndilar as Day 35).
- dng1 *The Vanquished* has no entry 41, spells Salsvault “Slasvault”
  once and has “Twelth Zombie”.
- The Interlude (D&G II) narrates Days 35–46 as downtime; it counts as a
  session that played those days.
