::  colony: a civilization of ships. one turn a day, and a new world every month
::
::    the host (~nosfyl) keeps the world. everyone else's ship holds only what that player
::    may see, and sends the day's orders. days end at midnight, us central time.
::
::      GET   /apps/colony/api/state     what we know, and our orders for tonight
::      POST  /apps/colony/api/join      {}
::      POST  /apps/colony/api/orders    {y, m, day, l: [order]}   all of them, each time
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
::    for development, any ship can be the host:       :colony [%host ~nec]
::    and the host can end the day now:                :colony [%tick ~]
::    or many, and let the calendar go on:             :colony [%skip 30]
::
/-  *colony
/+  default-agent, dbug, server, rules=colony, js=colony-json
|%
::  view: the last the host told us
::  sent: what became of our last orders
::  told: the last day we notified about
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
--
::
%-  agent:dbug
=|  state-1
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
  =.  host  ~nosfyl
  =.  sent  %none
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
  ::  before the first release a saved world of another shape is just begun again
  =/  old  (mule |.(!<(state-1 vase)))
  =.  state
    ?:  ?=(%& -.old)  p.old
    state(host host:!<([@ host=ship *] vase), sent %none)
  =^  cards  state  begin:hc
  [cards this]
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
      %noun
    ?>  =(our src):bowl
    =+  !<(cmd=$%([%host who=ship] [%tick ~] [%skip n=@ud]) vase)
    ?-    -.cmd
        %tick
      ?>  =(our.bowl host)
      =.  state  end-day:hc
      [tell-all:hc this]
    ::  as if that many days had passed. only for development: there's no way back
        %skip
      ?>  &(=(our.bowl host) !=(~nosfyl our.bowl))
      =.  state
        |-  ^-  state-1
        ?:  =(0 n.cmd)  state
        =.  state  end-day:hc
        $(n.cmd (dec n.cmd), next.hub (midnight:hc next.hub))
      [tell-all:hc this]
    ::
        %host
      =/  bye=card  [%pass /feed %agent [host %colony] %leave ~]
      =.  state  state(host who.cmd, view ~, sent %none)
      =^  cards  state  begin:hc
      [[bye cards] this]
    ==
  ==
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?:  ?=([%http-response @ ~] path)  `this
  ?.  ?=([%v1 %play @ ~] path)  (on-watch:def path)
  ?>  =(our.bowl host)
  ?>  =(src.bowl (slav %p i.t.t.path))
  =^  cards  state  catch-up:hc
  [(snoc cards (show:hc src.bowl)) this]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%feed ~]
    ?-    -.sign
        %poke-ack   `this
        %watch-ack  ?~(p.sign `this [~[retry:hc] this])
        %kick       [~[open-feed:hc] this]
        %fact
      ?.  =(src.bowl host)  `this
      ?.  ?=(%colony-tell p.cage.sign)  `this
      =/  new  view:!<(tell q.cage.sign)
      =/  cards=(list card)  (news-cards:hc new)
      =.  told  [y.new m.new day.world.new]
      [cards this(view `new)]
    ==
  ::
      [%ask ~]
    ?.  ?=(%poke-ack -.sign)  `this
    `this(sent ?~(p.sign %in %no))
  ::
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
      [%retry ~]
    ?:  (~(has by wex.bowl) [/feed host %colony])  `this
    [~[open-feed:hc] this]
  ::
      [%midnight ~]
    ?.  =(our.bowl host)  `this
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
++  retry      `card`[%pass /retry %arvo %b %wait (add now.bowl ~m5)]
++  open-feed  `card`[%pass /feed %agent [host %colony] %watch /v1/play/(scot %p our.bowl)]
++  begin
  ^-  (quip card state-1)
  =/  a=(list card)  ?:((~(has by wex.bowl) [/feed host %colony]) ~ ~[open-feed])
  =^  b  state  ?.(=(our.bowl host) `state catch-up)
  [(weld b a) state]
++  send  |=(=ask `card`[%pass /ask %agent [host %colony] %poke %colony-ask !>(ask)])
::  +news-cards: what's worth telling us about a night, as notifications
++  news-cards
  |=  v=^view
  ^-  (list card)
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
    ?.  &(=(%all notify) =(0 dead.u.me) ?=(~ won))  ~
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
  (zing (turn :(weld won big bonds day) yarn))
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
++  show
  |=  p=ship
  ^-  card
  [%give %fact ~[/v1/play/(scot %p p)] %colony-tell !>(`tell`[%view (view-of p)])]
++  tell-all
  ^-  (list card)
  %+  turn  ~(tap in (silt (murn ~(val by sup.bowl) |=([p=ship =path] ?.(?=([%v1 %play *] path) ~ `p)))))
  show
