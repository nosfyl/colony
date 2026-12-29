::  the rules of %colony. pure: a seed, who joined when, and each day's orders always give
::  the same world
::
::    desk/web/engine.js is the same rules in javascript, for the page, for balancing and for
::    checking this file (tools/parity.mjs). change both together.
::
/-  *colony
|%
::  goes up whenever the same orders would play out differently
++  version  3
++  start    420
++  safe     3
++  cycles   5
++  bank     10
++  reach    3
++  hold-for  3
++  min-r    7
++  apart    5
++  most-orders  24
::  what a host who sets nothing gets. engine.js says what each is
++  usual
  ^-  cfg
  [34 4 & 160 10 2 4 (silt `(list @tas)`~[%freeze %network %senate]) 0]
::  and what every world went by until 0.2.2
++  before
  ^-  cfg
  [34 4 | 100 5 3 3 (silt `(list @tas)`~[%freeze %network %senate]) 100]
::  a short game earns faster, so that it gets as far
++  earning  |=(len=@ud (min 200 (max 100 (div 3.000 len))))
::  colonies the host plays, so a small world isn't an empty one. they can't win, and make
::  way as people come. the names belong to nobody
++  rivals
  ^-  (list ship)
  (turn (gulf 1 6) |=(i=@ud `@p`(add (bex 126) (mul i 1.234.567))))
++  names   `(list @t)`~['Vesper' 'Cinder' 'Quill' 'Halcyon' 'Moth' 'Ansible']
::  +ruled: news of what the host did to the game, not of the game itself
++  ruled  |=(what=@tas ?=(?(%pace %span %door %pause %resume %back %out %let %hurry %swap %terms) what))
++  rival   |=(p=ship (lien rivals |=(x=ship =(x p))))
++  worth   |=(t=@tas ?+(t 0 %galaxy 8, %vein 3, %array 3, %ridge 2, %plain 1))
++  yield
  |=  t=@tas
  ^-  [e=@ud d=@ud]
  ?+  t  [0 0]
    %plain   [1 0]
    %vein    [3 0]
    %array   [0 3]
    %ridge   [1 1]
    %galaxy  [4 4]
  ==
++  claim-cost  |=(n=@ud (add 5 (div n 2)))
++  moon-cost   |=(m=@ud (add 40 (mul 25 m)))
++  grow-cost   |=([hub=@tas l=@ud] (mul l ?:(=(%home hub) 45 35)))
++  most        |=(hub=@tas ?:(=(%home hub) 5 3))
++  upkeep      |=([n=@ud s=@ud] :(add (div (mul n n) 70) (div (mul s s) 900) (div s 4)))
++  tech-cost   |=(k=@ud (add 2 (div (sub 420 k) 80)))
++  wall        |=([hub=@tas l=@ud] ?+(hub 1 %home (mul 12 l), %moon (mul 10 l)))
++  muster-max  |=(l=@ud (add 8 (mul 6 l)))
++  share       |=(n=@ud (add 2 (div 140 n)))                  ::  percent of the land that wins
++  seats                                                 ::  votes that win
  |=([q=@ud n=@ud] (max q (sub (add q (div (add 99 (mul 34 n)) 100)) 3)))
++  vanes
  ^-  (list [k=@ud a=@tas b=@tas])
  ~[[350 %behn %ames] [280 %clay %gall] [210 %eyre %dill] [140 %iris %jael] [70 %khan %lick]]
::
++  sub0  |=([a=@ud b=@ud] ?:((gth b a) 0 (sub a b)))
++  diff  |=([a=@ud b=@ud] ?:((gth b a) (sub b a) (sub a b)))
++  root  |=(n=@ud `@ud`p:(sqt n))
++  blend
  |=  [a=@ b=@]
  ^-  @
  =/  im  |=([x=@ y=@] (end 5 (mul x y)))
  =/  h  (mix (im (mix (end 5 a) 0x9e37.79b9) 0x85eb.ca6b) (im (add b 0x7f4a.7c15) 0xc2b2.ae35))
  =.  h  (im (mix h (rsh [0 15] h)) 0x2c1b.3c6d)
  =.  h  (im (mix h (rsh [0 12] h)) 0x297a.2d39)
  (mix h (rsh [0 15] h))
++  hash
  |=  p=ship
  ^-  @
  =/  h  2.166.136.261
  =/  t  (trip (scot %p p))
  |-  ^-  @
  ?~  t  h
  $(t t.t, h (end 5 (mul (mix h i.t) 16.777.619)))
::  by name, as text
++  az  |=([a=ship b=ship] ?:(=(a b) | (aor (scot %p a) (scot %p b))))
++  pair  |=([a=ship b=ship] ?:((az a b) [a b] [b a]))
++  dist
  |=  [a=spot b=spot]
  ^-  @ud
  =/  [q=@ud r=@ud]  (dvr a 1.000)
  =/  [x=@ud y=@ud]  (dvr b 1.000)
  :(max (diff q x) (diff r y) (diff (add q r) (add x y)))
++  near
  |=  k=spot
  ^-  (list spot)
  ~[(add k 1.000) (add k 999) (dec k) (sub k 1.000) (sub k 999) (add k 1)]
++  total  |=(f=fleet (~(rep by f) |=([[p=ship n=@ud] a=@ud] (add n a))))
::
++  begin
  |=  [seed=@ud len=@ud =cfg who=(list ship)]
  ^-  world
  =|  w=world
  =:  seed.w  seed
      len.w   len
      cfg.w   cfg(earn ?:(=(0 earn.cfg) (earning len) earn.cfg))
    ==
  =.  r.w  min-r
  =/  d  0
  =.  w
    |-  ^-  world
    ?:  (gth d r.w)  w
    $(d +(d), w (~(ring go w) d))
  |-  ^-  world
  ?~  who  w
  $(who t.who, w (~(join go w) i.who))
