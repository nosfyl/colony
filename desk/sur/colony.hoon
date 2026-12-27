::  %colony: a month-long game of ships on a map of hexes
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
+$  world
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
+$  order
  $%  [%back to=(unit ship)]
      [%vane v=@tas]
      [%claim k=spot]
      [%moon k=spot]
      [%grow k=spot]
      [%haunt k=spot]     ::  the fallen: where the comets should strike
      [%muster k=spot n=@ud]
      [%send k=spot to=spot n=@ud]
  ==
::  a finished month
+$  champ  [y=@ud m=@ud who=ship how=@tas day=@ud top=(list [who=ship score=@ud])]
::  what a player keeps from month to month. it's worth nothing in the game
+$  record  [months=@ud wins=@ud days=@ud streak=@ud best=@ud xp=@ud medals=(map @tas @ud)]
::  who owned what changed, for playing a month back
+$  change  [day=@ud l=(list [k=spot o=(unit ship)])]
::  what the host tells one player. `next`: when the day ends. `in`: how many have given orders
+$  view
  $:  ver=@ud  y=@ud  m=@ud  next=@da  =world
      was=(unit world)  mine=(list order)  in=@ud  hall=(list champ)
      records=(map ship record)
  ==
+$  tell  $%([%view =view])
::  what a host says of their game. `chat`: a tlon group and one of its channels, or nothing
::  `ready`: who is done with their orders for that day
+$  about  [name=@t every=@dr open=? chat=@t day=@ud ready=(set ship)]
::  from a host to somebody who isn't playing yet
+$  letter  $%([%invite name=@t])
+$  ask
  $%  [%join ~]
      [%orders y=@ud m=@ud day=@ud l=(list order)]
      [%ready y=@ud m=@ud day=@ud on=?]
  ==
--