++  view-of
  |=  p=ship
  ^-  ^view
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
++  catch-up
  ^-  (quip card state-1)
  =?  hub  ?=(~ w.hub)
    =/  d  (yore (local now.bowl))
    hub(y y.d, m m.d, next (midnight now.bowl), w `(open ~))
  =?  log.hub  &(=(~ log.hub) ?=(^ w.hub))  [(moved *world u.w.hub) ~]
  =/  was  next.hub
  =.  state
    |-  ^-  state-1
    ?:  (gth next.hub now.bowl)  state
    =.  state  end-day
    $(next.hub (midnight next.hub))
  =/  set=(list card)
    ?:  &(?=(^ timer.hub) =(u.timer.hub next.hub))  ~
    [%pass /midnight %arvo %b %wait next.hub]~
  =.  timer.hub  `next.hub
  [?:(=(was next.hub) set (weld set tell-all)) state]
::  +end-day: everyone's orders at once. on the first of a month the world starts again
++  end-day
  ^-  state-1
  =/  w  (need w.hub)
  =/  d  (yore (local next.hub))
  =/  new  !=(m.d m.hub)
  =/  next=world  ?:(|(?=(^ won.w) =(~ ps.w)) w (~(tick go:rules w) orders.hub new))
  =.  records.hub  (note w next)
  =.  hub  hub(w `next, old `w, orders ~, log ?:(=(day.w day.next) log.hub [(moved w next) log.hub]))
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
  state(hub hub(y y.d, m m.d, w `(open (sort stay az:rules)), old ~, log ~))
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
  ^-  (quip card state-1)
  ?>  =(our.bowl host)
  ?>  (can-play src.bowl)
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
    [(snoc cards (show src.bowl)) state]
  ==
::
++  handle
  |=  [eyre-id=@ta req=inbound-request:eyre]
  ^-  (quip card state-1)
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
  ?:  ?=(%state i.t.site)  [(give (json-response:gen:server state-json)) state]
  ?.  ?=(%'POST' method)  [(give (fail 405 'no')) state]
  =/  jon=(unit json)  ?~(body.request.req ~ (de:json:html q.u.body.request.req))
  ?.  ?=([~ %o *] jon)  [(give (fail 400 'bad request')) state]
  =/  num  |=(k=@t `@ud`=/(v (~(get by p.u.jon) k) ?:(?=([~ %n *] v) (fall (rush p.u.v dem) 0) 0)))
  ?+    i.t.site  [(give not-found:gen:server) state]
      %join
    ?.  (can-play our.bowl)  [(give (fail 403 'planets, stars and galaxies only')) state]
    =.  sent  %wait
    [[(send [%join ~]) (give ok)] state]
  ::
      %orders
    =/  l  (de-orders:js (~(gut by p.u.jon) 'l' ~))
    ?~  l  [(give (fail 400 'bad orders')) state]
    =.  sent  %wait
    [[(send [%orders (num 'y') (num 'm') (num 'day') u.l]) (give ok)] state]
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
    ?.  &(=([~ %b &] (~(get by p.u.jon) 'keep')) =(our.bowl host) !=(~nosfyl our.bowl))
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
++  state-json
  ^-  json
  =,  enjs:format
  %-  pairs
  :*  ['ship' s+(scot %p our.bowl)]
      ['host' s+(scot %p host)]
      ['sent' s+sent]
      ['can' b+(can-play our.bowl)]
      ['notify' s+notify]
      ['rules' (numb version:rules)]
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
  ?.  =(our.bowl host)  (pairs ~[['host' s+(scot %p host)]])
  %-  pairs
  :~  ['host' s+(scot %p host)]
      ['y' (numb y.hub)]  ['m' (numb m.hub)]
      ['left' (left next.hub)]
      ['world' ?~(old.hub ~ (en-world:js (~(fog go:rules u.old.hub) ~)))]
      ['records' (en-records:js records.hub)]
      ['hall' a+(turn (scag 24 hall.hub) en-champ:js)]
  ==
++  month-json
  ^-  json
  ?.  =(our.bowl host)  ~
  =/  day  ?~(w.hub 0 day.u.w.hub)
  [%a (turn (flop (skim log.hub |=(c=change (lth day.c day)))) en-change:js)]
--
