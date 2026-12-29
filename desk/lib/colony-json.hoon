::  %colony to and from json. a world looks just like engine.js keeps it
::
/-  *colony
|%
++  num   |=(n=@ud `json`(numb:enjs:format n))
++  who   |=(p=ship `json`s+(scot %p p))
++  key   |=(k=@ud `@t`(crip (a-co:co k)))
++  may   |=(p=(unit ship) `json`?~(p ~ (who u.p)))
++  en-world
  |=  w=world
  ^-  json
  %-  pairs:enjs:format
  :~  seed+(num seed.w)
      day+(num day.w)
      len+(num len.w)
      cfg+(en-cfg cfg.w)
      ['R' (num r.w)]
      :+  %hex  %o
      %-  malt
      %+  turn  ~(tap by hex.w)
      |=  [k=spot h=hex]
      :-  (key k)
      %-  pairs:enjs:format
      ~[t+s+t.h o+(may o.h) hub+?:(=(%no hub.h) ~ s+hub.h) l+(num l.h)]
      :+  %fl  %o
      %-  malt
      %+  turn  ~(tap by fl.w)
      |=([k=spot f=fleet] [(key k) `json`o+(malt (turn ~(tap by f) |=([p=ship n=@ud] [(scot %p p) (num n)])))])
      ['P' %o (malt (turn ~(tap by ps.w) |=([p=ship x=player] [(scot %p p) (en-player x)])))]
      comets+o+(malt (turn ~(tap by comets.w) |=([k=spot n=@ud] [(key k) (num n)])))
      sites+o+(malt (turn ~(tap by sites.w) |=([k=spot t=@tas n=@ud] [(key k) `json`a+~[s+t (num n)]])))
      moves+a+(turn moves.w |=([p=ship k=spot to=spot n=@ud] `json`a+~[(who p) s+(key k) s+(key to) (num n)]))
      :+  %hold  %o
      %-  malt
      %+  turn  ~(tap by hold.w)
      |=([[p=ship how=@tas] n=@ud] [(rap 3 (scot %p p) ' ' how ~) (num n)])
      :+  %pacts  %o
      (malt (turn ~(tap by pacts.w) |=([[a=ship b=ship] n=@ud] [(rap 3 (scot %p a) ' ' (scot %p b) ~) (num n)])))
      :+  %offers  %o
      (malt (turn ~(tap by offers.w) |=([[a=ship b=ship] n=@ud] [(rap 3 (scot %p a) ' ' (scot %p b) ~) (num n)])))
      gave+o+(malt (turn ~(tap by gave.w) |=([a=ship b=ship] [(scot %p a) (who b)])))
      won+?~(won.w ~ a+~[(who who.u.won.w) s+how.u.won.w (num day.u.won.w)])
      :+  %news  %a
      %+  turn  (flop news.w)
      |=(n=news a+~[(num day.n) s+what.n (who who.n) (who by.n) (num n.n)])
  ==
++  en-cfg
  |=  c=cfg
  ^-  json
  %-  pairs:enjs:format
  :~  size+(num size.c)    rivals+(num rivals.c)  meek+b+meek.c      purse+(num purse.c)
      first+(num first.c)  siege+(num siege.c)    quorum+(num quorum.c)  earn+(num earn.c)
      ways+a+(turn (sort ~(tap in ways.c) aor) |=(w=@tas s+w))
  ==
::  +de-cfg: whatever is said, within bounds, and the rest as it was
++  de-cfg
  |=  [j=(map @t json) c=cfg]
  ^-  cfg
  =/  n
    |=  [k=@t lo=@ud hi=@ud was=@ud]
    ^-  @ud
    =/  v  (~(get by j) k)
    ?.  ?=([~ %n *] v)  was
    (max lo (min hi (fall (rush p.u.v dem) was)))
  %=  c
    size    (n 'size' 20 60 size.c)
    rivals  (n 'rivals' 0 4 rivals.c)
    purse   (n 'purse' 50 600 purse.c)
    first   (n 'first' 5 10 first.c)
    siege   (n 'siege' 1 3 siege.c)
    quorum  (n 'quorum' 3 4 quorum.c)
    meek    =/(v (~(get by j) 'meek') ?:(?=([~ %b *] v) p.u.v meek.c))
    ways
      =/  v  (~(get by j) 'ways')
      ?.  ?=([~ %a *] v)  ways.c
      %-  silt
      (skim `(list @tas)`~[%freeze %network %senate] |=(w=@tas (lien p.u.v |=(x=json =(x s+w)))))
  ==
