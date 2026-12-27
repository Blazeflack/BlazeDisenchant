# BlazeDisenchant

BlazeDisenchant adds disenchant estimates to item tooltips in **World of Warcraft: Forever**.

## How it differs from Goldwright

- **Material breakdown.** BlazeDisenchant gives each possible material its own row with an icon and a name colored by item quality. The detailed view also shows quantity ranges, drop chances, and value ranges when prices are available. Goldwright shows the material names together in a single line when you hold Shift.
- **Current market value.** BlazeDisenchant uses Goldwright’s current auction-house market values for the materials and weights the total by drop chance. Goldwright’s own disenchant estimate prefers **Normal, last 7 days** when available, so the two totals can differ even when they predict the same drops. [Goldwright on CurseForge](https://www.curseforge.com/wow/addons/goldwright)
- **Optional prices.** If Goldwright isn't loaded, BlazeDisenchant uses Auctionator's database. When both are loaded, only Goldwright is used, even if a material has no price. Without either addon, you can still see materials, quantities and chances.

## Options

- Choose **Show material details** in Options → AddOns → BlazeDisenchant (or `/bde`). Select **Always** (default), **Never**, or **While holding Shift**. The simpler view keeps the material names and the value summary.
- Choose **Price display** on the same settings page: **Coin icons** (default) or **Text** (`g`, `s`, `c`). Coin icons automatically switch to text while the game's colorblind mode is enabled.
- Turn on **Disenchant chat report** to see the materials you receive and their value when prices are available. This is off by default.

Results are estimates. Special Forever estimates are marked **Unverified drops**. The value summary shows the market value of the most likely material drop and, when all material prices and a vendor price are available, the estimated chance that disenchanting is worth more than vendoring. Each quantity in a drop's range is assumed to be equally likely. Market values exclude auction fees.

| Simple view | Detailed view |
| --- | --- |
| ![Item tooltip with disenchant materials and the value summary](images/tooltip-simple.png) | ![Item tooltip with material quantities, drop chances, value ranges, and the value summary](images/tooltip-detailed.png) |

![BlazeDisenchant settings showing material details, price display, and the chat report option](images/options.png)

![Disenchant chat report showing Lesser Magic Essence, its total market value, and the estimated average](images/chat-report.png)

Disenchant tables adapted from [Disenchantry](https://www.curseforge.com/wow/addons/disenchantry), licensed under the MIT License. See [LICENSE](LICENSE) and [NOTICE](NOTICE) for attribution.
