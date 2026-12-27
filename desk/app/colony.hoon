::  colony: a civilization of ships. one turn a day, and a new world every month
::
::    a host keeps a world. everyone else's ship holds only what that player may see, and
::    sends the day's orders. ~nosfyl's is the one everybody has: its days end at midnight,
::    us central time. any ship can host another, with its own door and its own pace.
::    in all of them the day ends early once every living player says they're done.
::
::    g is the host of the game that's meant: ~nosfyl if it's left out
::
::      GET   /apps/colony/api/state?g=  what we know, and our orders for tonight
::      POST  /apps/colony/api/join      {g}
::      POST  /apps/colony/api/orders    {g, y, m, day, l: [order]}   all of them, each time
::      POST  /apps/colony/api/ready     {g, y, m, day, on}           done, or not after all
::      POST  /apps/colony/api/games     {do: "add" | "drop", who}
::      POST  /apps/colony/api/host      {name, every, open, chat}    begin, or change it
::      POST  /apps/colony/api/stop      {}
::      POST  /apps/colony/api/guest     {do: "add" | "drop", who}
::      POST  /apps/colony/api/turn      {}                           end the turn now
::      POST  /apps/colony/api/notify    {on: "all" | "some" | "none"}
::      POST  /apps/colony/api/replay    {seed, days: [{join, orders, last}], keep}
::                                       play a whole month (keep: only for development)
::
::    and for anyone, not logged in:
::
::      GET   /colony                    the world as it was a day ago
::      GET   /colony/map.json
::      GET   /colony/month.json         who owned what, night by night, up to a day ago
::
::    from the dojo, see another ship's game:          :colony [%host ~nec]
::    and a host can end the day now:                  :colony [%tick ~]
::    or many, and let the calendar go on:             :colony [%skip 30]
::
/-  *colony
/+  default-agent, dbug, server, rules=colony, js=colony-json
|%
::  the first release: one game at a time
::  hub:  only used by the host. log: newest first. next: when this day ends. old: the world a day ago
+$  state-1
  $:  %1
      host=ship
      view=(unit view)
      sent=?(%none %wait %in %no)
      notify=?(%all %some %none)
      told=[y=@ud m=@ud day=@ud]
      hub=[y=@ud m=@ud next=@da w=(unit world) old=(unit world) orders=(map ship (list order)) hall=(list champ) timer=(unit @da) log=(list change) records=(map ship record)]
  ==
+$  card  card:agent:gall
::  mirrors of %hark's new-yarn action (sur/hark.hoon on %landscape)
+$  hark-flag     (pair ship term)
+$  hark-rope     [gop=(unit hark-flag) can=(unit (pair term hark-flag)) des=desk ted=path]
+$  hark-content  $@(@t $%([%ship p=ship] [%emph p=cord]))
+$  hark-action-1
  $%  $:  %new-yarn
          all=?  desk=?
          rop=hark-rope
          con=(list hark-content)
          wer=path
          but=(unit [title=cord handler=path])
      ==
  ==
::  seats:   the games we have, by host. v: the last the host told us. sent: what became of our
::           last orders. told: the last day we notified about. shut: the host turned us away.
::           nudge: the last day we said that everyone's waiting for us
::  invites: hosts who asked us in. deaf: those we said no to
::  hub:     our own game, if w is there. guests: who may come in when it isn't open
+$  seat
  $:  v=(unit view)
      sent=?(%none %wait %in %no)
      told=[y=@ud m=@ud day=@ud]
      shut=?
      nudge=[y=@ud m=@ud day=@ud]
      about=(unit about)
  ==
+$  state-2
  $:  %2
      seats=(map ship seat)
      invites=(map ship @t)
      deaf=(set ship)
      notify=?(%all %some %none)
      hub=[name=@t every=@dr open=? guests=(set ship) chat=@t ready=(set ship) y=@ud m=@ud next=@da w=(unit world) old=(unit world) orders=(map ship (list order)) hall=(list champ) timer=(unit @da) log=(list change) records=(map ship record)]
  ==
::  the one everybody has
++  main  ~nosfyl
++  new-seat  `seat`[~ %none [0 0 0] | [0 0 0] ~]
++  one-to-two
  |=  old=state-1
  ^-  state-2
  =/  =seat  [view.old sent.old told.old | [0 0 0] ~]
  :*  %2
      (~(put by (my [main new-seat] ~)) host.old seat)
      ~  ~  notify.old
      ['' ~d1 & ~ '' ~ hub.old]
  ==
--
::
%-  agent:dbug
=|  state-2
=*  state  -
^-  agent:gall
=<
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
    hc    ~(. +> bowl)
::
++  on-init
  ^-  (quip card _this)
  =.  seats  (my [main new-seat] ~)
  =.  hub  hub(every ~d1, open &)
  =?  state  =(our.bowl main)  start:hc
  =^  cards  state  begin:hc
  :_  this
  :*  [%pass /eyre/connect %arvo %e %connect [~ /apps/colony] dap.bowl]
      [%pass /eyre/connect %arvo %e %connect [~ /colony] dap.bowl]
      cards
  ==