++  en-player
  |=  x=player
  ^-  json
  %-  pairs:enjs:format
  :~  home+s+(key home.x)      e+(num e.x)          k+(num k.x)        prog+(num prog.x)
      cyc+(num cyc.x)          hull+(num hull.x)    hit+(num hit.x)    born+(num born.x)
      shield+(num shield.x)    last+(num last.x)    dead+(num dead.x)  to+(may to.x)
      vanes+a+(turn vanes.x |=(v=@tas s+v))
  ==
++  en-order
  |=  o=order
  ^-  json
  %-  pairs:enjs:format
  :-  a+s+-.o
  ?-  -.o
    %back                   ~[to+(may to.o)]
    %vane                   ~[v+s+v.o]
    ?(%claim %moon %grow %haunt)   ~[k+s+(key k.o)]
    %muster                 ~[k+s+(key k.o) n+(num n.o)]
    ?(%pact %break)         ~[to+(who to.o)]
    %gift                   ~[to+(who to.o) w+s+w.o n+(num n.o)]
    %send                   ~[k+s+(key k.o) to+s+(key to.o) n+(num n.o)]
  ==
++  en-record
  |=  r=record
  ^-  json
  %-  pairs:enjs:format
  :~  games+(num games.r)  wins+(num wins.r)  days+(num days.r)  streak+(num streak.r)
      best+(num best.r)  xp+(num xp.r)
      medals+o+(malt (turn ~(tap by medals.r) |=([m=@tas n=@ud] [`@t`m (num n)])))
  ==
++  en-records
  |=  rs=(map ship record)
  ^-  json
  o+(malt (turn ~(tap by rs) |=([p=ship r=record] [(scot %p p) (en-record r)])))
++  en-change
  |=  c=change
  ^-  json
  a+~[(num day.c) o+(malt (turn l.c |=([k=spot o=(unit ship)] [(key k) (may o)])))]
++  en-champ
  |=  c=champ
  ^-  json
  %-  pairs:enjs:format
  :~  era+(num era.c)  who+(who who.c)  how+s+how.c  day+(num day.c)
      top+a+(turn top.c |=([p=ship n=@ud] a+~[(who p) (num n)]))
  ==
::  +de-orders: ~ if any of it makes no sense
++  de-orders
  |=  j=json
  ^-  (unit (list order))
  ?.  ?=([%a *] j)  ~
  =/  l  p.j
  =|  out=(list order)
  |-  ^-  (unit (list order))
  ?~  l  `(flop out)
  =/  o  (de-order i.l)
  ?~(o ~ $(l t.l, out [u.o out]))
++  de-order
  |=  j=json
  ^-  (unit order)
  ?.  ?=([%o *] j)  ~
  =/  str  |=(k=@t `(unit @t)`=/(v (~(get by p.j) k) ?:(?=([~ %s *] v) `p.u.v ~)))
  =/  pos  |=(k=@t `(unit @ud)`=/(s (str k) ?~(s ~ (rush u.s dem))))
  =/  cnt  |=(k=@t `@ud`=/(v (~(get by p.j) k) ?:(?=([~ %n *] v) (fall (rush p.u.v dem) 0) 0)))
  =/  a  (fall (str 'a') '')
  ?:  =('back' a)
    =/  t  (str 'to')
    ?~  t  `[%back ~]
    =/  p  (slaw %p u.t)
    ?~(p ~ `[%back p])
  ?:  =('vane' a)
    =/(v (str 'v') ?~(v ~ ?.(((sane %tas) u.v) ~ `[%vane u.v])))
  ?:  |(=('pact' a) =('break' a) =('gift' a))
    =/  p  (biff (str 'to') |=(t=@t (slaw %p t)))
    ?~  p  ~
    ?:  =('pact' a)   `[%pact u.p]
    ?:  =('break' a)  `[%break u.p]
    `[%gift u.p ?:(=(`'e' (str 'w')) %e %s) (cnt 'n')]
  =/  k  (pos 'k')
  ?~  k  ~
  ?+  a  ~
    %claim   `[%claim u.k]
    %moon    `[%moon u.k]
    %grow    `[%grow u.k]
    %haunt   `[%haunt u.k]
    %muster  `[%muster u.k (cnt 'n')]
    %send    =/(t (pos 'to') ?~(t ~ `[%send u.k u.t (cnt 'n')]))
  ==
--
