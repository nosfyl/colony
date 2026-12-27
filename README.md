# %colony

A civilization of ships, for [Urbit](https://urbit.org). Everyone plays on one map. You get a few orders a day, everyone's orders happen together at midnight, and on the first of the month the world starts again.

![the map](docs/map.png)

Install it from `~nosfyl/colony`, or watch at [nosfyl.com/colony](https://www.nosfyl.com/colony), where the map runs a day behind.

## Playing

- **Orders** cost a cycle each. You get five a day and can hold ten. They can be changed until midnight, US Central.
- **Land** next to yours can be claimed. It earns energy and data if it's within two hexes of your home or a moon.
- **Kelvin** goes from 420 down to 0 as you gather data. At every 70K you choose one of two vanes.
- **War** is decided by numbers and walls. Taking a home takes three winning nights, and its owner is then out until next month.
- **The fallen** ride with the comets. Each votes for a hex every night, and the colony named most is struck there. Never a home, and never the same colony two nights running.
- **Sponsors** get a tenth of your energy. You get a tenth more data, a truce, and a view of what they can see.
- **Winning:** from day 18, hold 0K with your home unbroken, enough connected land, or about a third of all players in your senate for three nights. Each can be broken: by a siege, by taking land, or by leaving. Otherwise the highest score on the last day wins.

- **Flares and wrecks** turn up for three nights. Whoever is first gets the data, or the ships.
- **Your record** lasts: a rank, medals and streaks carry over from month to month, and give no advantage.

Each morning the page plays the night back and adds up what it came to. Your ship notifies you if your home is under siege, someone leaves you or joins you, or the month is won; nightly reports are optional. In [Vantage](https://github.com/nosfyl/vantage) there's a widget with the time left and any threat.

When few people play, the host adds up to four colonies of its own. They can't win, and they leave as people join.

Planets, stars and galaxies can play. Moons and comets are free to make, so they can only watch.

## How it works

`~nosfyl` hosts the world. Your ship sends it your orders and gets back only what you may see: the borders, and the ships and comets near your land or your sponsor's. The page plays your orders on a copy of the rules to show what they will cost.

| | |
|---|---|
| `desk/lib/colony.hoon` | The rules. Pure: the same orders always give the same month. |
| `desk/web/engine.js` | The same rules for the page and the bots. Change both together. |
| `desk/app/colony.hoon` | The agent: the host's side, the player's side, and the pages. |
| `tools/parity.mjs` | Plays whole months on a ship and in JavaScript and compares every number. |
| `tools/sim.mjs` | Months of bots with different habits, to see what the rules reward. |

The chat is a channel in `~nosfyl ops`, a public Tlon group, read and written through your own ship.

## Development

`./dev.sh <pier> <tmux session>` copies the desk to a running ship. Make it the host with `:colony [%host ~zod]`, and end the day with `:colony [%tick ~]`.
