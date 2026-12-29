::  %colony: a game of ships on a map of hexes
::
|%
::  a hex's name: (q + 500) * 1.000 + (r + 500)
+$  spot  @ud
+$  hex   [t=@tas o=(unit ship) hub=?(%no %home %moon) l=@ud]
+$  fleet  (map ship @ud)
+$  player
  $:  home=spot  e=@ud  k=@ud  prog=@ud  cyc=@ud  hull=@ud  hit=@ud
      born=@ud  shield=@ud  vanes=(list @tas)  to=(unit ship)  last=@ud  dead=@ud
  ==
::  what happened: `who` did or suffered it, `by` is the other one, `n` a hex or a number
+$  news  [day=@ud what=@tas who=ship by=ship n=@ud]
::  the world until 0.1.2, for what was saved and for whoever hasn't updated
+$  world-1
  $:  seed=@ud
      day=@ud
      r=@ud
      hex=(map spot hex)
      fl=(map spot fleet)
      ps=(map ship player)
      comets=(map spot @ud)
      sites=(map spot [t=@tas end=@ud])     ::  %wreck or %flare, until that day
      moves=(list [p=ship k=spot to=spot n=@ud])  ::  last night's
      hold=(map [who=ship how=@tas] @ud)
      won=(unit [who=ship how=@tas day=@ud])
      news=(list news)      ::  newest first
  ==
::  what a host can set, and every world keeps its own. engine.js says what each is
+$  cfg
  $:  size=@ud  rivals=@ud  meek=?  purse=@ud  first=@ud  siege=@ud  quorum=@ud
      ways=(set @tas)  earn=@ud
  ==
::  the world until 0.2.2
+$  world-2
  $:  seed=@ud  day=@ud  len=@ud  r=@ud
      hex=(map spot hex)
      fl=(map spot fleet)
      ps=(map ship player)
      comets=(map spot @ud)
      sites=(map spot [t=@tas end=@ud])
      moves=(list [p=ship k=spot to=spot n=@ud])
      hold=(map [who=ship how=@tas] @ud)
      won=(unit [who=ship how=@tas day=@ud])
      news=(list news)
      pacts=(map [a=ship b=ship] @ud)
      offers=(map [a=ship b=ship] @ud)
      gave=(map ship ship)
  ==
::  `len`: how many days it can last
+$  world
  $:  seed=@ud
      day=@ud
      len=@ud
      =cfg
      r=@ud
      hex=(map spot hex)
      fl=(map spot fleet)
      ps=(map ship player)
      comets=(map spot @ud)
      sites=(map spot [t=@tas end=@ud])     ::  %wreck or %flare, until that day
      moves=(list [p=ship k=spot to=spot n=@ud])  ::  last night's
      hold=(map [who=ship how=@tas] @ud)
      won=(unit [who=ship how=@tas day=@ud])
      news=(list news)      ::  newest first
      pacts=(map [a=ship b=ship] @ud)       ::  by name, until that day. a with a: broke one
      offers=(map [a=ship b=ship] @ud)      ::  a asks b for one, until that day
      gave=(map ship ship)                  ::  tonight's gifts, while they happen
  ==
+$  order
  $%  [%back to=(unit ship)]
      [%vane v=@tas]
      [%claim k=spot]
      [%moon k=spot]
      [%grow k=spot]
      [%haunt k=spot]     ::  the fallen: where the comets should strike
      [%muster k=spot n=@ud]
      [%send k=spot to=spot n=@ud]
      [%pact to=ship]
      [%break to=ship]
      [%gift to=ship w=?(%e %s) n=@ud]  ::  energy, or ships from home
  ==
::  a finished world. a host's worlds are counted: `era` is which one
+$  champ  [era=@ud who=ship how=@tas day=@ud top=(list [who=ship score=@ud])]
::  they were months of the calendar until 0.1.2
+$  champ-1  [y=@ud m=@ud who=ship how=@tas day=@ud top=(list [who=ship score=@ud])]
::  what a player keeps from one world to the next. it's worth nothing in the game
+$  record  [games=@ud wins=@ud days=@ud streak=@ud best=@ud xp=@ud medals=(map @tas @ud)]
::  who owned what changed, for playing a world back
+$  change  [day=@ud l=(list [k=spot o=(unit ship)])]
::  what the host told a player until 0.2.2
+$  view-2
  $:  ver=@ud  era=@ud  next=@da  world=world-2
      was=(unit world-2)  mine=(list order)  in=@ud  hall=(list champ)
      records=(map ship record)  stance=stance  paused=?
  ==
::  what the host tells one player. `next`: when the day ends. `in`: how many have given orders.
::  `stance`: what they want done on days they aren't there. `keen`: who wants to be in the
::  next world. nobody is unless they say so
+$  view
  $:  ver=@ud  era=@ud  next=@da  =world
      was=(unit world)  mine=(list order)  in=@ud  hall=(list champ)
      records=(map ship record)  stance=stance  paused=?  keen=(set ship)
  ==
+$  view-1
  $:  ver=@ud  y=@ud  m=@ud  next=@da  world=world-1
      was=(unit world-1)  mine=(list order)  in=@ud  hall=(list champ-1)
      records=(map ship record)
  ==
+$  stance  ?(%none %grow %defend)
::  %view and %now are for whoever is still on an old release
+$  tell    $%([%view view=view-1] [%now view=view-2] [%turn =view])
+$  relic-2   [=champ log=(list change) world=world-2]
+$  save-2
  $:  at=@da  era=@ud  next=@da  w=(unit world-2)  old=(unit world-2)
      orders=(map ship (list order))  hall=(list champ)  log=(list change)
      records=(map ship record)
  ==
::  a finished world, and who owned what every night of it
+$  relic   [=champ log=(list change) =world]
::  a night the host can go back to
+$  save
  $:  at=@da  era=@ud  next=@da  w=(unit world)  old=(unit world)
      orders=(map ship (list order))  hall=(list champ)  log=(list change)
      records=(map ship record)
  ==
::  games anybody may join, as their hosts told ~nosfyl
+$  listing   [name=@t every=@dr n=@ud day=@ud len=@ud at=@da]
+$  listings  (map ship listing)
::  what a host says of their game. `chat`: a tlon group and one of its channels, or nothing
::  `ready`: who is done with their orders for that day
+$  about  [name=@t every=@dr open=? chat=@t day=@ud ready=(set ship)]
::  from a host to somebody who isn't playing yet
+$  letter  $%([%invite name=@t])
+$  ask
  $%  [%join ~]
      [%orders era=@ud day=@ud l=(list order)]
      [%ready era=@ud day=@ud on=?]
      [%stance how=stance]
      [%list name=@t every=@dr n=@ud day=@ud len=@ud]
      [%unlist ~]
  ==
--