++  on-save  !>(state)
++  on-load
  |=  =vase
  ^-  (quip card _this)
  ::  a saved world we can't read must stop the upgrade, never begin another
  =/  old  !<($%(state-1 state-2) vase)
  =/  bye=(list card)
    ?.  ?=(%1 -.old)  ~
    [%pass /feed %agent [host.old %colony] %leave ~]~
  =.  state  ?-(-.old %1 (one-to-two old), %2 old)
  =^  cards  state  begin:hc
  [(weld bye cards) this]
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+    mark  (on-poke:def mark vase)
      %handle-http-request
    =+  !<([eyre-id=@ta req=inbound-request:eyre] vase)
    =^  cards  state  (handle:hc eyre-id req)
    [cards this]
  ::
      %colony-ask
    =^  cards  state  (take-ask:hc !<(ask vase))
    [cards this]
  ::
      %colony-letter
    =^  cards  state  (take-letter:hc !<(letter vase))
    [cards this]
  ::
      %noun
    ?>  =(our src):bowl
    =+  !<(cmd=$%([%host who=ship] [%tick ~] [%skip n=@ud]) vase)
    ?-    -.cmd
        %tick
      =^  cards  state  turn-now:hc
      [cards this]
    ::  as if that many days had passed. only for development: there's no way back
        %skip
      ?>  &(!=(~ w.hub) !=(main our.bowl) =(~d1 every.hub))
      =.  state
        |-  ^-  state-2
        ?:  =(0 n.cmd)  state
        =.  state  (end-day:hc next.hub)
        $(n.cmd (dec n.cmd), next.hub (midnight:hc next.hub))
      [tell-all:hc this]
    ::
        %host
      =?  state  &(=(our.bowl who.cmd) =(~ w.hub))  start:hc
      =^  cards  state  (add-game:hc who.cmd)
      [cards this]
    ==
  ==
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?:  ?=([%http-response @ ~] path)  `this
  ?.  ?=([%v1 ?(%play %about) @ ~] path)  (on-watch:def path)
  ?<  =(~ w.hub)
  ?>  =(src.bowl (slav %p i.t.t.path))
  ?>  (allowed:hc src.bowl)
  ?:  ?=(%about i.t.path)  [[%give %fact ~ %colony-about !>(about-us:hc)]~ this]
  =^  cards  state  catch-up:hc
  [(snoc cards (show:hc src.bowl)) this]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%feed @ ~]
    =/  g  (slav %p i.t.wire)
    =/  s  (~(get by seats) g)
    ?~  s  `this
    ?-    -.sign
        %poke-ack   `this
        %watch-ack
      =.  seats  (~(put by seats) g u.s(shut ?=(^ p.sign)))
      ?~(p.sign `this [~[(retry:hc g)] this])
    ::
        %kick       [~[(open-feed:hc g)] this]
        %fact
      ?.  ?=(%colony-tell p.cage.sign)  `this
      =/  new  view:!<(tell q.cage.sign)
      =/  cards=(list card)  (news-cards:hc g u.s new)
      [cards this(seats (~(put by seats) g u.s(v `new, told [y.new m.new day.world.new])))]
    ==
  ::
      [%about @ ~]
    =/  g  (slav %p i.t.wire)
    =/  s  (~(get by seats) g)
    ?~  s  `this
    ?+    -.sign  `this
        ::  a host that hasn't updated yet
        %watch-ack  ?~(p.sign `this [~[(retry:hc g)] this])
        %kick  [~[(open-about:hc g)] this]
        %fact
      ?.  ?=(%colony-about p.cage.sign)  `this
      =/  new  !<(about q.cage.sign)
      =/  waited  (waited-for:hc g u.s new)
      =?  nudge.u.s  waited  told.u.s
      :_  this(seats (~(put by seats) g u.s(about `new)))
      ?.(waited ~ (yarn:hc (said:hc g `new ~['Everyone else is done. The day ends when you are'])))
    ==
  ::
      [%ask @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    =/  g  (slav %p i.t.wire)
    =/  s  (~(get by seats) g)
    ?~  s  `this
    `this(seats (~(put by seats) g u.s(sent ?~(p.sign %in %no))))
  ::
      [?(%feed %ask) ~]  `this  ::  from the first release
      [?(%letter %ready) *]  `this
      [%hark ~]  `this
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+    wire  (on-arvo:def wire sign-arvo)
      [%eyre %connect ~]
    ?>  ?=([%eyre %bound *] sign-arvo)
    ~?  !accepted.sign-arvo  [dap.bowl %eyre-bind-failed binding.sign-arvo]
    `this
  ::
      [%retry ~]  `this
      [%retry @ ~]
    =/  g  (slav %p i.t.wire)
    ?.  (~(has by seats) g)  `this
    [(feeds:hc g) this]
  ::
      [%midnight ~]
    ::  one that was set for something else
    ?:  |(=(~ w.hub) (lth now.bowl next.hub))  `this
    =.  timer.hub  ~
    =^(cards state catch-up:hc [cards this])
  ==
::
++  on-peek   on-peek:def
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
::
|_  =bowl:gall
::
::  days, in us central time
::
++  sunday  ::  the first sunday of a month, or `n` weeks after it
  |=  [y=@ud m=@ud n=@ud]
  ^-  @da
  =/  a  (year [[& y] m [1 0 0 0 ~]])
  =/  wd  (mod (add 4 (div (sub a ~2026.1.1) ~d1)) 7)
  (add a (mul ~d1 (add (mul 7 n) (mod (sub 7 wd) 7))))
++  behind
  |=  t=@da
  ^-  @dr
  =/  y  y:(yore t)
  ?:  ?&  (gte t (add (sunday y 3 1) ~h8))
          (lth t (add (sunday y 11 0) ~h7))
      ==
    ~h5
  ~h6
++  local     |=(t=@da `@da`(sub t (behind t)))
++  midnight  ::  the first one after `t`
  |=  t=@da
  ^-  @da
  =/  d  (add ~2026.1.1 (mul ~d1 +((div (sub (local t) ~2026.1.1) ~d1))))
  (add d (behind (add d ~h6)))
::
::  a player's side
::
++  retry
  |=  g=ship
  `card`[%pass /retry/(scot %p g) %arvo %b %wait (add now.bowl ?:(=(main g) ~m5 ~m30))]
++  open-feed   |=(g=ship `card`[%pass /feed/(scot %p g) %agent [g %colony] %watch /v1/play/(scot %p our.bowl)])
++  open-about  |=(g=ship `card`[%pass /about/(scot %p g) %agent [g %colony] %watch /v1/about/(scot %p our.bowl)])
::  +feeds: listen to a host, if we aren't
++  feeds
  |=  g=ship
  ^-  (list card)
  %+  weld
    ?:((~(has by wex.bowl) [/feed/(scot %p g) g %colony]) ~ ~[(open-feed g)])
  ?:((~(has by wex.bowl) [/about/(scot %p g) g %colony]) ~ ~[(open-about g)])
++  begin
  ^-  (quip card state-2)
  =/  a=(list card)  (zing (turn ~(tap in ~(key by seats)) feeds))
  =^  b  state  catch-up
  [(weld b a) state]
++  add-game
  |=  g=ship
  ^-  (quip card state-2)
  =.  invites  (~(del by invites) g)
  =.  deaf  (~(del in deaf) g)
  =^  b  state  ?.(=(our.bowl g) `state catch-up)
  =?  seats  !(~(has by seats) g)  (~(put by seats) g new-seat)
  [(weld b (feeds g)) state]
++  drop-game
  |=  g=ship
  ^-  (quip card state-2)
  ?:  (~(has by invites) g)  `state(invites (~(del by invites) g), deaf (~(put in deaf) g))
  ?:  |(=(main g) !(~(has by seats) g))  `state
  :_  state(seats (~(del by seats) g))
  :~  [%pass /feed/(scot %p g) %agent [g %colony] %leave ~]
      [%pass /about/(scot %p g) %agent [g %colony] %leave ~]
  ==
::  +take-letter: somebody asks us into their game. once each, and never again after a no
++  take-letter
  |=  =letter
  ^-  (quip card state-2)
  =*  g  src.bowl
  ?>  (lte (met 3 g) 4)
  ?>  (lte (met 3 name.letter) 40)
  ?:  (~(has by seats) g)  [(feeds g) state]  ::  we had been turned away, maybe
  ?:  (~(has in deaf) g)  `state
  ?:  (~(has by invites) g)  `state(invites (~(put by invites) g name.letter))
  ?>  (lth ~(wyt by invites) 20)
  :_  state(invites (~(put by invites) g name.letter))
  ?:(=(%none notify) ~ (yarn ~[[%ship g] ' invites you to a game of Colony']))
++  send  |=([g=ship =ask] `card`[%pass /ask/(scot %p g) %agent [g %colony] %poke %colony-ask !>(ask)])
::  +news-cards: what's worth telling us about a night, as notifications
++  news-cards
  |=  [g=ship s=seat v=view]
  ^-  (list card)
  =/  told  told.s
  =/  was  was.v
  =/  slow  |(=(main g) ?=(~ about.s) =(~d1 every.u.about.s))
  =/  now=[y=@ud m=@ud day=@ud]  [y.v m.v day.world.v]
  ?:  |(=(told now) =(0 day.world.v) =(%none notify) ?=(~ was.v))  ~
  =/  w  world.v
  =/  me  (~(get by ps.w) our.bowl)
  =/  old  (~(get by ps.u.was.v) our.bowl)
  ?:  |(?=(~ me) ?=(~ old) !=(0 dead.u.old))  ~
  =/  today  (skim news.w |=(n=news =(day.n day.w)))
  =/  call
    |=  p=ship
    ^-  hark-content
    =/  i  (find ~[p] rivals:rules)
    ?~(i [%ship p] [%emph (snag u.i names:rules)])
  =/  won=(list (list hark-content))
    ?.  &(?=(^ won.w) ?=(~ won.u.was.v))  ~
    ?:  =(our.bowl who.u.won.w)  ~['You won the month']~
    ~[(call who.u.won.w) ' won the month']~
  =/  big=(list (list hark-content))
    %+  murn  today
    |=  n=news
    ^-  (unit (list hark-content))
    ?+  what.n  ~
      %fell   ?.(=(our.bowl who.n) ~ `~['Your colony fell to ' (call by.n)])
      %siege
        ?.  &(=(our.bowl who.n) =(0 dead.u.me))  ~
        `~[(call by.n) ' is besieging your home. ' (nights n.n) ' and it falls']
    ==
  =/  bonds=(list (list hark-content))
    %+  murn  ~(tap by ps.w)
    |=  [p=ship x=player:rules]
    ^-  (unit (list hark-content))
    =/  y  (~(get by ps.u.was.v) p)
    =/  had  &(?=(^ y) =(`our.bowl to.u.y))
    =/  has  =(`our.bowl to.x)
    ?:  =(had has)  ~
    ?:  has  `~[(call p) ' is now under you']
    ?.(=(0 dead.x) ~ `~[(call p) ' left you'])
  =/  day=(list (list hark-content))
    ?.  &(slow =(%all notify) =(0 dead.u.me) ?=(~ won))  ~
    =/  hexes  |=(x=world (lent (~(mine go:rules x) our.bowl)))
    =/  [a=@ud b=@ud]  [(hexes w) (hexes u.was.v)]
    =/  land=@t
      ?:  =(a b)  ''
      ?:  (gth a b)  (rap 3 ', up ' (crip (a-co:co (sub a b))) ~)
      (rap 3 ', down ' (crip (a-co:co (sub b a))) ~)
    :_  ~
    :_  ~
    %+  rap  3
    :~  'Day '  (crip (a-co:co day.w))  ': '  (crip (a-co:co a))  ' hexes'  land  ', '
        (crip (a-co:co k.u.me))  'K'
    ==
  =/  say=(list (list hark-content))  :(weld won big bonds day)
  (zing (turn say |=(l=(list hark-content) (yarn (said g about.s l)))))
::  +said: with the name of the game, unless it's everybody's
++  said
  |=  [g=ship a=(unit about) l=(list hark-content)]
  ^-  (list hark-content)
  ?:  =(main g)  l
  ?:  |(?=(~ a) =('' name.u.a))  [[%ship g] ': ' l]
  [[%emph name.u.a] ': ' l]
::  +players: who has to be done before a day can end early
++  players
  |=  w=world
  ^-  (list ship)
  %+  murn  ~(tap by ps.w)
  |=([p=ship x=player:rules] ?:(|((rival:rules p) !=(0 dead.x)) ~ `p))
::  +waited-for: is everyone done but us? said once a day
++  waited-for
  |=  [g=ship s=seat a=about]
  ^-  ?
  ?:  |(=(%none notify) ?=(~ v.s) =(nudge.s told.s))  |
  =/  w  world.u.v.s
  =/  l  (players w)
  ?&  =(day.a day.w)  =(~ won.w)  (gth (lent l) 1)
      =(~[our.bowl] (skip l ~(has in ready.a)))
  ==
++  nights  |=(n=@ud ?:(=(1 n) 'One more night' (rap 3 (crip (a-co:co n)) ' more nights' ~)))
++  yarn
  |=  con=(list hark-content)
  ^-  (list card)
  ?.  .^(? %gu /(scot %p our.bowl)/hark/(scot %da now.bowl)/$)  ~
  =/  act=hark-action-1
    [%new-yarn & & [~ ~ q.byk.bowl /night] con /apps/colony ~]
  [%pass /hark %agent [our.bowl %hark] %poke %hark-action-1 !>(act)]~
::
::  the host's side
::
++  can-play  |=(p=ship |(=(our.bowl p) (lte (met 3 p) 4)))  ::  moons and comets are free to make
::  +allowed: who may look in. whoever has a colony stays
++  allowed
  |=  p=ship
  ^-  ?
  ?|  open.hub  =(our.bowl p)  (~(has in guests.hub) p)
      &(?=(^ w.hub) (~(has by ps.u.w.hub) p))
  ==
++  about-us  `about`[name.hub every.hub open.hub chat.hub ?~(w.hub 0 day.u.w.hub) ready.hub]
++  watchers
  ^-  (list [p=ship =path])
  (skim ~(val by sup.bowl) |=([p=ship =path] ?=([%v1 *] path)))
::  +tell-ready: who's done changed
++  tell-ready
  ^-  (list card)
  =/  l  (murn watchers |=([p=ship =path] ?.(?=([%v1 %about *] path) ~ `path)))
  ?~  l  ~
  [%give %fact l %colony-about !>(about-us)]~
::  +tell-all: the world, and what we say of it. whoever isn't let in any more has to go
++  tell-all
  ^-  (list card)
  %+  turn  watchers
  |=  [p=ship =path]
  ^-  card
  ?.  (allowed p)  [%give %kick ~[path] `p]
  ?.  ?=([%v1 %about *] path)  (show p)
  [%give %fact ~[path] %colony-about !>(about-us)]
++  days  |=([y=@ud m=@ud] `@ud`(snag (dec m) ?:((yelp y) moy:yo moh:yo)))
::  +start: a new world of our own
++  start
  ^-  state-2
  =/  d  (yore (local now.bowl))
  =/  w  (open ~)
  %=    state
      hub
    %=  hub
      y  y.d  m  m.d  w  `w  old  ~  orders  ~  log  [(moved *world w) ~]  timer  ~  ready  ~
      next  ?:(=(~d1 every.hub) (midnight now.bowl) (add now.bowl every.hub))
    ==
  ==
++  stop
  ^-  (quip card state-2)
  :_  state(hub hub(w ~, old ~, orders ~, ready ~, guests ~, log ~, timer ~), seats (~(del by seats) our.bowl))
  =/  out=(list card)  (turn watchers |=([p=ship =path] `card`[%give %kick ~[path] `p]))
  ?~  timer.hub  out
  [[%pass /midnight %arvo %b %rest u.timer.hub] out]
::  +deadline: the midnight that gives everyone a whole day, for a day that began early.
::    but the first of a month is always one
++  deadline
  ^-  @da
  =/  n  (midnight now.bowl)
  |-  ^-  @da
  ?:  |((gte n (add now.bowl ~h22)) !=(m:(yore (local n)) m:(yore (local now.bowl))))  n
  $(n (midnight n))
::  +all-ready: on ~nosfyl nobody can run ahead alone, before the others have come
++  all-ready
  ^-  ?
  =/  l  (players (need w.hub))
  ?&  !=(~ l)
      |(!=(main our.bowl) (gth (lent l) 1))
      (levy l ~(has in ready.hub))
  ==
::  +turn-now: everyone's done, or the host doesn't want to wait
++  turn-now
  ^-  (quip card state-2)
  ?<  =(~ w.hub)
  =.  state  (end-day now.bowl)
  =.  next.hub  ?:(=(~d1 every.hub) deadline (add now.bowl every.hub))
  =^  cards  state  catch-up
  [(weld cards tell-all) state]
++  show
  |=  p=ship
  ^-  card
  [%give %fact ~[/v1/play/(scot %p p)] %colony-tell !>(`tell`[%view (view-of p)])]
++  view-of
  |=  p=ship
  ^-  view
  =/  w  (need w.hub)
  :*  version:rules  y.hub  m.hub  next.hub  (~(fog go:rules w) `p)
      ?~(old.hub ~ `(~(fog go:rules u.old.hub) `p))
      (~(gut by orders.hub) p ~)
      (lent (skim ~(tap in ~(key by orders.hub)) ~(is-live go:rules w)))  (scag 24 hall.hub)
      records.hub
  ==
++  fresh  |=(who=(list ship) (begin:rules (end 5 (shax (jam [%colony eny.bowl now.bowl]))) who))
++  open   |=(who=(list ship) ~(fill go:rules (fresh who)))  ::  with rivals, if there's room
::  +catch-up: end every day that's over, tell everyone, and wait for the next midnight
::    a faster game waits for somebody to give orders, and never plays turns that nobody saw
++  catch-up
  ^-  (quip card state-2)
  ?:  =(~ w.hub)  `state
  =?  log.hub  =(~ log.hub)  [(moved *world (need w.hub)) ~]
  =/  was  next.hub
  =.  state
    ?.  =(~d1 every.hub)
      ?:  (gth next.hub now.bowl)  state
      =?  state  |(!=(~ orders.hub) !=(~ ready.hub) !=(~ won:(need w.hub)))  (end-day next.hub)
      state(next.hub (add now.bowl every.hub))
    |-  ^-  state-2
    ?:  (gth next.hub now.bowl)  state
    =.  state  (end-day next.hub)
    $(next.hub (midnight next.hub))
  =/  set=(list card)
    ?:  =(timer.hub `next.hub)  ~
    =/  wait=card  [%pass /midnight %arvo %b %wait next.hub]
    ?~  timer.hub  ~[wait]
    ~[wait [%pass /midnight %arvo %b %rest u.timer.hub]]
  =.  timer.hub  `next.hub
  [?:(=(was next.hub) set (weld set tell-all)) state]
::  +end-day: everyone's orders at once. on the first of a month the world starts again.
::    the days are turns, so they can run ahead of the calendar, but never past a month's worth
++  end-day
  |=  at=@da
  ^-  state-2
  =/  w  (need w.hub)
  =/  d  (yore (local at))
  =/  slow  =(~d1 every.hub)
  ::  a faster game counts its own months
  =/  new  ?:(slow |(!=(m.d m.hub) &(?=(^ won.w) !=(main our.bowl))) |(?=(^ won.w) (gte day.w (days y.hub m.hub))))
  =/  [y=@ud m=@ud]
    ?:  slow  [y.d m.d]
    ?:(=(12 m.hub) [+(y.hub) 1] [y.hub +(m.hub)])
  =/  next=world  ?:(|(?=(^ won.w) =(~ ps.w)) w (~(tick go:rules w) orders.hub |(new (gte +(day.w) (days y.hub m.hub)))))
  =.  records.hub  (note w next)
  =.  hub  hub(w `next, old `w, orders ~, ready ~, log ?:(=(day.w day.next) log.hub [(moved w next) log.hub]))
  ?.  new  state
  =/  go  ~(. go:rules next)
  =/  all  ~(tap by ps.next)
  =?  hall.hub  ?=(^ won.next)
    =/  top
      %+  sort  (turn all |=([p=ship *] [who=p score=(score:go p)]))
      |=([a=[who=ship n=@ud] b=[who=ship n=@ud]] ?:(=(n.a n.b) (az:rules who.a who.b) (gth n.a n.b)))
    [[y.hub m.hub who.u.won.next how.u.won.next day.u.won.next top] hall.hub]
  =.  records.hub  (finish next)
  ::  whoever was still playing is in the new one from the start
  =/  stay
    %+  murn  all
    |=  [p=ship x=player:rules]
    ?:  (rival:rules p)  ~
    ?.((gte (add 10 last.x) ?:(=(0 dead.x) day.next dead.x)) ~ `p)
  state(hub hub(y y, m m, w `(open (sort stay az:rules)), old ~, log ~))
++  moved
  |=  [was=world now=world]
  ^-  change
  :-  day.now
  %+  murn  ~(tap by hex.now)
  |=  [k=spot:rules h=hex:rules]
  =/  b  (~(get by hex.was) k)
  ?:(=(o.h ?~(b ~ o.u.b)) ~ `[k o.h])
::  +note: what a night adds to everyone's records
++  note
  |=  [was=world now=world]
  ^-  (map ship record)
  ?:  =(day.was day.now)  records.hub
  =/  a  ~(. go:rules was)
  =/  b  ~(. go:rules now)
  =/  today  (skim news.now |=(n=news =(day.n day.now)))
  %-  ~(gas by records.hub)
  %+  murn  ~(tap by ps.now)
  |=  [p=ship x=player:rules]
  ^-  (unit [ship record])
  ?:  (rival:rules p)  ~
  =/  y  (~(get by ps.was) p)
  ?~  y  ~
  =/  gave  (~(has by orders.hub) p)
  ::  the fallen keep their streak by voting
  ?.  |(gave =(0 dead.u.y))  ~
  =/  r  (~(gut by records.hub) p *record)
  =.  streak.r  ?:(gave +(streak.r) 0)
  =?  days.r  gave  +(days.r)
  =?  xp.r  gave  :(add xp.r 10 (min 10 streak.r))
  =/  did
    |=  [what=@tas vs=?]
    (lent (skim today |=(n=news &(=(what what.n) =(p ?:(vs by.n who.n))))))
  =/  won=(list [m=@tas n=@ud])
    :~  [%slayer (did %fell &)]
        [%hunter (did %comet |)]
        [%salvor (did %wreck |)]
        [%spark (did %flare |)]
        [%zero ?:(&(=(0 k.x) !=(0 k.u.y)) 1 0)]
        [%unbroken ?:(&(=(0 dead.x) =(hull:rules hull.x) (lth hull.u.y hull:rules)) 1 0)]
        [%expanse ?:(&((gte (lent (mine:b p)) 40) (lth (lent (mine:a p)) 40)) 1 0)]
        [%patron ?:(&((gte (lent (under:b p)) 3) (lth (lent (under:a p)) 3)) 1 0)]
        [%steady ?:(&(gave =(0 (mod streak.r 7))) 1 0)]
    ==
  `[p r(medals (medal medals.r won))]
++  medal
  |=  [ms=(map @tas @ud) won=(list [m=@tas n=@ud])]
  |-  ^+  ms
  ?~  won  ms
  ?:  =(0 n.i.won)  $(won t.won)
  $(won t.won, ms (~(put by ms) m.i.won (add n.i.won (~(gut by ms) m.i.won 0))))
::  +finish: and what a month does
++  finish
  |=  w=world
  ^-  (map ship record)
  =/  go  ~(. go:rules w)
  %-  ~(gas by records.hub)
  %+  murn  ~(tap by ps.w)
  |=  [p=ship x=player:rules]
  ^-  (unit [ship record])
  ?:  (rival:rules p)  ~
  =/  r  (~(gut by records.hub) p *record)
  ::  only for those who played
  ?:  =(0 last.x)  ~
  =/  n  (score:go p)
  =/  top  &(?=(^ won.w) =(p who.u.won.w))
  =.  r
    %=  r
      months  +(months.r)
      wins    ?:(top +(wins.r) wins.r)
      best    (max best.r n)
      xp      :(add xp.r n ?:(top 200 0))
      medals  (medal medals.r ~[[%crown ?:(top 1 0)] [%survivor ?:(=(0 dead.x) 1 0)]])
    ==
  `[p r]
::
++  take-ask
  |=  =ask
  ^-  (quip card state-2)
  ?<  =(~ w.hub)
  ?>  (can-play src.bowl)
  ?>  (allowed src.bowl)
  =^  cards  state  catch-up
  =/  w  (need w.hub)
  ?-    -.ask
      %join
    ?<  (~(has by ps.w) src.bowl)
    ?>  =(~ won.w)
    ?>  (lth ~(wyt by ps.w) 150)
    =/  new  (~(join go:rules w) src.bowl)
    =.  log.hub  [(moved w new) log.hub]
    =.  w.hub  `new
    [(weld cards tell-all) state]
  ::
      %orders
    ?>  &(=(y.hub y.ask) =(m.hub m.ask) =(day.w day.ask) =(~ won.w))
    ?>  (~(has by ps.w) src.bowl)  ::  the fallen vote for the comets
    ?>  (lte (lent l.ask) most-orders:rules)
    =.  orders.hub
      ?:  =(~ l.ask)  (~(del by orders.hub) src.bowl)
      (~(put by orders.hub) src.bowl l.ask)
    ::  they weren't done after all
    =/  was  (~(has in ready.hub) src.bowl)
    =.  ready.hub  (~(del in ready.hub) src.bowl)
    [:(weld cards ?:(was tell-ready ~) ~[(show src.bowl)]) state]
  ::
      %ready
    ?>  &(=(y.hub y.ask) =(m.hub m.ask) =(day.w day.ask) =(~ won.w))
    ?>  (lien (players w) |=(p=ship =(p src.bowl)))
    =.  ready.hub  ?:(on.ask (~(put in ready.hub) src.bowl) (~(del in ready.hub) src.bowl))
    ?.  all-ready  [(weld cards tell-ready) state]
    =^  more  state  turn-now
    [(weld cards more) state]
  ==
::
++  handle
  |=  [eyre-id=@ta req=inbound-request:eyre]
  ^-  (quip card state-2)
  =/  give  (cury give-simple-payload:app:server eyre-id)
  =/  rl    (parse-request-line:server url.request.req)
  =*  method  method.request.req
  ?:  ?=([%colony *] site.rl)
    ?.  ?=(?(%'GET' %'HEAD') method)  [(give (fail 405 'no')) state]
    ?:  ?=([[%map ~] [~ %json]] [t.site.rl ext.rl])
      [(give (json-response:gen:server public-json)) state]
    ?:  ?=([[%month ~] [~ %json]] [t.site.rl ext.rl])
      [(give (json-response:gen:server month-json)) state]
    =/  =path  ?:(?=([~ *] [t.site.rl ext.rl]) /web/public/html (asset t.site.rl ext.rl))
    ?~  path  [(give not-found:gen:server) state]
    [(give (file path)) state]
  =/  site=(list @t)  ?.(?=([%apps %colony *] site.rl) ~ t.t.site.rl)
  ?.  authenticated.req
    ?:  ?=([%api *] site)  [(give (fail 403 'login required')) state]
    [(give (login-redirect:gen:server request.req)) state]
  ?.  ?=([%api @ ~] site)
    ?.  ?=(?(%'GET' %'HEAD') method)  [(give (fail 405 'no')) state]
    =/  =path  ?:(?=(~ site) /web/index/html ?:(?=([%widget ~] site) /web/widget/html (asset site ext.rl)))
    ?~  path  [(give not-found:gen:server) state]
    [(give (file path)) state]
  ?:  ?=(%state i.t.site)  [(give (json-response:gen:server (state-json (fall (slaw %p (fall (~(get by (malt args.rl)) 'g') '')) main)))) state]
  ?.  ?=(%'POST' method)  [(give (fail 405 'no')) state]
  =/  jon=(unit json)  ?~(body.request.req ~ (de:json:html q.u.body.request.req))
  ?.  ?=([~ %o *] jon)  [(give (fail 400 'bad request')) state]
  =/  str  |=(k=@t `@t`=/(v (~(get by p.u.jon) k) ?:(?=([~ %s *] v) p.u.v '')))
  =/  who  (slaw %p (str 'who'))
  =/  g    (fall (slaw %p (str 'g')) main)
  =/  num  |=(k=@t `@ud`=/(v (~(get by p.u.jon) k) ?:(?=([~ %n *] v) (fall (rush p.u.v dem) 0) 0)))
  ?+    i.t.site  [(give not-found:gen:server) state]
      %join
    ?.  (can g)  [(give (fail 403 'planets, stars and galaxies only')) state]
    =/  s  (~(get by seats) g)
    ?~  s  [(give (fail 404 'no such game')) state]
    [[(send g [%join ~]) (give ok)] state(seats (~(put by seats) g u.s(sent %wait)))]
  ::
      %orders
    =/  l  (de-orders:js (~(gut by p.u.jon) 'l' ~))
    ?~  l  [(give (fail 400 'bad orders')) state]
    =/  s  (~(get by seats) g)
    ?~  s  [(give (fail 404 'no such game')) state]
    :_  state(seats (~(put by seats) g u.s(sent %wait)))
    [(send g [%orders (num 'y') (num 'm') (num 'day') u.l]) (give ok)]
  ::
      %ready
    :_  state
    =/  on  =([~ %b &] (~(get by p.u.jon) 'on'))
    :_  (give ok)
    [%pass /ready/(scot %p g) %agent [g %colony] %poke %colony-ask !>(`ask`[%ready (num 'y') (num 'm') (num 'day') on])]
  ::
      %games
    ?~  who  [(give (fail 400 'no such ship')) state]
    ?:  &(=('add' (str 'do')) !(~(has by seats) u.who) (gte ~(wyt by seats) 12))
      [(give (fail 400 'twelve games is the most')) state]
    =^  cards  state  ?:(=('add' (str 'do')) (add-game u.who) (drop-game u.who))
    [(weld cards (give ok)) state]
  ::
      ?(%host %stop %turn %guest)
    ::  ~nosfyl's is everybody's: no door, no name, no hurry
    ?:  =(main our.bowl)  [(give (fail 403 'not this one')) state]
    ?:  (gth (met 3 our.bowl) 4)  [(give (fail 403 'planets, stars and galaxies only')) state]
    ?:  &(=(~ w.hub) !=(%host i.t.site))  [(give (fail 400 'no game here')) state]
    =^  cards  state
      ?-    i.t.site
          %stop  stop
          %turn  turn-now
          %guest
        ?~  who  `state
        =/  add  =('add' (str 'do'))
        ?:  &(add (gte ~(wyt in guests.hub) 200))  `state
        =.  guests.hub  ?:(add (~(put in guests.hub) u.who) (~(del in guests.hub) u.who))
        :_  state
        ?.  add  tell-all
        ?:  =(our.bowl u.who)  ~
        [%pass /letter %agent [u.who %colony] %poke %colony-letter !>(`letter`[%invite name.hub])]~
      ::
          %host
        =/  every=@dr
          ?+((num 'every') ~d1 %21.600 ~h6, %3.600 ~h1, %600 ~m10)
        =.  name.hub  (end [3 40] (str 'name'))
        =.  chat.hub  (end [3 200] (str 'chat'))
        =.  open.hub  !=([~ %b |] (~(get by p.u.jon) 'open'))
        ?.  =(~ w.hub)  [tell-all state]
        =.  every.hub  every
        =.  state  start
        (add-game our.bowl)
      ==
    [(weld cards (give ok)) state]
  ::
      %notify
    =/  v  (~(get by p.u.jon) 'on')
    ?.  ?=([~ %s ?(%all %some %none)] v)  [(give (fail 400 'all, some or none')) state]
    [(give ok) state(notify p.u.v)]
  ::
      %replay
    =/  w  (begin:rules (num 'seed') ~)
    =/  ds  (~(gut by p.u.jon) 'days' ~)
    ?.  ?=([%a *] ds)  [(give (fail 400 'no days')) state]
    =/  ds  p.ds
    =|  was=(unit world)
    =|  log=(list change)
    =/  done
      |-  ^-  [w=world was=(unit world) log=(list change)]
      ?~  ds  [w was log]
      ?>  ?=([%o *] i.ds)
      =/  js-in  (~(gut by p.i.ds) 'join' ~)
      =/  who=(list ship)
        ?.  ?=([%a *] js-in)  ~
        (turn p.js-in |=(j=json ?>(?=([%s *] j) (slav %p p.j))))
      =/  then  w
      =.  w  |-(^-(world ?~(who w $(who t.who, w (~(join go:rules w) i.who)))))
      =.  log  [(moved then w) log]
      =/  os  (~(gut by p.i.ds) 'orders' ~)
      ?.  ?=([%o *] os)  $(ds t.ds)
      =/  orders=(map ship (list order))
        %-  malt
        %+  turn  ~(tap by p.os)
        |=([p=@t j=json] [(slav %p p) (need (de-orders:js j))])
      =/  next  (~(tick go:rules w) orders =([~ %b &] (~(get by p.i.ds) 'last')))
      $(ds t.ds, was `w, w next, log [(moved w next) log])
    ?.  &(=([~ %b &] (~(get by p.u.jon) 'keep')) ?=(^ w.hub) !=(main our.bowl))
      [(give (json-response:gen:server (en-world:js w.done))) state]
    =.  hub  hub(w `w.done, old was.done, orders ~, log log.done)
    [(weld tell-all (give ok)) state]
  ==
::
++  ok  (json-response:gen:server [%o (my ['ok' b+&] ~)])
++  fail
  |=  [code=@ud why=@t]
  ^-  simple-payload:http
  :-  [code ['content-type' 'application/json']~]
  `(as-octs:mimes:html (en:json:html [%o (my ['error' s+why] ~)]))
++  asset
  |=  [site=(list @t) ext=(unit @ta)]
  ^-  path
  ?.  ?=([@ ~] site)  /
  ?~  ext  /
  =/  =path  /web/[i.site]/[u.ext]
  ?.  ?=(?(%js %css %svg %woff2) u.ext)  /
  ?.(.^(? %cu (weld /(scot %p our.bowl)/[q.byk.bowl]/(scot %da now.bowl) path)) / path)
++  file
  |=  =path
  ^-  simple-payload:http
  =/  pax  (weld /(scot %p our.bowl)/[q.byk.bowl]/(scot %da now.bowl) path)
  =/  ext  (rear path)
  =/  type
    ?+  ext  'text/plain'
      %html   'text/html; charset=utf-8'
      %js     'text/javascript; charset=utf-8'
      %css    'text/css; charset=utf-8'
      %svg    'image/svg+xml'
      %woff2  'font/woff2'
    ==
  =/  body=octs
    ?:  ?=(%woff2 ext)  .^(octs %cx pax)
    (as-octs:mimes:html .^(@t %cx pax))
  :_  `body
  [200 ~[['content-type' type] ['cache-control' ?:(?=(%woff2 ext) 'max-age=604800' 'no-cache')]]]
::
++  left  |=(t=@da (numb:enjs:format ?:((gth now.bowl t) 0 (div (sub t now.bowl) ~s1))))
++  can  |=(g=ship |(=(our.bowl g) (lte (met 3 our.bowl) 4)))
++  secs  |=(d=@dr (numb:enjs:format (div d ~s1)))
::  +games-json: the games we have, ~nosfyl's first
++  games-json
  ^-  json
  :-  %a
  =/  l  ~(tap by seats)
  %+  turn
    (sort l |=([a=[g=ship *] b=[g=ship *]] ?:(=(main g.a) & ?:(=(main g.b) | (az:rules g.a g.b)))))
  |=  [g=ship s=seat]
  =/  ps=(map ship player:rules)  ?~(v.s ~ ps.world.u.v.s)
  =/  me  (~(get by ps) our.bowl)
  =/  n   (lent (skip ~(tap by ps) |=([p=ship x=player:rules] |((rival:rules p) !=(0 dead.x)))))
  =,  enjs:format
  %-  pairs
  :*  ['host' s+(scot %p g)]
      ['shut' b+shut.s]
      ['name' s+?~(about.s '' name.u.about.s)]
      ['every' ?~(about.s (secs ~d1) (secs every.u.about.s))]
      ['open' b+?~(about.s & open.u.about.s)]
      ['chat' s+?~(about.s '' chat.u.about.s)]
      :-  'ready'
      ?:  |(?=(~ about.s) ?=(~ v.s) !=(day.u.about.s day.world.u.v.s))  a+~
      a+(turn ~(tap in ready.u.about.s) |=(p=@p s+(scot %p p)))
      ?~  v.s  ~
      =*  v  u.v.s
      :~  ['y' (numb y.v)]  ['m' (numb m.v)]  ['day' (numb day.world.v)]
          ['left' (left next.v)]
          ['n' (numb n)]
          ['me' s+?~(me 'no' ?.(=(0 dead.u.me) 'dead' 'in'))]
          ['todo' b+&(?=(^ me) =(0 dead.u.me) =(~ mine.v) ?=(~ won.world.v))]
      ==
  ==
++  state-json
  |=  g=ship
  ^-  json
  =,  enjs:format
  =/  s  (~(gut by seats) g new-seat)
  =/  view  v.s
  %-  pairs
  :*  ['ship' s+(scot %p our.bowl)]
      ['host' s+(scot %p g)]
      ['main' s+(scot %p main)]
      ['have' b+(~(has by seats) g)]
      ['sent' s+sent.s]
      ['can' b+(can g)]
      ['notify' s+notify]
      ['rules' (numb version:rules)]
      ['games' games-json]
      ['invites' a+(turn ~(tap by invites) |=([p=@p name=@t] (pairs ~[['host' s+(scot %p p)] ['name' s+name]])))]
      :-  'hub'
      ?:  |(?=(~ w.hub) =(main our.bowl))  ~
      %-  pairs
      :~  ['name' s+name.hub]  ['every' (secs every.hub)]  ['open' b+open.hub]  ['chat' s+chat.hub]
          ['guests' a+(turn (sort ~(tap in guests.hub) az:rules) |=(p=@p s+(scot %p p)))]
      ==
      ?~  view  ~
      =*  v  u.view
      :~  ['ver' (numb ver.v)]  ['y' (numb y.v)]  ['m' (numb m.v)]
          ['left' (left next.v)]
          ['world' (en-world:js world.v)]
          ['was' ?~(was.v ~ (en-world:js u.was.v))]
          ['records' (en-records:js records.v)]
          ['mine' a+(turn mine.v en-order:js)]
          ['in' (numb in.v)]
          ['hall' a+(turn hall.v en-champ:js)]
      ==
  ==
++  public-json
  ^-  json
  =,  enjs:format
  ?~  w.hub  (pairs ~[['host' s+(scot %p main)]])
  ?.  open.hub  (pairs ~[['host' s+(scot %p our.bowl)] ['shut' b+&]])
  %-  pairs
  :~  ['host' s+(scot %p our.bowl)]
      ['name' s+name.hub]  ['every' (secs every.hub)]
      ['y' (numb y.hub)]  ['m' (numb m.hub)]
      ['left' (left next.hub)]
      ['world' ?~(old.hub ~ (en-world:js (~(fog go:rules u.old.hub) ~)))]
      ['records' (en-records:js records.hub)]
      ['hall' a+(turn (scag 24 hall.hub) en-champ:js)]
  ==
++  month-json
  ^-  json
  ?.  &(?=(^ w.hub) open.hub)  ~
  =/  day  day.u.w.hub
  [%a (turn (flop (skim log.hub |=(c=change (lth day.c day)))) en-change:js)]
--
