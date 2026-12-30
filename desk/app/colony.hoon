::  colony: a civilization of ships, a turn at a time, and a new world when one ends
::
::    a host keeps a world. everyone else's ship holds only what that player may see, and
::    sends the day's orders. ~nosfyl's is the one everybody has: its days end at midnight,
::    us central time. any ship can host another, with its own door and its own pace.
::    in all of them the day ends early once every living player says they're done, not
::    counting whoever hasn't been there for three days.
::
::    g is the host of the game that's meant: ~nosfyl if it's left out
::
::      GET   /apps/colony/api/state?g=  what we know, and our orders for tonight
::      POST  /apps/colony/api/join      {g}     into this world, or into the next if this one is over
::      POST  /apps/colony/api/orders    {g, y, m, day, l: [order]}   all of them, each time
::      POST  /apps/colony/api/ready     {g, y, m, day, on}           done, or not after all
::      POST  /apps/colony/api/games     {do: "add" | "drop", who}
::      POST  /apps/colony/api/host      {name, every, len, open, chat, size, rivals, ..}   begin, or
::                                       change it. all but the name, the door, the chat and the
::                                       length of a day wait for the next world
::      POST  /apps/colony/api/stop      {}
::      POST  /apps/colony/api/guest     {do: "add" | "drop", who}
::      POST  /apps/colony/api/turn      {}                           end the turn now
::      POST  /apps/colony/api/notify    {on: "all" | "some" | "none"}
::      POST  /apps/colony/api/replay    {seed, len, days: [{join, orders}], keep}
::                                       play a whole world (keep: only for development)
::
::    and for anyone, not logged in:
::
::      GET   /colony                    the world as it was a day ago
::      GET   /colony/map.json
::      GET   /colony/nights.json        who owned what, night by night, up to a day ago
::
::    from the dojo, see another ship's game:          :colony [%host ~nec]
::    and a host can end the day now:                  :colony [%tick ~]
::    and set how long a day and a game last:         :colony [%pace ~h12 20]
::    or many, as if their time had passed:             :colony [%skip 30]
::
/-  *colony
/+  default-agent, dbug, server, etag=fresh, rules=colony, js=colony-json
|%
::  the first release: one game at a time
::  hub:  only used by the host. log: newest first. next: when this day ends. old: the world a day ago
+$  state-1
  $:  %1
      host=ship
      view=(unit view-1)
      sent=?(%none %wait %in %no)
      notify=?(%all %some %none)
      told=[y=@ud m=@ud day=@ud]
      hub=[y=@ud m=@ud next=@da w=(unit world-1) old=(unit world-1) orders=(map ship (list order)) hall=(list champ-1) timer=(unit @da) log=(list change) records=(map ship record)]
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
+$  seat-2
  $:  v=(unit view-1)
      sent=?(%none %wait %in %no)
      told=[y=@ud m=@ud day=@ud]
      shut=?
      nudge=[y=@ud m=@ud day=@ud]
      about=(unit about)
  ==
+$  seat-3
  $:  v=(unit view-2)
      sent=?(%none %wait %in %no)
      told=[era=@ud day=@ud]
      shut=?
      nudge=[era=@ud day=@ud]
      about=(unit about)
  ==
+$  seat
  $:  v=(unit view)
      sent=?(%none %wait %in %no)
      told=[era=@ud day=@ud]
      shut=?
      nudge=[era=@ud day=@ud]
      about=(unit about)
  ==
+$  state-2
  $:  %2
      seats=(map ship seat-2)
      invites=(map ship @t)
      deaf=(set ship)
      notify=?(%all %some %none)
      hub=[name=@t every=@dr open=? guests=(set ship) chat=@t ready=(set ship) y=@ud m=@ud next=@da w=(unit world-1) old=(unit world-1) orders=(map ship (list order)) hall=(list champ-1) timer=(unit @da) log=(list change) records=(map ship record)]
  ==
::  ads:     open games. ~nosfyl keeps it, the rest of us have a copy
::  stances: what players want done on days they aren't there. barred: thrown out
::  saves:   nights to go back to, newest first. past: finished worlds. listed: when we last
::           told ~nosfyl about our game. era: which world this is. len: the days the next one gets
+$  state-3
  $:  %3
      seats=(map ship seat-3)
      invites=(map ship @t)
      deaf=(set ship)
      notify=?(%all %some %none)
      ads=listings
      $=  hub
      $:  name=@t  every=@dr  open=?  guests=(set ship)  chat=@t  ready=(set ship)
          stances=(map ship stance)  paused=?  barred=(set ship)
          saves=(list save-2)  past=(list relic-2)  listed=@da
          era=@ud  len=@ud  next=@da  w=(unit world-2)  old=(unit world-2)
          orders=(map ship (list order))  hall=(list champ)  timer=(unit @da)
          log=(list change)  records=(map ship record)
      ==
  ==
::  cfg: how the next world is set up. keen: who asked to be in it
+$  state-4
  $:  %4
      seats=(map ship seat)
      invites=(map ship @t)
      deaf=(set ship)
      notify=?(%all %some %none)
      ads=listings
      $=  hub
      $:  name=@t  every=@dr  open=?  guests=(set ship)  chat=@t  ready=(set ship)
          stances=(map ship stance)  paused=?  barred=(set ship)
          saves=(list save)  past=(list relic)  listed=@da
          era=@ud  len=@ud  =cfg  keen=(set ship)  next=@da  w=(unit world)  old=(unit world)
          orders=(map ship (list order))  hall=(list champ)  timer=(unit @da)
          log=(list change)  records=(map ship record)
      ==
  ==
::  the one everybody has
++  main  ~nosfyl
::  a game nobody has said otherwise about
++  usual  30
++  least-days  5
++  most-days   100
++  new-seat  `seat`[~ %none [0 0] | [0 0] ~]
++  one-to-two
  |=  old=state-1
  ^-  state-2
  =/  seat=seat-2  [view.old sent.old told.old | [0 0 0] ~]
  :*  %2
      (~(put by (my [main `seat-2`[~ %none [0 0 0] | [0 0 0] ~]] ~)) host.old seat)
      ~  ~  notify.old
      ['' ~d1 & ~ '' ~ hub.old]
  ==