::
++  go
  |_  w=world
  ++  dice  |=([a=@ b=@ n=@ud] `@ud`(mod (blend (blend seed.w a) b) n))
  ++  pl    |=(p=ship (~(got by ps.w) p))
  ++  put   |=([p=ship x=player] w(ps (~(put by ps.w) p x)))
  ++  at    |=(k=spot `fleet`(~(gut by fl.w) k ~))
  ++  tell  |=([what=@tas who=ship by=ship n=@ud] w(news [[day.w what who by n] news.w]))
  ++  live
    ^-  (list ship)
    (sort (murn ~(tap by ps.w) |=([p=ship x=player] ?.(=(0 dead.x) ~ `p))) az)
  ++  is-live
    |=  p=ship
    =/  x  (~(get by ps.w) p)
    &(?=(^ x) =(0 dead.u.x))
  ++  mine
    |=  p=ship
    ^-  (list [k=spot h=hex])
    (skim ~(tap by hex.w) |=([k=spot h=hex] =(o.h `p)))
  ++  hubs    |=(p=ship (skim (mine p) |=([k=spot h=hex] !=(%no hub.h))))
  ++  fleets  |=(p=ship (~(rep by fl.w) |=([[k=spot f=fleet] a=@ud] (add a (~(gut by f) p 0)))))
  ++  has     |=([p=ship v=@tas] (lien vanes:(pl p) |=(x=@tas =(x v))))
  ++  lord
    |=  p=ship
    ^-  ship
    =/  t  to:(pl p)
    ?~  t  p
    ?:((is-live u.t) u.t p)
  ++  friends  |=([a=ship b=ship] |(=(a b) =((lord a) (lord b))))
  ::  a pact: neither attacks the other's land
  ++  pact     |=([a=ship b=ship] &(!=(a b) (gth (~(gut by pacts.w) (pair a b) 0) day.w)))
  ++  loose    |=(p=ship (gth (~(gut by pacts.w) [p p] 0) day.w))  ::  broke one
  ++  pacts-of
    |=  p=ship
    (lent (skim ~(tap by pacts.w) |=([[a=ship b=ship] n=@ud] &(!=(a b) |(=(a p) =(b p)) (gth n day.w)))))
  ++  under    |=(p=ship (skim live |=(x=ship &(!=(x p) =(`p to:(pl x))))))
  ++  due
    |=  p=ship
    ^-  (unit [a=@tas b=@tas])
    =/  x  (pl p)
    =/  l  (slag (lent vanes.x) vanes)
    ?~  l  ~
    ?.((lte k.x k.i.l) ~ `[a.i.l b.i.l])
  ::  +ring: the land d from the middle
  ++  ring
    |=  d=@ud
    ^-  world
    =/  lo  (sub 500 d)
    =/  hi  (add 500 d)
    =/  q  lo
    |-  ^-  world
    ?:  (gth q hi)  w
    =.  w
      =/  r  lo
      |-  ^-  world
      ?:  (gth r hi)  w
      =?  hex.w  =(d :(max (diff q 500) (diff r 500) (diff (add q r) 1.000)))
        =/  x  (dice q r 100)
        =/  t=@tas
          ?:  (lth x 48)  %plain
          ?:  (lth x 63)  %vein
          ?:  (lth x 78)  %array
          ?:  (lth x 88)  %ridge
          ?:((lth x 90) %galaxy %dark)
        (~(put by hex.w) (add (mul 1.000 q) r) [t ~ %no 0])
      $(r +(r))
    $(q +(q))
  ++  people  (skip live rival)
  ++  withdraw
    |=  p=ship
    ^-  world
    %=    w
        ps  (~(del by ps.w) p)
        hex
      %-  malt
      %+  turn  ~(tap by hex.w)
      |=([k=spot h=hex] ^-([spot hex] [k ?.(=(o.h `p) h h(o ~, hub %no, l 0))]))
        fl
      %-  malt
      %+  murn  ~(tap by fl.w)
      |=([k=spot f=fleet] =/(g=fleet (~(del by f) p) ?:(=(~ g) ~ `[k g])))
    ==
  ++  fill
    ^-  world
    =/  rs  (scag rivals.cfg.w rivals)
    |-  ^-  world
    ?~  rs  w
    =?  w  &((lth (lent live) 6) !(~(has by ps.w) i.rs))  (join i.rs)
    $(rs t.rs)
  ::  +join: a place with room round it. no room: the world gets bigger
  ++  join
    |=  p=ship
    ^-  world
    =.  w
      ?:  |((rival p) (lth (lent live) 6))  w
      =/  rs
        %+  sort  (skim live rival)
        |=([a=ship b=ship] =/([x=@ud y=@ud] [(score a) (score b)] ?:(=(x y) (az a b) (lth x y))))
      ?~(rs w (withdraw i.rs))
    =.  w
      |-  ^-  world
      ?:  (gte +((mul 3 (mul r.w +(r.w)))) (mul size.cfg.w +((lent live))))  w
      =.  r.w  +(r.w)
      $(w (ring r.w))
    =/  homes=(list spot)  (turn live |=(x=ship home:(pl x)))
    =/  find
      |=  w=world
      ^-  (unit spot)
      =/  ks  ~(tap by hex.w)
      =|  [best=(unit spot) top=@ud]
      |-  ^-  (unit spot)
      ?~  ks  best
      =/  [k=spot h=hex]  i.ks
      ?:  |(?=(^ o.h) =(%dark t.h) (~(has by comets.w) k) (~(has by fl.w) k))  $(ks t.ks)
      =/  ns  (turn (near k) |=(n=spot (~(get by hex.w) n)))
      ?:  (lien ns |=(n=(unit hex) |(?=(~ n) ?=(^ o.u.n))))  $(ks t.ks)
      ?:  (lth (lent (skip ns |=(n=(unit hex) =(%dark t:(need n))))) 4)  $(ks t.ks)
      =/  d  ?~(homes 9 (roll `(list spot)`homes |=([x=spot a=_99.999] (min a (dist x k)))))
      ?:  (lth d apart)  $(ks t.ks)
      =/  s  (add (mul 1.000 (min d 7)) (dice (add day.w 77) k 1.000))
      ?:  |(?=(~ best) (gth s top) &(=(s top) (lth k u.best)))  $(ks t.ks, best `k, top s)
      $(ks t.ks)
    =/  tries  0
    =^  best=spot  w
      |-  ^-  [spot world]
      =/  b  (find w)
      ?^  b  [u.b w]
      ?>  (lth tries 6)
      =.  r.w  +(r.w)
      $(tries +(tries), w (ring r.w))
    =/  l  live
    =/  avg  ?~(l start (div (roll `(list ship)`l |=([x=ship a=@ud] (add a k:(pl x)))) (lent l)))
    =/  d  day.w
    =/  x=player
      :*  best  (add purse.cfg.w (mul 35 d))  ?:(=(0 d) start (min start (add avg 5)))  0  first.cfg.w  siege.cfg.w  0
          d  (add d safe)  ~  ~  d  0
      ==
    =.  w  (put p x)
    =.  hex.w  (~(put by hex.w) best [%plain `p %home +((div d 10))])
    ::  someone who comes late gets land like someone who has been here a while
    =/  want  (add 6 d)
    =/  edge=(list spot)  ~[best]
    =/  got  0
    =.  w
      |-  ^-  world
      ?:  |(?=(~ edge) (gte got want))  w
      =/  try=(list spot)  (zing (turn `(list spot)`edge near))
      =|  next=(list spot)
      |-  ^-  world
      ?~  try  ^$(edge (flop next))
      =/  h  (~(get by hex.w) i.try)
      ?.  ?&  ?=(^ h)  ?=(~ o.u.h)  !=(%dark t.u.h)  (lth got want)
              !(~(has by comets.w) i.try)  !(~(has by fl.w) i.try)
          ==
        $(try t.try)
      $(try t.try, got +(got), next [i.try next], hex.w (~(put by hex.w) i.try u.h(o `p)))
    w(fl (~(put by fl.w) best (~(put by (at best)) p (add 10 (mul 2 d)))))
  ::  +yields: [energy data] a day
  ++  yields
    |=  p=ship
    ^-  [e=@ud d=@ud]
    =/  m  (mine p)
    =/  hs  (turn (skim m |=([k=spot h=hex] !=(%no hub.h))) |=([k=spot *] k))
    =|  [e=@ud d=@ud]
    |-  ^-  [e=@ud d=@ud]
    ?~  m
      :-  (div (mul earn.cfg.w ?:((has p %clay) (add e (div e 5)) e)) 100)
      ?:((has p %gall) (add d (div d 5)) d)
    =/  [k=spot h=hex]  i.m
    ?:  =(%home hub.h)  $(m t.m, e :(add e 10 (mul 6 l.h)), d :(add d 4 (mul 4 l.h)))
    =?  e  =(%moon hub.h)  :(add e 2 (mul 3 l.h))
    =?  d  =(%moon hub.h)  :(add d 1 (mul 2 l.h))
    ?.  (lien hs |=(x=spot (lte (dist x k) 2)))  $(m t.m)
    =/  y  (yield t.h)
    $(m t.m, e (add e e.y), d (add d d.y))
  ::  +order: do one order. ~ if it can't be done. ships on their way aren't there yet
  ++  order
    |=  [p=ship o=^order]
    ^-  (unit [mov=(unit [p=ship k=spot to=spot n=@ud]) =world])
    =/  x  (~(get by ps.w) p)
    ?~  x  ~
    =/  x  u.x
    ?.  =(0 dead.x)  ~
    ?:  ?=(%back -.o)
      ?~  to.o  `[~ (put p x(to ~))]
      ?:  =(u.to.o p)  ~
      ?:  |((rival u.to.o) !(is-live u.to.o))  ~
      ?:  !=(~ to:(pl u.to.o))  ~
      ?:  !=(~ (under p))  ~
      `[~ (put p x(to to.o))]
    ?:  ?=(%vane -.o)
      =/  d  (due p)
      ?~  d  ~
      ?.  |(=(v.o a.u.d) =(v.o b.u.d))  ~
      `[~ (put p x(vanes (snoc vanes.x v.o)))]
    ?:  ?=(%pact -.o)
      =*  t  to.o
      ?:  |((rival p) (rival t) !(is-live t))  ~
      ?:  |((friends p t) (loose p) (loose t))  ~
      =/  end  (~(gut by pacts.w) (pair p t) 0)
      ?:  (gth end (add 3 day.w))  ~
      ?:  &((lte end day.w) |((gth (pacts-of p) 2) (gth (pacts-of t) 2)))  ~
      ?.  (~(has by offers.w) [t p])  `[~ w(offers (~(put by offers.w) [p t] (add 4 day.w)))]
      =.  offers.w  (~(del by (~(del by offers.w) [t p])) [p t])
      =.  pacts.w  (~(put by pacts.w) (pair p t) (add 8 day.w))
      `[~ (tell %pact p t 0)]
    ?:  ?=(%break -.o)
      ?:  |(=(p to.o) (lth (~(gut by pacts.w) (pair p to.o) 0) (add 2 day.w)))  ~
      ::  it holds for one more night
      =.  pacts.w  (~(put by pacts.w) (pair p to.o) +(day.w))
      =.  pacts.w  (~(put by pacts.w) [p p] (add 8 day.w))
      `[~ (tell %broke p to.o 0)]
    ?:  =(0 cyc.x)  ~
    ?:  ?=(%gift -.o)
      =*  t  to.o
      ?:  |(=(p t) (rival p) (rival t) !(is-live t) (lth day.w (add 3 born.x)))  ~
      ::  one a night, given or got
      ?:  |((~(has by gave.w) p) (lien ~(val by gave.w) |=(s=ship =(s t))))  ~
      =/  f  (at home.x)
      =/  n  (min n.o (div ?:(=(%e w.o) e.x (~(gut by f) p 0)) 4))
      =/  got  (sub n (div (add n 4) 5))  ::  a fifth is lost on the way
      ?:  =(0 got)  ~
      =.  gave.w  (~(put by gave.w) p t)
      =.  x  x(cyc (dec cyc.x), last day.w)
      ?:  =(%e w.o)
        =.  w  (put p x(e (sub e.x n)))
        =/  y  (pl t)
        =.  w  (put t y(e (add e.y got)))
        `[~ (tell %gift t p got)]
      =.  w  (put p x)
      =.  fl.w  (~(put by fl.w) home.x (~(put by f) p (sub (~(got by f) p) n)))
      =/  there  home:(pl t)
      =/  g  (at there)
      =.  fl.w  (~(put by fl.w) there (~(put by g) t (add got (~(gut by g) t 0))))
      `[~ (tell %crew t p got)]
    =/  k=spot  ?-(-.o ?(%claim %moon %grow %haunt) k.o, %muster k.o, %send k.o)
    =/  h  (~(get by hex.w) k)
    ?~  h  ~
    =/  h  u.h
    =.  cyc.x  (dec cyc.x)
    =.  last.x  day.w
    ?-    -.o
        %haunt  ~  ::  only for the fallen: +haunt
        %claim
      =/  c  (claim-cost (lent (mine p)))
      =?  c  (has p %iris)  (div c 2)
      ?:  |(?=(^ o.h) =(%dark t.h) (~(has by comets.w) k.o) (lth e.x c))  ~
      ?.  (lien (near k.o) |=(n=spot =/(g (~(get by hex.w) n) &(?=(^ g) =(o.u.g `p)))))  ~
      ?:  (lien ~(tap in ~(key by (at k.o))) |=(f=ship !(friends f p)))  ~
      =.  w  (put p x(e (sub e.x c)))
      `[~ w(hex (~(put by hex.w) k.o h(o `p)))]
    ::
        %moon
      =/  hs  (hubs p)
      =/  c  (moon-cost (dec (lent hs)))
      ?:  |(!=(o.h `p) !=(%no hub.h) (lth e.x c))  ~
      ?:  (lien hs |=([k=spot *] (lth (dist k k.o) 3)))  ~
      =.  w  (put p x(e (sub e.x c)))
      `[~ w(hex (~(put by hex.w) k.o h(hub %moon, l 1)))]
    ::
        %grow
      ?:  |(!=(o.h `p) =(%no hub.h))  ~
      ?:  (gte l.h (most hub.h))  ~
      =/  c  (grow-cost hub.h l.h)
      ?:  (lth e.x c)  ~
      =.  w  (put p x(e (sub e.x c)))
      `[~ w(hex (~(put by hex.w) k.o h(l +(l.h))))]
    ::
        %muster
      ?:  |(!=(o.h `p) =(%no hub.h))  ~
      =/  c  ?:((has p %dill) 2 3)
      =/  n  :(min n.o (muster-max l.h) (div e.x c))
      ?:  =(0 n)  ~
      =.  w  (put p x(e (sub e.x (mul n c))))
      =/  f  (at k.o)
      `[~ w(fl (~(put by fl.w) k.o (~(put by f) p (add n (~(gut by f) p 0)))))]
    ::
        %send
      =/  t  (~(get by hex.w) to.o)
      ?~  t  ~
      =/  f  (at k.o)
      =/  have  (~(gut by f) p 0)
      =/  n  (min n.o have)
      ?:  |(=(%dark t.u.t) =(0 n) =(k.o to.o))  ~
      ?:  (gth (dist k.o to.o) ?:((has p %ames) +(reach) reach))  ~
      =/  foe  &(?=(^ o.u.t) !(friends u.o.u.t p))
      ?:  &(foe ?=(^ o.u.t) |((gth shield:(pl u.o.u.t) day.w) (pact p u.o.u.t)))  ~
      =?  shield.x  foe  0
      =.  w  (put p x)
      =.  f  ?:(=(n have) (~(del by f) p) (~(put by f) p (sub have n)))
      `[`[p k to.o n] w(fl (~(put by fl.w) k.o f))]
    ==
  ++  kill
    |=  [p=ship foe=ship]
    ^-  world
    =/  x  (pl p)
    =.  w  (put p x(dead day.w, to ~))
    =.  w  (tell %fell p foe 0)
    =.  w  (unbind p)
    =.  ps.w  (~(run by ps.w) |=(y=player ?.(=(to.y `p) y y(to ~))))
    =.  hex.w
      %-  malt
      %+  turn  ~(tap by hex.w)
      |=  [k=spot h=hex]
      ^-  [spot hex]
      :-  k
      ?.  =(o.h `p)  h
      ?:  =(k home.x)  h(o `foe, hub %moon, l (min 3 l.h))
      ?:  |(!=(%no hub.h) (gth (dist k home.x) 1))  h(o ~, hub %no, l 0)
      h(o `foe)
    =.  fl.w  (~(run by fl.w) |=(f=fleet (~(del by f) p)))
    =/  y  (pl foe)
    (put foe y(e (add e.y (div e.x 2))))
  ::
  ::  +unbind: nobody has a pact with them any more
  ++  unbind
    |=  p=ship
    ^-  world
    =/  not  |=([[a=ship b=ship] n=@ud] |(=(a p) =(b p)))
    w(pacts (malt (skip ~(tap by pacts.w) not)), offers (malt (skip ~(tap by offers.w) not)))
  ++  battle
    |=  k=spot
    ^-  world
    =/  h  (~(got by hex.w) k)
    =/  f  (at k)
    =/  who  (sort ~(tap in ~(key by f)) az)
    =/  all  ?~(o.h who [u.o.h who])
    ?:  (levy all |=(a=ship (levy all |=(b=ship |((friends a b) (pact a b))))))  w
    =/  l=(unit ship)  ?~(o.h ~ `(lord u.o.h))
    =|  sides=(map ship (list ship))
    =.  sides
      |-  ^+  sides
      ?~  who  sides
      =/  s  (lord i.who)
      $(who t.who, sides (~(put by sides) s (snoc (~(gut by sides) s ~) i.who)))
    =?  sides  &(?=(^ l) !(~(has by sides) u.l))  (~(put by sides) u.l ~)
    ?:  (lth ~(wyt by sides) 2)  w
    =/  power=(list [s=ship v=@ud wall=@ud])
      %+  turn  ~(tap by sides)
      |=  [s=ship ms=(list ship)]
      =/  v  (roll ms |=([p=ship a=@ud] (add a (mul (~(got by f) p) ?:((has p %khan) 12 10)))))
      ?.  &(?=(^ l) =(s u.l) ?=(^ o.h))  [s v 0]
      =/  b  (mul 10 (wall hub.h l.h))
      =?  b  (has u.o.h %eyre)  (add b (div b 2))
      [s :(add v ?:(=(%ridge t.h) (div v 4) 0) b) b]
    =.  power
      %+  sort  power
      |=  [a=[s=ship v=@ud wall=@ud] b=[s=ship v=@ud wall=@ud]]
      ?.  =(v.a v.b)  (gth v.a v.b)
      ?:  =(l `s.a)  &
      ?:  =(l `s.b)  |
      (az s.a s.b)
    ?~  power  w
    =/  win  i.power
    =/  left
      %+  roll  t.power
      |=  [x=[s=ship v=@ud wall=@ud] a=_v.win]
      (root (sub0 (mul a a) (mul v.x v.x)))
    =/  ms  (~(got by sides) s.win)
    =/  ships  (sub v.win wall.win)
    ::  walls take the first of the losses, and stand again tomorrow
    =/  keep
      ?:  =(0 wall.win)  left
      (sub0 ships (sub0 (sub v.win left) (div wall.win 2)))
    =/  f=fleet
      %-  malt
      %+  murn  ms
      |=  p=ship
      =/  n  (div (mul (~(got by f) p) keep) (max 1 ships))
      ?:(=(0 n) ~ `[p n])
    =.  fl.w  (~(put by fl.w) k f)
    ?~  o.h  w
    ?:  =(l `s.win)  w
    =/  up
      %+  sort  ~(tap by f)
      |=  [a=[p=ship n=@ud] b=[p=ship n=@ud]]
      ?:(=(n.a n.b) (az p.a p.b) (gth n.a n.b))
    ?~  up  w
    =/  foe  p.i.up
    =/  own  u.o.h
    ?:  =(%home hub.h)
      =/  x  (pl own)
      =.  x  x(hull (dec hull.x), hit day.w)
      =.  w  (put own x)
      =.  w  (tell %siege own foe hull.x)
      ?:(=(0 hull.x) (kill own foe) w)
    =/  h  h(o `foe)
    =?  h  !=(%no hub.h)  ?:((gth l.h 2) h(l (sub l.h 2)) h(hub %no, l 0))
    =.  hex.w  (~(put by hex.w) k h)
    (tell %took foe own k)
  ::  +raids: comets camp on empty land, grow, and raid whoever is nearest
  ++  raids
    ^-  world
    =/  l  live
    =/  land  (sort ~(tap in ~(key by hex.w)) lth)
    =?  comets.w
        &((gth day.w 1) (lth ~(wyt by comets.w) +((div (add 9 (mul 6 (lent l))) 10))))
      =/  k  (snag (dice day.w 901 (lent land)) land)
      =/  h  (~(got by hex.w) k)
      ?:  |(?=(^ o.h) =(%dark t.h) !=(~ (at k)))  comets.w
      ?:  (lien l |=(p=ship (lth (dist home:(pl p) k) 4)))  comets.w
      (~(put by comets.w) k (add 6 day.w))
    =/  cs  (sort ~(tap in ~(key by comets.w)) lth)
    |-  ^-  world
    ?~  cs  w
    =/  k  i.cs
    =/  m  (~(got by comets.w) k)
    =/  here  (at k)
    =/  sum  (total here)
    ?:  (gth sum m)
      =/  left  (root (sub (mul sum sum) (mul m m)))
      =/  top
        %+  sort  ~(tap by here)
        |=  [a=[p=ship n=@ud] b=[p=ship n=@ud]]
        ?:(=(n.a n.b) (az p.a p.b) (gth n.a n.b))
      ?~  top  w
      =.  fl.w
        %+  ~(put by fl.w)  k
        %-  malt
        %+  murn  `(list [p=ship n=@ud])`top
        |=  [p=ship n=@ud]
        =/  n  (div (mul n left) sum)
        ?:(=(0 n) ~ `[p n])
      =/  x  (pl p.i.top)
      =.  w  (put p.i.top x(e :(add e.x 30 (mul 3 day.w))))
      =.  comets.w  (~(del by comets.w) k)
      $(cs t.cs, w (tell %comet p.i.top p.i.top k))
    ?.  =(0 sum)
      =/  n  (root (sub (mul m m) (mul sum sum)))
      =.  comets.w  ?:(=(0 n) (~(del by comets.w) k) (~(put by comets.w) k n))
      $(cs t.cs, fl.w (~(del by fl.w) k))
    =.  m  :(add m 1 (div day.w 8))
    =.  comets.w  (~(put by comets.w) k m)
    ?.  =(0 (dice day.w k 4))  $(cs t.cs)
    =/  aim
      =/  ls  land
      =|  best=(unit [d=@ud k=spot])
      |-  ^+  best
      ?~  ls  best
      =/  d  (dist i.ls k)
      ?:  |((gth d 4) &(?=(^ best) (gte d d.u.best)))  $(ls t.ls)
      =/  h  (~(got by hex.w) i.ls)
      ?:  |(?=(~ o.h) =(%home hub.h))  $(ls t.ls)
      ?:  (gth shield:(pl u.o.h) day.w)  $(ls t.ls)
      $(ls t.ls, best `[d i.ls])
    ?~  aim  $(cs t.cs)
    =/  t  k.u.aim
    =/  g  (div m 2)
    =.  comets.w  (~(put by comets.w) k (sub m g))
    =/  h  (~(got by hex.w) t)
    ?~  o.h  $(cs t.cs)
    =/  there  (at t)
    =/  s  (total there)
    =/  d  (add s (wall hub.h l.h))
    ?:  (gth g d)
      =.  fl.w  (~(del by fl.w) t)
      =.  w  (tell %raid u.o.h u.o.h t)
      =/  h=hex  ?:(&(!=(%no hub.h) (gth l.h 1)) h(l (dec l.h)) h(o ~, hub %no, l 0))
      $(cs t.cs, hex.w (~(put by hex.w) t h))
    ?:  =(~ there)  $(cs t.cs)
    =/  left  (root (sub (mul d d) (mul g g)))
    =.  there
      %-  malt
      %+  murn  ~(tap by there)
      |=  [p=ship n=@ud]
      =/  n  (min n (div (mul n left) (max 1 s)))
      ?:(=(0 n) ~ `[p n])
    $(cs t.cs, fl.w (~(put by fl.w) t there))
  ::
  ::  +prey: may the fallen strike here? never a home, never under a shield, and never the
  ::  same colony two nights running
  ++  prey
    |=  k=spot
    ^-  ?
    =/  h  (~(get by hex.w) k)
    ?~  h  |
    ?~  o.u.h  |
    ?:  =(%home hub.u.h)  |
    ?:  (gth shield:(pl u.o.u.h) day.w)  |
    =/  own  u.o.u.h
    !(lien news.w |=(n=news &(=(day.w +(day.n)) ?=(?(%haunt %stood) what.n) =(own who.n))))
  ::  +haunt: the fallen ride the comets. each names one hex a night; the colony named most is
  ::  struck where most of them said
  ++  haunt
    |=  orders=(map ship (list ^order))
    ^-  world
    =/  votes=(list [who=ship k=spot])
      %+  murn  ~(tap by ps.w)
      |=  [p=ship x=player]
      ^-  (unit [who=ship k=spot])
      ?:  |(=(0 dead.x) (gte dead.x day.w) (rival p))  ~
      =/  l=(list ^order)  (scag most-orders (~(gut by orders) p ~))
      |-  ^-  (unit [who=ship k=spot])
      ?~  l  ~
      ?.  ?=(%haunt -.i.l)  $(l t.l)
      ?.  (prey k.i.l)  ~
      `[(need o:(~(got by hex.w) k.i.l)) k.i.l]
    ?:  =(~ votes)  w
    =/  all=(map ship @ud)
      =/  l  votes
      =|  m=(map ship @ud)
      |-  ^+  m
      ?~  l  m
      $(l t.l, m (~(put by m) who.i.l +((~(gut by m) who.i.l 0))))
    =/  top
      %+  sort  ~(tap by all)
      |=([a=[p=ship n=@ud] b=[p=ship n=@ud]] ?:(=(n.a n.b) (az p.a p.b) (gth n.a n.b)))
    ?~  top  w
    =/  own  p.i.top
    =/  at-hex=(map spot @ud)
      =/  l  votes
      =|  m=(map spot @ud)
      |-  ^+  m
      ?~  l  m
      ?.  =(own who.i.l)  $(l t.l)
      $(l t.l, m (~(put by m) k.i.l +((~(gut by m) k.i.l 0))))
    =/  spots
      %+  sort  ~(tap by at-hex)
      |=([a=[k=spot n=@ud] b=[k=spot n=@ud]] ?:(=(n.a n.b) (lth k.a k.b) (gth n.a n.b)))
    ?~  spots  w
    =/  k  p.i.spots
    =/  g  :(add 6 (div day.w 2) (mul 4 (min 10 q.i.top)))
    =/  h  (~(got by hex.w) k)
    =/  there  (at k)
    =/  s  (total there)
    =/  d  (add s (wall hub.h l.h))
    ?:  (gth g d)
      =.  fl.w  (~(del by fl.w) k)
      =.  w  (tell %haunt own own k)
      ?:  &(!=(%no hub.h) (gth l.h 1))
        w(hex (~(put by hex.w) k h(l (dec l.h))))
      %=  w
        hex     (~(put by hex.w) k h(o ~, hub %no, l 0))
        comets  (~(put by comets.w) k (max 3 (div (sub g d) 2)))
      ==
    =.  w  (tell %stood own own k)
    ?:  =(~ there)  w
    =/  left  (root (sub (mul d d) (mul g g)))
    =.  there
      %-  malt
      %+  murn  ~(tap by there)
      |=  [p=ship n=@ud]
      =/  n  (min n (div (mul n left) (max 1 s)))
      ?:(=(0 n) ~ `[p n])
    w(fl (~(put by fl.w) k there))
  ::
  ::  +find-sites: something to be first to. a wreck joins whoever has ships there, a flare
  ::  gives its data to whoever owns the hex
  ++  find-sites
    ^-  world
    =/  ks  (sort ~(tap in ~(key by sites.w)) lth)
    =.  w
      |-  ^-  world
      ?~  ks  w
      =/  k  i.ks
      =/  s  (~(got by sites.w) k)
      =/  f  (at k)
      =/  o  o:(~(got by hex.w) k)
      =/  top
        %+  sort  ~(tap by f)
        |=([a=[p=ship n=@ud] b=[p=ship n=@ud]] ?:(=(n.a n.b) (az p.a p.b) (gth n.a n.b)))
      ?:  &(=(%wreck t.s) ?=(^ top))
        =.  fl.w  (~(put by fl.w) k (~(put by f) p.i.top :(add q.i.top 6 day.w)))
        =.  sites.w  (~(del by sites.w) k)
        $(ks t.ks, w (tell %wreck p.i.top p.i.top k))
      ?:  &(=(%flare t.s) ?=(^ o))
        =/  x  (pl u.o)
        =.  w  (put u.o x(prog :(add prog.x 25 (mul 5 day.w))))
        =.  sites.w  (~(del by sites.w) k)
        $(ks t.ks, w (tell %flare u.o u.o k))
      =?  sites.w  (lte end.s day.w)  (~(del by sites.w) k)
      $(ks t.ks)
    ?:  (gth ~(wyt by sites.w) (div (lent live) 6))  w
    ?:  =(0 (dice day.w 902 3))  w
    =/  all  (sort ~(tap in ~(key by hex.w)) lth)
    =/  i  0
    |-  ^-  world
    ?:  =(12 i)  w
    =/  k  (snag (dice day.w (add 910 i) (lent all)) all)
    =/  h  (~(got by hex.w) k)
    ?:  |(?=(^ o.h) =(%dark t.h) (~(has by comets.w) k) (~(has by fl.w) k) (~(has by sites.w) k))
      $(i +(i))
    ?.  (lien all |=(x=spot &((lte (dist x k) 3) !=(~ o:(~(got by hex.w) x)))))
      $(i +(i))
    w(sites (~(put by sites.w) k [?:(=(0 (dice day.w 903 2)) %flare %wreck) (add day.w 3)]))
  ::  +full: a meek rival stops at what the players have on average
  ++  full
    |=  p=ship
    ^-  ?
    ?.  &(meek.cfg.w (rival p))  |
    =/  l=(list ship)  people
    ?~  l  |
    =/  sum  (roll `(list ship)`l |=([x=ship a=@ud] (add a (lent (mine x)))))
    (gte (lent (mine p)) (max 7 (div sum (lent l))))
  ::  +think: how a rival plays. simple, and the same on the page, where it's also the advice a
  ::  new player gets (`calm`: no attacks)
  ++  think
    |=  [p=ship calm=?]
    ^-  (list ^order)
    =/  i  (fall (find ~[p] rivals) 0)
    =/  mood  ?:(calm 0 (mod i 3))  ::  0 builds, 1 raids, 2 studies
    =/  d  day.w
    =/  me  (pl p)
    =/  st=[t=world out=(list ^order)]  [w ~]
    =/  try
      |=  [s=[t=world out=(list ^order)] o=^order]
      ^-  (unit [t=world out=(list ^order)])
      =/  r  (~(order go t.s) p o)
      ?~(r ~ `[world.u.r [o out.s]])
    =/  may
      |=  [s=[t=world out=(list ^order)] o=^order]
      ^-  [t=world out=(list ^order)]
      (fall (try s o) s)
    =/  v  (due p)
    =?  st  ?=(^ v)  (may st [%vane ?:(=(1 mood) b.u.v a.u.v)])
    =/  foes
      %+  roll  ~(tap by fl.w)
      |=  [[k=spot f=fleet] a=@ud]
      ?:  (gth (dist k home.me) 4)  a
      (add a (total (malt (skip ~(tap by f) |=([x=ship *] (friends x p))))))
    =/  danger  |((lth hull.me siege.cfg.w) (gth foes (~(gut by (at home.me)) p 0)))
    =?  st  danger  (may st [%muster home.me 99])
    =?  st  &(!calm !danger !(full p) |(=(1 mood) =(0 (dice d (add 700 i) 3))))
      =/  mine
        %+  sort
          %+  murn  ~(tap by fl.w)
          |=  [k=spot f=fleet]
          ^-  (unit [k=spot n=@ud])
          =/  n  (~(gut by f) p 0)
          ?:  =(0 n)  ~
          `[k ?:(=(k home.me) (sub0 n (add 8 d)) n)]
        |=([a=[k=spot n=@ud] b=[k=spot n=@ud]] ?:(=(n.a n.b) (lth k.a k.b) (gth n.a n.b)))
      ?~  mine  st
      =/  [from=spot n=@ud]  i.mine
      ?:  (lte n 5)  st
      =/  ks  (sort ~(tap in ~(key by hex.w)) lth)
      =|  best=(unit [k=spot def=@ud])
      =/  bw  0
      =/  aim
        |-  ^+  best
        ?~  ks  best
        =/  k  i.ks
        =/  h  (~(got by hex.w) k)
        =/  f  (at k)
        ?:  |(=(%dark t.h) (gth (dist k from) reach) (~(has by f) p))  $(ks t.ks)
        =/  foe  &(?=(^ o.h) !=(u.o.h p))
        =/  safe  &(foe ?=(^ o.h) (gth shield:(pl u.o.h) d))
        ?:  safe  $(ks t.ks)
        =/  s  (~(get by sites.w) k)
        =/  wt=@ud
          ?:  &(?=(^ s) =(%wreck t.u.s))  9
          ?:  (~(has by comets.w) k)  5
          ?.  foe  0
          ?.(=(%no hub.h) 7 (worth t.h))
        =/  def  :(add (~(gut by comets.w) k 0) (total f) ?:(foe (wall hub.h l.h) 0))
        ?.  &((gth wt bw) (gth (mul 2 n) (add 4 (mul 3 def))))  $(ks t.ks)
        $(ks t.ks, bw wt, best `[k def])
      ?~  aim  st
      (may st [%send from k.u.aim (min n (add 6 (mul 2 def.u.aim)))])
    =/  n  0
    |-  ^-  (list ^order)
    =/  x  (~(got by ps.t.st) p)
    ?:  |(=(8 n) =(0 cyc.x))  (flop out.st)
    =/  tg  ~(. go t.st)
    =/  m  (sort (turn (mine:tg p) |=([k=spot *] k)) lth)
    =/  hs  (skim m |=(k=spot !=(%no hub:(~(got by hex.t.st) k))))
    =/  hh  (~(got by hex.t.st) home.me)
    =/  a
      ?.  &((lth l.hh 5) (lth l.hh (add 2 (div d ?:(=(2 mood) 3 5)))))  ~
      (try st [%grow home.me])
    ?^  a  $(n +(n), st u.a)
    =/  b
      ?.  (lth (lent hs) +((div (add d 3) 5)))  ~
      =/  top
        %+  roll  m
        |=  [k=spot best=[k=spot w=@ud]]
        ?:  (lien hs |=(x=spot (lth (dist x k) 3)))  best
        =/  y  (lent (skim m |=(x=spot (lte (dist x k) 2))))
        ?:((gth y w.best) [k y] best)
      ?:(=(0 w.top) ~ (try st [%moon k.top]))
    ?^  b  $(n +(n), st u.b)
    =/  c
      ?.  &((lth (lent m) (add 12 (mul 2 d))) !(full:tg p))  ~
      =/  all=(list spot)  (zing (turn m near))
      =/  edge=(list spot)  (sort ~(tap in (silt all)) lth)
      =/  top
        %+  roll  edge
        |=  [k=spot best=[k=spot w=@ud]]
        =/  h  (~(get by hex.t.st) k)
        ?~  h  best
        ?:  |(?=(^ o.u.h) =(%dark t.u.h) (~(has by comets.w) k))  best
        =/  s  (~(get by sites.w) k)
        =/  y
          %+  add  (mul (worth t.u.h) ?:((lien hs |=(x=spot (lte (dist x k) 2))) 4 1))
          ?:(&(?=(^ s) =(%flare t.u.s)) 20 0)
        ?:((gth y w.best) [k y] best)
      ?:(=(0 w.top) ~ (try st [%claim k.top]))
    ?^  c  $(n +(n), st u.c)
    =/  e
      ?.  (gth e.x ?:(=(1 mood) 40 90))  ~
      (try st [%muster home.me 99])
    ?^  e  $(n +(n), st u.e)
    (flop out.st)
  ::
  ::  +auto: what someone who isn't here wants done. `defend`: walls and ships, and nothing else
  ++  auto
    |=  [p=ship how=?(%grow %defend)]
    ^-  (list ^order)
    ?:  =(%grow how)  (think p &)
    =/  me  (pl p)
    =/  v  (due p)
    %+  weld  `(list ^order)`?~(v ~ ~[[%vane a.u.v]])
    `(list ^order)`~[[%grow home.me] [%muster home.me 99] [%muster home.me 99] [%muster home.me 99]]
  ++  land  (lent (skip ~(val by hex.w) |=(h=hex =(%dark t.h))))
  ++  network
    |=  p=ship
    ^-  @ud
    =/  k  home:(pl p)
    =/  seen  (~(put in *(set spot)) k)
    =/  q=(list spot)  ~[k]
    |-  ^-  @ud
    ?~  q  ~(wyt in seen)
    =/  new
      %+  skim  (near i.q)
      |=(n=spot =/(h (~(get by hex.w) n) &(?=(^ h) =(o.u.h `p) !(~(has in seen) n))))
    $(q (weld new t.q), seen (~(gas in seen) new))
  ++  senate
    |=  p=ship
    =/  u  (lent (under p))
    +(?:((has p %jael) (mul 2 u) u))
  ++  score
    |=  p=ship
    ^-  @ud
    =/  x  (pl p)
    ?.  =(0 dead.x)  0
    %+  add  (add (div (sub start k.x) 4) (mul 8 (lent (under p))))
    %+  roll  (mine p)
    |=  [[k=spot h=hex] a=@ud]
    :(add a ?:(=(%galaxy t.h) 6 1) (mul 3 l.h))
  ::  +from: the first day that counts towards a win
  ++  from  (div (mul 3 len.w) 5)
  ::  +tick: the day ends
  ++  tick
    |=  orders=(map ship (list ^order))
    ^-  world
    =.  orders
      %-  ~(gas by orders)
      (turn (skim live rival) |=(p=ship [p (think p |)]))
    =.  day.w  +(day.w)
    =/  who=(list [p=ship l=(list ^order)])
      %+  turn
        %+  sort  (turn live |=(p=ship [(dice day.w (hash p) 1.000.000) p]))
        |=([a=[n=@ud p=ship] b=[n=@ud p=ship]] ?:(=(n.a n.b) (az p.a p.b) (lth n.a n.b)))
      |=([n=@ud p=ship] [p (scag most-orders (~(gut by orders) p ~))])
    ::  one order each in turn, so nobody's whole list comes first
    =|  moves=(list [p=ship k=spot to=spot n=@ud])
    =^  moves  w
      |-  ^-  [_moves world]
      =.  who  (skip who |=([p=ship l=(list ^order)] ?=(~ l)))
      ?:  =(~ who)  [moves w]
      =/  l  who
      |-  ^-  [_moves world]
      ?~  l  ^$(who (turn who |=([p=ship l=(list ^order)] [p ?~(l ~ t.l)])))
      ?~  l.i.l  $(l t.l)
      =/  res  (order p.i.l i.l.i.l)
      ?~  res  $(l t.l)
      $(l t.l, w world.u.res, moves ?~(mov.u.res moves [u.mov.u.res moves]))
    =.  moves.w  (flop moves)
    =.  fl.w
      |-  ^+  fl.w
      ?~  moves  fl.w
      =/  [p=ship k=spot to=spot n=@ud]  i.moves
      =/  f  (at to)
      $(moves t.moves, fl.w (~(put by fl.w) to (~(put by f) p (add n (~(gut by f) p 0)))))
    =/  ks  (sort ~(tap in ~(key by fl.w)) lth)
    =.  w  |-(^-(world ?~(ks w $(ks t.ks, w (battle i.ks)))))
    =.  w  raids
    =.  w  (haunt orders)
    =.  w  find-sites
    =.  w  tidy
    =/  l  live
    =/  ps  l
    =.  w
      |-  ^-  world
      ?~  ps  w
      $(ps t.ps, w (settle i.ps))
    =.  w  tidy
    =/  over  |=([* n=@ud] (lte n +(day.w)))
    =.  w  w(gave ~, pacts (malt (skip ~(tap by pacts.w) over)), offers (malt (skip ~(tap by offers.w) over)))
    ::  a win has to be held, in the open, for three days
    =/  all  land
    =/  n  (lent l)
    =/  folk  people
    =/  nf  (lent folk)
    =/  now=(list [who=ship how=@tas])
      ?:  (lth day.w from)  ~
      =/  ps  folk
      =|  out=(list [who=ship how=@tas])
      |-  ^+  out
      ?~  ps  out
      =*  p  i.ps
      ::  a siege breaks the cold
      =?  out  &(=(0 k:(pl p)) =(siege.cfg.w hull:(pl p)))  [[p %freeze] out]
      =?  out  (gte (mul 100 (network p)) (mul all (share n)))  [[p %network] out]
      =?  out  &((gth nf quorum.cfg.w) (gte (senate p) (seats quorum.cfg.w nf)))  [[p %senate] out]
      $(ps t.ps)
    =.  now  (skim now |=([ship how=@tas] (~(has in ways.cfg.w) how)))
    =.  hold.w  (malt (turn now |=(x=[who=ship how=@tas] [x +((~(gut by hold.w) x 0))])))
    =/  won
      %+  sort
        (murn ~(tap by hold.w) |=([x=[who=ship how=@tas] d=@ud] ?:((lth d hold-for) ~ `x)))
      |=  [a=[who=ship how=@tas] b=[who=ship how=@tas]]
      =/  [x=@ud y=@ud]  [(score who.a) (score who.b)]
      ?.  =(x y)  (gth x y)
      ?:(=(who.a who.b) (aor how.a how.b) (az who.a who.b))
    ?^  won  w(won `[who.i.won how.i.won day.w])
    ?~  folk  w
    ?:  &(=(1 n) (gth ~(wyt by ps.w) 1))  w(won `[i.folk %last day.w])
    ?:  (lth day.w len.w)  w
    =/  top
      %+  sort  `(list ship)`folk
      |=([a=ship b=ship] =/([x=@ud y=@ud] [(score a) (score b)] ?:(=(x y) (az a b) (gth x y))))
    w(won `[(snag 0 top) %score day.w])
  ::  +fog: the world as `p` may see it. the map and its borders are known to all; ships,
  ::  comets and what others have in store only near one's own land, or a friend's
  ++  fog
    |=  p=(unit ship)
    ^-  world
    =/  here  &(?=(^ p) (is-live u.p))
    =/  eyes=(list spot)
      ?.  &(here ?=(^ p))  ~
      %+  weld
        (murn ~(tap by hex.w) |=([k=spot h=hex] ?.(&(?=(^ o.h) (friends u.o.h u.p)) ~ `k)))
      (murn ~(tap by fl.w) |=([k=spot f=fleet] ?:((lien ~(tap in ~(key by f)) |=(x=ship (friends x u.p))) `k ~)))
    =/  see=(set spot)
      =/  out=(set spot)  (silt eyes)
      =/  n  0
      =/  edge=(list spot)  eyes
      |-  ^-  (set spot)
      ?:  =(2 n)  out
      =/  all=(list spot)  (zing (turn edge near))
      =/  new=(list spot)  (skip ~(tap in (silt all)) |=(k=spot (~(has in out) k)))
      $(n +(n), edge new, out (~(gas in out) new))
    %=  w
      seed    0
      fl      (malt (skim ~(tap by fl.w) |=([k=spot *] (~(has in see) k))))
      moves   (skim moves.w |=([p=ship k=spot to=spot n=@ud] |((~(has in see) k) (~(has in see) to))))
      comets  (malt (skim ~(tap by comets.w) |=([k=spot *] (~(has in see) k))))
      offers  (malt (skim ~(tap by offers.w) |=([[a=ship b=ship] n=@ud] |(=(p `a) =(p `b)))))
      ::  what the host did is never cut off, however much else there is
      news
    =/  l  (skip news.w |=(n=news &(=(%comet what.n) !=(p `who.n))))
    ?:  (lte (lent l) 300)  l
    (weld (skim l |=(n=news (ruled what.n))) (scag 300 (skip l |=(n=news (ruled what.n)))))
      ps      (malt (turn ~(tap by ps.w) |=([x=ship y=player] ?:(=(p `x) [x y] [x y(e 0, prog 0, cyc 0, last 0)]))))
    ==
  ++  tidy
    ^-  world
    %=    w
        fl
      %-  malt
      %+  murn  ~(tap by fl.w)
      |=  [k=spot f=fleet]
      =/  f  (malt (skip ~(tap by f) |=([* n=@ud] =(0 n))))
      ?:(=(~ f) ~ `[k f])
    ==
  ::  +settle: one player's income, upkeep, research and repairs
  ++  settle
    |=  p=ship
    ^-  world
    =/  y  (yields p)
    =/  up  (upkeep (lent (mine p)) (fleets p))
    =/  to  to:(pl p)
    ::  a tenth of the energy goes up; what they know comes down
    =^  y=[e=@ud d=@ud]  w
      ?~  to  [y w]
      =/  t  (div e.y 10)
      =/  s  (pl u.to)
      [[(sub e.y t) (add d.y (div d.y 10))] (put u.to s(e (add e.s t)))]
    =/  x  (pl p)
    =/  have  (add e.x e.y)
    ::  can't pay: ships leave
    =?  fl.w  (lth have up)
      (~(run by fl.w) |=(f=fleet =/(n (~(get by f) p) ?~(n f (~(put by f) p (sub u.n (div (add 3 u.n) 4)))))))
    =.  e.x  (sub0 have up)
    =.  prog.x  (add prog.x d.y)
    ::  the way to 0K is paced for thirty days, and a longer or shorter game stretches it
    =.  x
      =|  sum=@ud
      |-  ^-  player
      =/  c  ?:(=(0 k.x) 0 (add sum (tech-cost k.x)))
      ?:  |(=(0 k.x) (lth (mul 30 prog.x) (mul c len.w)))
        x(prog (sub prog.x (div (add 29 (mul sum len.w)) 30)))
      $(sum c, k.x (dec k.x))
    =.  cyc.x  (min bank :(add cyc.x cycles ?:((has p %behn) 1 0)))
    =?  x  &((lth hull.x siege.cfg.w) (gte (sub day.w hit.x) ?:((has p %lick) 1 3)))
      x(hull +(hull.x), hit day.w)
    (put p x)
  --
--
