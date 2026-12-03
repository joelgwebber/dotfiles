---
id: dots-b60b
title: Fish slow to print shell prompt on process exit (Mac laptop)
status: hairy
type: bug
priority: 3
created: '2026-12-03T20:01:34Z'
---

Not sure why -- looks like it might be hitting the network for something when it shouldn't be? I've tried this in ~ and other directories with direnv adding environment context, and it seems pretty consistently slow. Even a simple command like `ls` is slow after exit, taking ~500-1000ms. It was also worse while on a plane the other day, so I'm assuming the network's involved.