++  world-up  |=(w=world-1 `world-2`[seed.w day.w usual r.w hex.w fl.w ps.w comets.w sites.w moves.w hold.w won.w news.w ~ ~ ~])
++  world-old   |=(w=world `world-2`[seed.w day.w len.w r.w hex.w fl.w ps.w comets.w sites.w moves.w hold.w won.w news.w pacts.w offers.w gave.w])
++  world-new   |=(w=world-2 `world`[seed.w day.w len.w before:rules r.w hex.w fl.w ps.w comets.w sites.w moves.w hold.w won.w news.w pacts.w offers.w gave.w])
++  world-down  |=(w=world `world-1`[seed.w day.w r.w hex.w fl.w ps.w comets.w sites.w moves.w hold.w won.w news.w])
++  two-to-three
  |=  old=state-2
  ^-  state-3
  =/  h  hub.old
  ::  the months become the first, the second..
  =/  n  (lent hall.h)
  =/  hall
    =|  out=(list champ)
    =/  l  (flop hall.h)
    |-  ^+  out
    ?~  l  out
    $(l t.l, out [[+((lent out)) who.i.l how.i.l day.i.l top.i.l] out])
  :*  %3
      ::  what the host told us comes again, in the new shape
      (~(run by seats.old) |=(s=seat-2 `seat-3`[~ sent.s [0 0] shut.s [0 0] about.s]))
      invites.old  deaf.old  notify.old  ~
      name.h  every.h  open.h  guests.h  chat.h  ready.h
      ~  |  ~  ~  ~  *@da
      ?~(w.h n +(n))  usual  next.h  (bind w.h world-up)  (bind old.h world-up)
      orders.h  hall  timer.h  log.h  records.h
  ==
++  three-to-four
  |=  old=state-3
  ^-  state-4
  =/  h  hub.old
  :*  %4
      (~(run by seats.old) |=(s=seat-3 `seat`[~ sent.s told.s shut.s nudge.s about.s]))
      invites.old  deaf.old  notify.old  ads.old
      name.h  every.h  open.h  guests.h  chat.h  ready.h
      stances.h  paused.h  barred.h
      %+  turn  saves.h
      |=(s=save-2 `save`[at.s era.s next.s (bind w.s world-new) (bind old.s world-new) orders.s hall.s log.s records.s])
      (turn past.h |=(r=relic-2 `relic`[champ.r log.r (world-new world.r)]))
      listed.h  era.h  len.h  usual:rules  ~  next.h
      (bind w.h world-new)  (bind old.h world-new)
      orders.h  hall.h  timer.h  log.h  records.h
  ==
--
::
%-  agent:dbug
=|  state-4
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
  =.  hub  hub(every ~d1, len usual, cfg usual:rules, open &)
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
  =/  old  !<($%(state-1 state-2 state-3 state-4) vase)
  =/  bye=(list card)
    ?-  -.old
      %1  [%pass /feed %agent [host.old %colony] %leave ~]~
      %2  (turn ~(tap in ~(key by seats.old)) |=(g=ship `card`[%pass /feed/(scot %p g) %agent [g %colony] %leave ~]))
      ::  the world has another shape, so it's another feed
      %3  (turn ~(tap in ~(key by seats.old)) |=(g=ship `card`[%pass /play/(scot %p g) %agent [g %colony] %leave ~]))
      %4  ~
    ==
  =.  state
    ?-  -.old
      %1  (three-to-four (two-to-three (one-to-two old)))
      %2  (three-to-four (two-to-three old))
      %3  (three-to-four old)
      %4  old
    ==
  =?  hub  &(?=(%3 -.old) ?=(^ w.hub) =(0 day.u.w.hub))  renew:hc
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
    =+  !<(cmd=$%([%host who=ship] [%tick ~] [%skip n=@ud] [%pace every=@dr len=@ud]) vase)
    ?-    -.cmd
        %tick
      =^  cards  state  hurry:hc
      [cards this]
    ::  as if that many days had passed. only for development: there's no way back
        %skip
      ?>  &(!=(~ w.hub) !=(main our.bowl) fixed:hc)
      =.  state
        |-  ^-  state-4
        ?:  =(0 n.cmd)  state
        =.  state  (rule:hc %hurry our.bowl 0)
        =.  state  end-day:hc
        $(n.cmd (dec n.cmd), next.hub (bell:hc next.hub))
      [tell-all:hc this]
    ::
        %pace
      ?>  &(!=(~ w.hub) (gte every.cmd ~m5) (lte every.cmd ~d1) (gte len.cmd least-days) (lte len.cmd most-days))
      =^  cards  state  (set-up:hc name.hub every.cmd len.cmd cfg.hub)
      [cards this]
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
  ?:  ?=([%v2 %list ~] path)
    ?>  =(main our.bowl)
    [[%give %fact ~ %colony-listings !>(ads)]~ this]
  ?.  ?=([?(%v1 %v2 %v3) ?(%play %about) @ ~] path)  (on-watch:def path)
  ?<  =(~ w.hub)
  ?>  =(src.bowl (slav %p i.t.t.path))
  ?>  (allowed:hc src.bowl)
  ?:  ?=(%about i.t.path)  [[%give %fact ~ %colony-about !>((about-us:hc src.bowl))]~ this]
  =^  cards  state  catch-up:hc
  [(snoc cards [%give %fact ~ %colony-tell !>((tell-of:hc i.path src.bowl))]) this]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%turn @ ~]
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
      =/  tel  !<(tell q.cage.sign)
      ?.  ?=(%turn -.tel)  `this
      =/  new  view.tel
      =/  cards=(list card)  (news-cards:hc g u.s new)
      [cards this(seats (~(put by seats) g u.s(v `new, told [era.new day.world.new])))]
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
      [%list ~]
    ?+    -.sign  `this
        %kick       [~[open-list:hc] this]
        %watch-ack  ?~(p.sign `this [~[(retry:hc main)] this])
        %fact
      ?.  ?=(%colony-listings p.cage.sign)  `this
      `this(ads !<(listings q.cage.sign))
    ==
  ::
      [?(%feed %play %ask) *]  `this  ::  from earlier releases
      [?(%letter %ready %stance %listing) *]  `this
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
::  +fixed: a day or half a day ends at midnight, or noon as well, whoever is there. anything
::  shorter waits for somebody
++  fixed     |(=(~d1 every.hub) =(~h12 every.hub))
++  bell      ::  the first end of a day after `t`
  |=  t=@da
  ^-  @da
  =/  e  ?:(=(~h12 every.hub) ~h12 ~d1)
  =/  d  (add ~2026.1.1 (mul e +((div (sub (local t) ~2026.1.1) e))))
  (add d (behind (add d ~h6)))
