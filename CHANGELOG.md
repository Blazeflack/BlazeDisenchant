## 0.4.0 - 2026-12-27

- Tooltips and disenchant chat reports now use Auctionator prices when Goldwright is disabled or absent. If both addons are active, Goldwright remains the only price source.
- The tooltip heading shows **Auctionator price** when using Auctionator and **Current market value** when using Goldwright.
- BlazeDisenchant selects the price source at login or UI reload and reads fresh prices on each lookup. Without either addon, materials and drop chances remain available.

## 0.3.0 - 2026-12-09

- Added an estimated chance that the disenchant materials' market value exceeds the item's vendor price. This appears when the vendor price and all material prices are available.
- Added a **Most likely** line that shows the chance and value range of the most likely material outcome.

## 0.2.1 - 2026-12-07

- Both tooltip views now show **BlazeDisenchant · Current market value** to make the price basis clear. BlazeDisenchant still values materials at their current auction-house market value, while Goldwright's own disenchant estimate prefers its **Normal, last 7 days** price when available. This can produce different totals even when both addons predict the same drops. **Unverified drops** now appears on a separate line when the loot estimate is uncertain.

## 0.2.0 - 2026-12-02

- Added an addon settings page, accessible with `/bde`.
- Added a simpler tooltip view. Show material quantities, chances, and value ranges always, never, or while holding Shift. Details are shown by default.
- Added a choice between coin icons and text for prices. Coin icons are the default and switch to text when the game's colorblind mode is enabled.
- Added an optional disenchant chat report, off by default. It shows the materials you received and, when Goldwright prices are available, their market value alongside the estimated average value.

## 0.1.0 - 2026-11-22

- Initial draft for World of Warcraft: Forever.
- Show possible disenchant materials with icons, quality colors, quantities and approximate chances.
- Mark special Forever estimates as Unverified.
- Show material value ranges and Estimated avg. value using Goldwright market prices when available.
- No configuration required. Without Goldwright, materials and chances remain visible.
- Expected values use quantity-range midpoints and exclude auction fees. Results are estimates, not guarantees.
