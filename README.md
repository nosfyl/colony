# %colony

A civilization of ships, for [Urbit](https://urbit.org). Everyone plays on one map. You get a few orders a turn, everyone's orders happen together when it ends (or sooner, if everyone's done), and when someone wins or the days run out, a new world begins.

![the map](docs/map.png)

Install it from `~nosfyl/colony`, or watch at [nosfyl.com/colony](https://www.nosfyl.com/colony), where the map runs a day behind.

## Playing

- **Orders** cost a cycle each. You begin with ten, get five a day and can hold ten. They can be changed until the day ends.
- **A day** ends at midnight, US Central, or as soon as every living player has pressed Done. Whoever has been away for three days isn't waited for. After an early end, the next deadline is the first midnight that gives everyone a whole day. Changing an order takes your Done back.
- **Land** next to yours can be claimed. It earns energy and data if it's within two hexes of your home or a moon.
- **Kelvin** goes from 420 down to 0 as you gather data, at a pace set by the length of the game. At every 70K you choose one of two vanes.
- **War** is decided by numbers and walls. Taking a home takes two winning nights (the host can make it one or three), and its owner is then out until the next world.
- **The fallen** ride with the comets. Each votes for a hex every night, and the colony named most is struck there. Never a home, and never the same colony two nights running.
- **Pacts** take both sides, last seven days, and keep each off the other's land. Breaking one is public, takes effect after one more night, and nobody makes a pact with you for a week.
- **Gifts** of energy or ships: one a night, given or received, up to a quarter of what you have. A fifth is lost on the way, and everyone sees them.
- **When you're away** your colony can grow or defend by itself. It still counts as being away.
- **Sponsors** get a tenth of your energy. You get a tenth more data, a truce, and a view of what they can see.
- **Winning:** from three fifths of the way in (day 18 of 30), hold 0K with your home unbroken, enough connected land, or over a third of all players in your senate (never fewer than four votes) for three nights. Each can be broken: by a siege, by taking land, or by leaving. Otherwise the highest score on the last day wins. A new world begins a turn later, and only whoever asks to be in it is. Anyone else can still join while it runs.

- **Flares and wrecks** turn up for three nights. Whoever is first gets the data, or the ships.
- **Your record** lasts: a rank, medals and streaks carry over from game to game, and give no advantage.

Each morning the page plays the night back and adds up what it came to. Your ship notifies you if your home is under siege, someone leaves you or joins you, or the game is won; nightly reports are optional. In [Vantage](https://github.com/nosfyl/vantage) there's a widget with the time left and any threat.

When few people play, the host adds up to four colonies of its own. They can't win, they never outgrow the players, and they leave as people join.

Planets, stars and galaxies can play. Moons and comets are free to make, so they can only watch.

## Your own game

`~nosfyl`'s world is the main one, and every install has it. Any planet, star or galaxy can host one more: open the menu beside `%colony` in the top bar and press Host a game. Give it a name, start from Quick (20 turns of 5 minutes), Week (14 of 12 hours) or Long (30 of a day), and change what you like: the length of a turn (5 minutes to 24 hours) and of a game (5 to 100 turns), the size of the map, computer rivals, a rich start, how many nights a siege takes, which wins count, and whether anyone can join or only the ships you invite. Everyone sees the rules before they join. You can play in twelve games at once, with separate orders and records in each.

All of it can be changed later. The length of a turn changes at once, and the rest from the next world, or right away if nobody has joined this one yet. In a short game energy comes in faster, so that it gets as far as a long one.

A turn shorter than twelve hours waits until somebody gives orders, so a quick game never runs on without you. A game that's invite-only has no public map. The host's ship holds the whole world, so play with hosts you trust. Games that anyone can join are listed for everybody.

Whatever the host does to a game is in its news, under their name: a change of either length or of the rules, opening or closing it, stopping the clock, ending a day early, going back a night, removing somebody. Going back doesn't take any of it out.

Hosts can stop the clock, go back to any of the last nights, and remove a player.

## How it works

The host's ship keeps the world. Yours sends it your orders and gets back only what you may see: the borders, and the ships and comets near your land or your sponsor's. The page plays your orders on a copy of the rules to show what they will cost.

| | |
|---|---|
| `desk/lib/colony.hoon` | The rules. Pure: the same orders always give the same world. |
| `desk/web/engine.js` | The same rules for the page and the bots. Change both together. |
| `desk/app/colony.hoon` | The agent: the host's side, the player's side, and the pages. |
| `tools/parity.mjs` | Plays whole games on a ship and in JavaScript and compares every number. |
| `tools/sim.mjs` | Games between bots with different habits, to see what the rules reward. |

The chat is a channel in `~nosfyl ops`, a public Tlon group, read and written through your own ship.

## Development

`./dev.sh <pier> <tmux session>` copies the desk to a running ship. Host a game from the menu, and end the turn there or with `:colony [%tick ~]`.