::
::  a player's side
::
++  retry
  |=  g=ship
  `card`[%pass /retry/(scot %p g) %arvo %b %wait (add now.bowl ?:(=(main g) ~m5 ~m30))]
++  open-feed   |=(g=ship `card`[%pass /turn/(scot %p g) %agent [g %colony] %watch /v3/play/(scot %p our.bowl)])
++  open-list   `card`[%pass /list %agent [main %colony] %watch /v2/list]
++  open-about  |=(g=ship `card`[%pass /about/(scot %p g) %agent [g %colony] %watch /v1/about/(scot %p our.bowl)])
::  +feeds: listen to a host, if we aren't
++  feeds
  |=  g=ship
  ^-  (list card)
  %+  weld
    ?:  |(!=(main g) =(main our.bowl) (~(has by wex.bowl) [/list main %colony]))  ~
    ~[open-list]
  %+  weld
    ?:((~(has by wex.bowl) [/turn/(scot %p g) g %colony]) ~ ~[(open-feed g)])
  ?:((~(has by wex.bowl) [/about/(scot %p g) g %colony]) ~ ~[(open-about g)])
++  begin
  ^-  (quip card state-4)
  =/  a=(list card)  (zing (turn ~(tap in ~(key by seats)) feeds))
  =^  b  state  catch-up
  [(weld b a) state]
++  add-game
  |=  g=ship
  ^-  (quip card state-4)
  =.  invites  (~(del by invites) g)
  =.  deaf  (~(del in deaf) g)
  =^  b  state  ?.(=(our.bowl g) `state catch-up)
  =?  seats  !(~(has by seats) g)  (~(put by seats) g new-seat)
  [(weld b (feeds g)) state]
++  drop-game
  |=  g=ship
  ^-  (quip card state-4)
  ?:  (~(has by invites) g)  `state(invites (~(del by invites) g), deaf (~(put in deaf) g))
  ?:  |(=(main g) !(~(has by seats) g))  `state
  :_  state(seats (~(del by seats) g))
  :~  [%pass /turn/(scot %p g) %agent [g %colony] %leave ~]
      [%pass /about/(scot %p g) %agent [g %colony] %leave ~]
  ==
::  +take-letter: somebody asks us into their game. once each, and never again after a no
++  take-letter
  |=  =letter
  ^-  (quip card state-4)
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
  =/  slow  |(?=(~ about.s) (gte every.u.about.s ~h12))
  =/  now=[era=@ud day=@ud]  [era.v day.world.v]
  ::  the first we hear of a game isn't news
  ?:  |(=(told now) =(0 era.told) =(0 day.world.v) =(%none notify) ?=(~ was.v))  ~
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
    ?:  =(our.bowl who.u.won.w)  ~['You won. Open Colony to be in the next world']~
    ~[(call who.u.won.w) ' won the game. Open Colony to be in the next world']~
  =/  big=(list (list hark-content))
    %+  murn  today
    |=  n=news
    ^-  (unit (list hark-content))
    ?+  what.n  ~
      %fell   ?.(=(our.bowl who.n) ~ `~['Your colony fell to ' (call by.n)])
      %broke  ?.(=(our.bowl by.n) ~ `~[(call who.n) ' broke your pact. It holds for one more day'])
      %pact   ?.(|(=(our.bowl by.n) =(our.bowl who.n)) ~ `~['You have a pact with ' (call ?:(=(our.bowl by.n) who.n by.n))])
      %gift   ?.(=(our.bowl who.n) ~ `~[(call by.n) ' sent you ' (crip (a-co:co n.n)) ' energy'])
      %crew   ?.(=(our.bowl who.n) ~ `~[(call by.n) ' sent you ' (crip (a-co:co n.n)) ' ships'])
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
  =/  asks=(list (list hark-content))
    %+  murn  ~(tap by offers.w)
    |=  [[a=ship b=ship] n=@ud]
    ^-  (unit (list hark-content))
    ?:  |(!=(our.bowl b) (~(has by offers.u.was.v) [a b]))  ~
    `~[(call a) ' offers you a pact']
  =/  say=(list (list hark-content))  :(weld won big bonds asks day)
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
  ?:  (~(has in barred.hub) p)  |
  ?|  open.hub  =(our.bowl p)  (~(has in guests.hub) p)
      &(?=(^ w.hub) (~(has by ps.u.w.hub) p))
  ==
::  +away: living players who missed three days and haven't come back today
++  away
  ^-  (set ship)
  ?~  w.hub  ~
  %-  silt
  %+  skim  (players u.w.hub)
  |=  p=ship
  =/  x  (~(got by ps.u.w.hub) p)
  ?&  (gte day.u.w.hub (add 3 (max last.x born.x)))
      !(~(has in ready.hub) p)
      !(~(has by orders.hub) p)
  ==
::  +about-us: to everyone else, those who are away look done. they themselves can still say so
++  about-us
  |=  p=ship
  `about`[name.hub every.hub open.hub chat.hub ?~(w.hub 0 day.u.w.hub) (~(uni in ready.hub) (~(del in away) p))]
++  watchers
  ^-  (list [p=ship =path])
  (skim ~(val by sup.bowl) |=([p=ship =path] ?=([?(%v1 %v2 %v3) ?(%play %about) *] path)))
::  +tell-ready: who's done changed
++  tell-ready
  ^-  (list card)
  %+  murn  watchers
  |=  [p=ship =path]
  ?.(?=([%v1 %about *] path) ~ `(unit card)``[%give %fact ~[path] %colony-about !>((about-us p))])
::  +tell-all: the world, and what we say of it. whoever isn't let in any more has to go
++  tell-all
  ^-  (list card)
  %-  zing
  %+  turn  watchers
  |=  [p=ship =path]
  ^-  (list card)
  ?.  (allowed p)  [%give %kick ~[path] `p]~
  ?.  ?=([%v1 %about *] path)
    ?>  ?=(^ path)
    [%give %fact ~[path] %colony-tell !>((tell-of i.path p))]~
  :_  ~
  [%give %fact ~[path] %colony-about !>((about-us p))]
::  +start: a new world of our own
++  start
  ^-  state-4
  =/  w  (open ~)
  %=    state
      hub
    %=  hub
      era  +(era.hub)  w  `w  old  ~  orders  ~  log  [(moved *world w) ~]  timer  ~  ready  ~
      saves  ~  paused  |  keen  ~
      next  ?:(fixed (bell now.bowl) (add now.bowl every.hub))
    ==
  ==
++  stop
  ^-  (quip card state-4)
  :_  state(hub hub(w ~, old ~, orders ~, ready ~, guests ~, log ~, timer ~, saves ~, past ~, stances ~, barred ~, keen ~, paused |, listed *@da), seats (~(del by seats) our.bowl))
  =/  out  (turn watchers |=([p=ship =path] `card`[%give %kick ~[path] `p]))
  ?~  timer.hub  out
  [[%pass /midnight %arvo %b %rest u.timer.hub] out]
::  +deadline: the end that gives everyone a whole day, for a day that began early
++  deadline
  ^-  @da
  =/  n  (bell now.bowl)
  |-  ^-  @da
  ?:  (gte n (add now.bowl (sub every.hub ~h2)))  n
  $(n (bell n))
::  +all-ready: on ~nosfyl nobody can run ahead alone, before the others have come
++  all-ready
  ^-  ?
  =/  gone  away
  =/  l  (skip (players (need w.hub)) ~(has in gone))
  ?&  !=(~ l)
      !paused.hub
      |(!=(main our.bowl) (gth (lent l) 1))
      (levy l ~(has in ready.hub))
  ==
::  +turn-now: everyone's done, or the host doesn't want to wait
++  turn-now
  ^-  (quip card state-4)
  ?<  =(~ w.hub)
  ?:  paused.hub  `state
  =.  state  end-day
  =.  next.hub  ?:(fixed deadline (add now.bowl every.hub))
  =^  cards  state  catch-up
  [(weld cards tell-all) state]
::  +hurry: the host ends the day, whoever isn't done
++  hurry
  ^-  (quip card state-4)
  =?  state  !paused.hub  (rule %hurry our.bowl 0)
  turn-now
++  show
  |=  p=ship
  ^-  (list card)
  =/  l
    %+  murn  watchers
    |=([q=ship =path] ?.(&(=(p q) ?=([@ %play *] path)) ~ (some [i.path path])))
  %+  turn  l
  |=([v=@ta =path] `card`[%give %fact ~[path] %colony-tell !>((tell-of v p))])
::  +tell-of: whoever is still on an old release gets the world in the old shape
++  tell-of
  |=  [v=@ta p=ship]
  ^-  tell
  =/  x  (view-of p)
  ?:  =(%v3 v)  [%turn x]
  ?:  =(%v2 v)
    [%now ver.x era.x next.x (world-old world.x) (bind was.x world-old) mine.x in.x hall.x records.x stance.x paused.x]
  [%view ver.x 0 era.x next.x (world-down world.x) (bind was.x world-down) mine.x in.x (turn hall.x |=(c=champ `champ-1`[0 c])) records.x]
++  view-of
  |=  p=ship
  ^-  view
  =/  w  (need w.hub)
  =/  stance  (~(gut by stances.hub) p %none)
  :*  version:rules  era.hub  next.hub  (~(fog go:rules w) `p)
      ?~(old.hub ~ `(~(fog go:rules u.old.hub) `p))
      (~(gut by orders.hub) p ~)
      (lent (skim ~(tap in ~(key by orders.hub)) ~(is-live go:rules w)))  (scag 24 hall.hub)
      records.hub  stance  paused.hub  keen.hub
  ==
++  fresh  |=(who=(list ship) (begin:rules (end 5 (shax (jam [%colony eny.bowl now.bowl]))) len.hub cfg.hub who))
++  open   |=(who=(list ship) ~(fill go:rules (fresh who)))  ::  with rivals, if there's room
::  +catch-up: end every day that's over, tell everyone, and wait for the next midnight
::    a faster game waits for somebody to give orders, and never plays turns that nobody saw
++  catch-up
  ^-  (quip card state-4)
  ?:  |(=(~ w.hub) paused.hub)  `state
  =?  log.hub  =(~ log.hub)  [(moved *world (need w.hub)) ~]
  =/  was  next.hub
  =.  state
    ?.  fixed
      ?:  (gth next.hub now.bowl)  state
      =?  state  |(!=(~ orders.hub) !=(~ ready.hub) !=(~ won:(need w.hub)))  end-day
      state(next.hub (add now.bowl every.hub))
    |-  ^-  state-4
    ?:  (gth next.hub now.bowl)  state
    =.  state  end-day
    $(next.hub (bell next.hub))
  =/  set=(list card)
    ?:  =(timer.hub `next.hub)  ~
    =/  wait=card  [%pass /midnight %arvo %b %wait next.hub]
    ?~  timer.hub  ~[wait]
    ~[wait [%pass /midnight %arvo %b %rest u.timer.hub]]
  =.  timer.hub  `next.hub
  ?:  =(was next.hub)  [set state]
  =^  ad  state  announce
  [:(weld set tell-all ad) state]
::  +announce: our game on ~nosfyl's list, if anyone may join. at most twice a day
++  announce
  ^-  (quip card state-4)
  ?:  |(=(main our.bowl) =(~ w.hub))  `state
  ?.  open.hub  unlist
  ::  a game from before there was a list isn't on it until its host saves the settings again
  ?:  =(*@da listed.hub)  `state
  ?:  (lth now.bowl (add listed.hub ~h12))  `state
  =/  w  (need w.hub)
  :_  state(listed.hub now.bowl)
  [(to-main `ask`[%list name.hub every.hub (lent (players w)) day.w len.w])]~
++  unlist
  ^-  (quip card state-4)
  ?:  =(*@da listed.hub)  `state
  [[(to-main `ask`[%unlist ~])]~ state(listed.hub *@da)]
++  to-main  |=(=ask `card`[%pass /listing %agent [main %colony] %poke %colony-ask !>(ask)])
::  +again: when the day ends, after a pause or a step back
++  again
  ^-  (quip card state-4)
  =?  next.hub  (lte next.hub now.bowl)
    ?:(fixed deadline (add now.bowl every.hub))
  =^  cards  state  catch-up
  [(weld cards tell-all) state]
::  +set-up: how long a day lasts, from now on, and what the next world will be like. a world
::  that nobody is in yet is made again
++  set-up
  |=  [name=@t every=@dr len=@ud new=cfg]
  ^-  (quip card state-4)
  =.  name.hub  name
  ::  from and to, in one number
  =/  pair  |=([a=@ud b=@ud] (add (mul 1.000.000 a) b))
  =?  state  !=(len len.hub)  (rule %span our.bowl (pair len.hub len))
  =?  state  !=(every every.hub)  (rule %pace our.bowl (pair (div every.hub ~s1) (div every ~s1)))
  =/  had  cfg.hub
  ::  which of them changed, a bit for each
  =/  bits
    ;:  add
      ?:(=(size.new size.had) 0 1)
      ?:(&(=(rivals.new rivals.had) =(meek.new meek.had)) 0 2)
      ?:(&(=(purse.new purse.had) =(first.new first.had)) 0 4)
      ?:(=(siege.new siege.had) 0 8)
      ?:(&(=(ways.new ways.had) =(quorum.new quorum.had)) 0 16)
    ==
  =?  state  !=(0 bits)  (rule %terms our.bowl bits)
  =/  redo  &(?=(^ w.hub) |(!=(len len.hub) !=(0 bits)) (levy ~(tap by ps.u.w.hub) |=([p=ship *] (rival:rules p))))
  =.  len.hub  len
  =.  cfg.hub  new
  =/  was  every.hub
  =.  every.hub  every
  ::  a shorter day begins with this one, a longer one with the next
  =?  next.hub  (lth every was)  (min next.hub ?:(fixed (bell now.bowl) (add now.bowl every)))
  =?  hub  redo  renew
  =^  a  state  catch-up
  =^(b state announce [:(weld a tell-all b) state])
::  +renew: another world in place of one that hasn't begun
++  renew
  =/  w  (carry (need w.hub) (open ~))
  hub(w `w, old ~, log [(moved *world w) ~], orders ~, ready ~)
++  snapshot
  ^-  save
  [now.bowl era.hub next.hub w.hub old.hub orders.hub hall.hub log.hub records.hub]
::  +rewind: that night again. where we were is kept too
++  rewind
  |=  at=@da
  ^-  (quip card state-4)
  =/  l  (skim saves.hub |=(s=save =(at at.s)))
  ?~  l  `state
  =/  s  i.l
  =/  now  w.hub
  =/  era  era.hub
  =.  hub
    %=  hub
      saves  (scag 14 `(list save)`[snapshot saves.hub])
      era  era.s  next  next.s  w  w.s  old  old.s  orders  orders.s  hall  hall.s
      log  log.s  records  records.s  ready  ~
      ::  a world that hasn't ended after all isn't a past one
      past  (skim past.hub |=(r=relic (lien hall.s |=(c=champ =(c champ.r)))))
    ==
  =?  w.hub  &(?=(^ w.hub) ?=(^ now))
    ::  going back doesn't undo the record of what the host did, nor of this
    =/  to  day.u.w.hub
    =/  did  (skim news.u.now |=(n=news (ruled:rules what.n)))
    ::  in the same world ours is the whole record already
    =/  had  (skip news.u.w.hub |=(n=news &(=(era era.hub) (ruled:rules what.n))))
    `u.w.hub(news (weld (turn did |=(n=news n(day (min to day.n)))) had))
  =.  state  (rule %back our.bowl ?:(&(=(era era.hub) ?=(^ now)) +(day.u.now) 0))
  again
::  +rule: in the news, for everyone: what the host did to the game
++  rule
  |=  [what=@tas by=ship n=@ud]
  ^-  state-4
  ?~  w.hub  state
  state(w.hub `u.w.hub(news [[day.u.w.hub what our.bowl by n] news.u.w.hub]))
::  +carry: what the host did on a world's last day is told in the next one
++  carry
  |=  [from=world to=world]
  ^-  world
  to(news (turn (skim news.from |=(n=news &((ruled:rules what.n) =(day.n day.from)))) |=(n=news n(day day.to))))
::  +throw-out: their land is free again, and they can't come back until we say so
++  throw-out
  |=  p=ship
  ^-  (quip card state-4)
  ?:  =(our.bowl p)  `state
  =.  barred.hub  (~(put in barred.hub) p)
  =.  guests.hub  (~(del in guests.hub) p)
  =.  keen.hub  (~(del in keen.hub) p)
  =.  ads  (~(del by ads) p)
  =.  state  (rule %out p 0)
  =/  was  (need w.hub)
  ?.  (~(has by ps.was) p)  [tell-all state]
  =/  new  (~(withdraw go:rules (~(unbind go:rules was) p)) p)
  =.  ps.new  (~(run by ps.new) |=(x=player:rules ?.(=(to.x `p) x x(to ~))))
  =:  saves.hub    (scag 14 `(list save)`[snapshot saves.hub])
      w.hub        `new
      log.hub      [(moved was new) log.hub]
      ready.hub    (~(del in ready.hub) p)
      orders.hub   (~(del by orders.hub) p)
      stances.hub  (~(del by stances.hub) p)
    ==
  [tell-all state]
::  +end-day: everyone's orders at once. a world that's won, or has had its days, stands for one
::    more and then gives way to another
++  end-day
  ^-  state-4
  =/  w  (need w.hub)
  =.  saves.hub  (scag 14 `(list save)`[snapshot saves.hub])
  ::  whoever isn't here has left word, maybe. it doesn't count as being here
  =/  left=(map ship (list order))
    %-  malt
    %+  murn  (players w)
    |=  p=ship
    ^-  (unit [ship (list order)])
    =/  how  (~(gut by stances.hub) p %none)
    ?:  |(=(%none how) (~(has by orders.hub) p) (~(has in ready.hub) p))  ~
    `[p (~(auto go:rules w) p ?:(=(%defend how) %defend %grow))]
  =/  new  |(?=(^ won.w) &(!=(~ ps.w) (gte day.w len.w)))
  ::  a world waits for its first player
  =/  empty  (levy ~(tap by ps.w) |=([p=ship *] (rival:rules p)))
  =/  next=world  ?:(|(new empty) w (~(tick go:rules w) (~(uni by orders.hub) left)))
  =.  records.hub  (note w next)
  ::  saying you're done is being there, even with nothing to order
  =?  ps.next  !=(day.w day.next)
    %-  ~(urn by ps.next)
    |=  [p=ship x=player:rules]
    ^-  player:rules
    ?:  (~(has by left) p)  x(last last:(~(got by ps.w) p))
    ?:(&(=(0 dead.x) (~(has in ready.hub) p)) x(last day.next) x)
  =.  hub  hub(w `next, old `w, orders ~, ready ~, log ?:(=(day.w day.next) log.hub [(moved w next) log.hub]))
  ?.  new  state
  =/  go  ~(. go:rules next)
  =/  all  ~(tap by ps.next)
  =?  hall.hub  ?=(^ won.next)
    =/  top
      %+  sort  (turn all |=([p=ship *] [who=p score=(score:go p)]))
      |=([a=[who=ship n=@ud] b=[who=ship n=@ud]] ?:(=(n.a n.b) (az:rules who.a who.b) (gth n.a n.b)))
    [[era.hub who.u.won.next how.u.won.next day.u.won.next top] hall.hub]
  =?  past.hub  &(?=(^ won.next) ?=(^ hall.hub))
    %+  scag  24
    ^-  (list relic)
    :_  past.hub
    [i.hall.hub log.hub next(news ~, moves ~, pacts ~, offers ~, hold ~)]
  =.  records.hub  (finish next)
  ::  only whoever asked to be is in the new one
  =/  stay  (skim (sort ~(tap in keen.hub) az:rules) allowed)
  state(hub hub(era +(era.hub), w `(carry next (open stay)), old ~, log ~, keen ~))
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
        [%unbroken ?:(&(=(0 dead.x) =(siege.cfg.now hull.x) (lth hull.u.y siege.cfg.now)) 1 0)]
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
::  +finish: and what a whole game does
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
      games   +(games.r)
      wins    ?:(top +(wins.r) wins.r)
      best    (max best.r n)
      xp      :(add xp.r n ?:(top 200 0))
      medals  (medal medals.r ~[[%crown ?:(top 1 0)] [%survivor ?:(=(0 dead.x) 1 0)]])
    ==
  `[p r]
::
++  take-ask
  |=  =ask
  ^-  (quip card state-4)
  ?:  ?=(?(%list %unlist) -.ask)
    ?>  =(main our.bowl)
    ?>  (lte (met 3 src.bowl) 4)
    ?<  (~(has in barred.hub) src.bowl)
    =.  ads  (malt (skip ~(tap by ads) |=([p=ship l=listing] (lth (add at.l ~d3) now.bowl))))
    =.  ads
      ?:  ?=(%unlist -.ask)  (~(del by ads) src.bowl)
      ?>  &((lte (met 3 name.ask) 40) (lth ~(wyt by ads) 200))
      ?>  &(((sane %t) name.ask) (lte every.ask ~d1) (lth n.ask 1.000) (lte len.ask most-days) (lte day.ask len.ask))
      (~(put by ads) src.bowl [name.ask every.ask n.ask day.ask len.ask now.bowl])
    [[%give %fact ~[/v2/list] %colony-listings !>(ads)]~ state]
  ?<  =(~ w.hub)
  ?>  (can-play src.bowl)
  ?>  (allowed src.bowl)
  =^  cards  state  catch-up
  =/  w  (need w.hub)
  ?-    -.ask
      %stance
    =.  stances.hub  ?:(=(%none how.ask) (~(del by stances.hub) src.bowl) (~(put by stances.hub) src.bowl how.ask))
    [(weld cards (show src.bowl)) state]
  ::
      %join
    ::  this one is over: they'd like to be in the next, or not after all
    ?:  !=(~ won.w)
      =/  had  (~(has in keen.hub) src.bowl)
      ?>  |(had (lth ~(wyt in keen.hub) 150))
      =.  keen.hub  ?:(had (~(del in keen.hub) src.bowl) (~(put in keen.hub) src.bowl))
      [(weld cards tell-all) state]
    ?<  (~(has by ps.w) src.bowl)
    ?>  (lth ~(wyt by ps.w) 150)
    =/  new  (~(join go:rules w) src.bowl)
    =.  log.hub  [(moved w new) log.hub]
    =.  w.hub  `new
    [(weld cards tell-all) state]
  ::
      %orders
    ?>  &(=(era.hub era.ask) =(day.w day.ask) =(~ won.w))
    ?>  (~(has by ps.w) src.bowl)  ::  the fallen vote for the comets
    ?>  (lte (lent l.ask) most-orders:rules)
    =/  back  (~(has in away) src.bowl)
    =.  orders.hub
      ?:  =(~ l.ask)  (~(del by orders.hub) src.bowl)
      (~(put by orders.hub) src.bowl l.ask)
    ::  they weren't done after all, or have come back
    =/  was  |((~(has in ready.hub) src.bowl) back)
    =.  ready.hub  (~(del in ready.hub) src.bowl)
    [:(weld cards ?:(was tell-ready ~) (show src.bowl)) state]
  ::
      %ready
    ?>  &(=(era.hub era.ask) =(day.w day.ask) =(~ won.w))
    ?>  (lien (players w) |=(p=ship =(p src.bowl)))
    =.  ready.hub  ?:(on.ask (~(put in ready.hub) src.bowl) (~(del in ready.hub) src.bowl))
    ?.  all-ready  [(weld cards tell-ready) state]
    =^  more  state  turn-now
    [(weld cards more) state]
  ==
::
++  handle
  |=  [eyre-id=@ta req=inbound-request:eyre]
  ^-  (quip card state-4)
  =/  give
    |=  p=simple-payload:http
    (give-simple-payload:app:server eyre-id (~(send etag bowl req) p))
  =/  rl    (parse-request-line:server url.request.req)
  =*  method  method.request.req
  ?:  ?=([%colony *] site.rl)
    ?.  ?=(?(%'GET' %'HEAD') method)  [(give (fail 405 'no')) state]
    ?:  ?=([[%map ~] [~ %json]] [t.site.rl ext.rl])
      [(give (json-response:gen:server public-json)) state]
    ?:  ?=([[%past ~] [~ %json]] [t.site.rl ext.rl])
      [(give (json-response:gen:server past-json)) state]
    =/  rest  t.site.rl
    ?:  &(?=([%past @ ~] rest) =([~ %json] ext.rl))
      [(give (json-response:gen:server (relic-json (fall (rush i.t.rest dem) 0)))) state]
    ?:  ?=([[%nights ~] [~ %json]] [t.site.rl ext.rl])
      [(give (json-response:gen:server nights-json)) state]
    =/  =path  ?:(?=([~ *] [t.site.rl ext.rl]) /web/public/html (asset t.site.rl ext.rl))
    ?~  path  [(give not-found:gen:server) state]
    [(give (file path)) state]
  =/  site=(list @t)  ?.(?=([%apps %colony *] site.rl) ~ t.t.site.rl)
  =?  site  ?=([%$ ~] site)  ~  ::  /apps/colony/ is the front page too (Glurff asks for it)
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
    [(send g [%orders (num 'era') (num 'day') u.l]) (give ok)]
  ::
      %ready
    :_  state
    =/  on  =([~ %b &] (~(get by p.u.jon) 'on'))
    :_  (give ok)
    [%pass /ready/(scot %p g) %agent [g %colony] %poke %colony-ask !>(`ask`[%ready (num 'era') (num 'day') on])]
  ::
      %stance
    =/  how  (str 'how')
    ?.  ?=(stance how)  [(give (fail 400 'none, grow or defend')) state]
    :_  state
    [[%pass /stance/(scot %p g) %agent [g %colony] %poke %colony-ask !>(`ask`[%stance how])] (give ok)]
  ::
      ::  the host's own: for when something goes wrong
      %tool
    ?:  =(~ w.hub)  [(give (fail 400 'no game here')) state]
    =/  do  (str 'do')
    =^  cards  state
      ?:  =('pause' do)  =?(state !paused.hub (rule %pause our.bowl 0) =.(paused.hub & [tell-all state]))
      ?:  =('resume' do)  =?(state paused.hub (rule %resume our.bowl 0) =.(paused.hub | again))
      ?:  =('rewind' do)  (rewind (fall (slaw %da (str 'at')) *@da))
      ?~  who  `state
      ?:  =('remove' do)  (throw-out u.who)
      ?:  &(=('welcome' do) (~(has in barred.hub) u.who))
        =.  state  (rule %let u.who 0)
        =.  barred.hub  (~(del in barred.hub) u.who)
        [tell-all state]
      `state
    [(weld cards (give ok)) state]
  ::
      %games
    ?~  who  [(give (fail 400 'no such ship')) state]
    ?:  &(=('add' (str 'do')) !(~(has by seats) u.who) (gte ~(wyt by seats) 12))
      [(give (fail 400 'twelve games is the most')) state]
    =^  cards  state  ?:(=('add' (str 'do')) (add-game u.who) (drop-game u.who))
    [(weld cards (give ok)) state]
  ::
      ?(%host %stop %turn %guest)
    ::  ~nosfyl's is everybody's: no door
    ?:  &(=(main our.bowl) !=(%host i.t.site))  [(give (fail 403 'not this one')) state]
    ?:  (gth (met 3 our.bowl) 4)  [(give (fail 403 'planets, stars and galaxies only')) state]
    ?:  &(=(~ w.hub) !=(%host i.t.site))  [(give (fail 400 'no game here')) state]
    ?:  &(=(%host i.t.site) =(~ w.hub) =('' (str 'name')))  [(give (fail 400 'it needs a name')) state]
    =^  cards  state
      ?-    i.t.site
          %stop  =^(a state unlist =^(b state stop [(weld a b) state]))
          %turn  hurry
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
        ::  a day is five minutes at least and one of ours at most
        =/  day  (num 'every')
        =/  every=@dr  ?:(=(0 day) every.hub (max ~m5 (min ~d1 (mul ~s1 day))))
        =?  every  =(0 every)  ~d1
        =/  days  (num 'len')
        =/  len  ?:(=(0 days) len.hub (max least-days (min most-days days)))
        =?  len  =(0 len)  usual
        =/  new  (de-cfg:js p.u.jon ?:(=(*cfg cfg.hub) usual:rules cfg.hub))
        =/  name  (end [3 40] ?:((~(has by p.u.jon) 'name') (str 'name') name.hub))
        =/  door  (~(get by p.u.jon) 'open')
        =/  open  ?:(=(main our.bowl) & ?:(?=([~ %b *] door) p.u.door open.hub))
        =?  state  !=(open open.hub)  (rule %door our.bowl ?:(open 1 0))
        =?  hub  !=(main our.bowl)
          %=  hub
            chat    ?.((~(has by p.u.jon) 'chat') chat.hub (end [3 200] (str 'chat')))
            open    open
            listed  ?.(open listed.hub (add *@da ~s1))
          ==
        ?:  !=(~ w.hub)  (set-up name every len new)
        =.  hub  hub(name name, every every, len len, cfg new)
        =.  state  start
        =^(a state (add-game our.bowl) =^(b state announce [(weld a b) state]))
      ==
    [(weld cards (give ok)) state]
  ::
      %notify
    =/  v  (~(get by p.u.jon) 'on')
    ?.  ?=([~ %s ?(%all %some %none)] v)  [(give (fail 400 'all, some or none')) state]
    [(give ok) state(notify p.u.v)]
  ::
      %replay
    =/  w  %-  begin:rules
      :^  (num 'seed')  ?:(=(0 (num 'len')) usual (num 'len'))
        =/  c  (~(get by p.u.jon) 'cfg')
        ?.  ?=([~ %o *] c)  usual:rules
        =/  e  (~(get by p.u.c) 'earn')
        =/  new  (de-cfg:js p.u.c usual:rules)
        new(earn ?.(?=([~ %n *] e) 0 (fall (rush p.u.e dem) 0)))
      ~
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
      =/  next  (~(tick go:rules w) orders)
      $(ds t.ds, was `w, w next, log [(moved w next) log])
    ?.  &(=([~ %b &] (~(get by p.u.jon) 'keep')) ?=(^ w.hub) !=(main our.bowl))
      [(give (json-response:gen:server (en-world:js w.done))) state]
    =.  news.w.done  [[day.w.done %swap our.bowl our.bowl 0] news.w.done]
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
      :~  ['day' (numb day.world.v)]  ['len' (numb len.world.v)]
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
      :-  'list'
      :-  %a
      %+  murn  ~(tap by ads)
      |=  [p=@p l=listing]
      ?:  |(=(our.bowl p) (~(has by seats) p) (lth (add at.l ~d3) now.bowl))  ~
      `(pairs ~[['host' s+(scot %p p)] ['name' s+name.l] ['every' (secs every.l)] ['n' (numb n.l)] ['day' (numb day.l)] ['len' (numb len.l)]])
      :-  'tools'
      ?:  |(?=(~ w.hub) !=(our.bowl g))  ~
      %-  pairs
      :~  ['paused' b+paused.hub]
          ['barred' a+(turn (sort ~(tap in barred.hub) az:rules) |=(p=@p s+(scot %p p)))]
          :-  'saves'
          a+(turn saves.hub |=(s=save (pairs ~[['at' s+(scot %da at.s)] ['day' (numb ?~(w.s 0 day.u.w.s))] ['ago' (secs (sub now.bowl at.s))]])))
      ==
      :-  'hub'
      ?:  ?=(~ w.hub)  ~
      %-  pairs
      :~  ['name' s+name.hub]  ['every' (secs every.hub)]  ['len' (numb len.hub)]  ['open' b+open.hub]  ['chat' s+chat.hub]
          ['cfg' (en-cfg:js cfg.hub)]
          ['guests' a+(turn (sort ~(tap in guests.hub) az:rules) |=(p=@p s+(scot %p p)))]
      ==
      ?~  view  ~
      =*  v  u.view
      :~  ['ver' (numb ver.v)]  ['era' (numb era.v)]
          ['left' (left next.v)]
          ['world' (en-world:js world.v)]
          ['was' ?~(was.v ~ (en-world:js u.was.v))]
          ['records' (en-records:js records.v)]
          ['mine' a+(turn mine.v en-order:js)]
          ['in' (numb in.v)]
          ['stance' s+stance.v]
          ['paused' b+paused.v]
          ['keen' a+(turn (sort ~(tap in keen.v) az:rules) |=(p=@p s+(scot %p p)))]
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
      ['era' (numb era.hub)]
      ['left' (left next.hub)]
      ['world' ?~(old.hub ~ (en-world:js (~(fog go:rules u.old.hub) ~)))]
      ['records' (en-records:js records.hub)]
      ['hall' a+(turn (scag 24 hall.hub) en-champ:js)]
  ==
++  past-json
  ^-  json
  ?.  open.hub  a+~
  a+(turn past.hub |=(r=relic (pairs:enjs:format ~[['champ' (en-champ:js champ.r)]])))
++  relic-json
  |=  n=@ud
  ^-  json
  =/  l  ?.(open.hub ~ (skim past.hub |=(r=relic =(n era.champ.r))))
  ?~  l  ~
  %-  pairs:enjs:format
  :~  ['champ' (en-champ:js champ.i.l)]
      ['world' (en-world:js world.i.l)]
      ['nights' a+(turn (flop log.i.l) en-change:js)]
  ==
++  nights-json
  ^-  json
  ?.  &(?=(^ w.hub) open.hub)  ~
  =/  day  day.u.w.hub
  [%a (turn (flop (skim log.hub |=(c=change (lth day.c day)))) en-change:js)]
--
