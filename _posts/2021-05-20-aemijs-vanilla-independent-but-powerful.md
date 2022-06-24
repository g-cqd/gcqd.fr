---
layout: post
title:  "aemiJS, vanilla, independent but powerful"
date:   2021-05-20 20:20:20 +0200
categories: development
thumbnail: 21/05/20/aemijs-vanilla-independent-but-powerful.svg
image:
    path: /assets/images/thumbnails/21/05/20/aemijs-vanilla-independent-but-powerful.opengraph.jpg
    width: 1440
    height: 754
    alt: "aemiJS, vanilla, independent but powerful"
description: "A full-featured set of vanilla JavaScript libraries for web development."
author: "Guillaume COQUARD"
---

## Introduction

As part of my web development learning journey, I came across many and many features to build but I always kept one thing in mind: use as few external libraries, frameworks and other dependencies as possible. Therefore, [aemiJS][aemijs] comes with no dependencies, it is written in vanilla and modern JavaScript and actively developed to support [NodeJS](https://nodejs.org/en), [EcmaScript Modules](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Modules) and later [NodeJS ES Modules](https://nodejs.org/api/esm.html) syntax in addition to [Deno Modules](https://deno.land/#third-party-modules).

AemiJS is structured as a Git repository with long-living branch. Actually, it includes [es-module][aemijs-esm] and [node-module](https://github.com/aemi-dev/aemijs/tree/node-module) only. Each branch includes as much features as possible from every other unless there is no good reason or no compatibility at all, i.e. [DOM](https://github.com/aemi-dev/aemijs/blob/es-module/src/dom.js) features has nothing to do in Node branch. However, some features have to be tweaked according to their running environment (as below `ExtendedWorker`, `Dataset` or [`Utils#getUID`](https://github.com/aemi-dev/aemijs/blob/node-module/src/utils.js#L86) method).

## [`ExtendedWorker`][eworker]

`ExtendedWorker` is one of the main features of aemiJS. It straightforwardly consists in a wrapper for a [`Worker`](https://developer.mozilla.org/en-US/docs/Web/API/Worker) that enables transferring workload to the `Worker` and receive the computed result wrapped in a [`Promise`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise). Nothing is more annoying that dealing with event listeners communication when you have to use efficiently Workers. To do so, you just have to include the [`Multithread-worker.js`](https://github.com/aemi-dev/aemijs/blob/es-module/src/multithread-worker.js) script in constructor arguments or via [`importScripts`](https://developer.mozilla.org/en-US/docs/Web/API/WorkerGlobalScope/importScripts) in the Worker file. Also, the `ExtendedWorker` truly enhances worker usage experience by allowing passing worker content directly in `ExtendedWorker` constructor. What could be more appealing than that?

However, [Node already gives the ability to pass worker content through the constructor](https://nodejs.org/api/worker_threads.html#worker_threads_class_worker) but aemiJS provides the [Promise feature through `ExtendedWorker` even in Node](https://github.com/aemi-dev/aemijs/blob/node-module/src/multithread.js#L5). So, still a big deal.

## [`Dataset`][dataset]

AemiJS also tries to deal with big amounts of data and in this way provides a basic [`Dataset`][dataset] Handler primarily designed to ease preprocessing of datas for machine learning. This feature is still in early stages of development but could be really helpful.

## [Element Creation Shorthand](https://github.com/aemi-dev/aemijs/blob/es-module/src/dom.js#L143)

Once upon a time, web developers used to write raw HTML. But not anymore, you could use Vue, React or Angular and spend quite a lot of time to understand and learn these frameworks or you could also just use… `ecs`. What is that? Just a tiny shorthand for Element creation. It accepts whatever you could insert in a HTML raw code but you can also directly insert EventListeners, dynamic attributes or make your element children depend on Promise resolution. Being on JavaScript side allows also to benefit of everything the language provides. So, it’s easier to use and less demanding.

## Other stuffs

AemiJS also provides:

- an [in-worker Markdown Parser](https://github.com/aemi-dev/aemijs/blob/es-module/src/content.js#L6) that fetches the marked Markdown parser library from a CDN by default but you can overwrite it to set your own in place ;
- a [custom short-code manager](https://github.com/aemi-dev/aemijs/blob/es-module/src/content.js#L39) that allows to place a short-code and it will call a function you should predefine before and display the processed result in place ;
- a [functional-oriented array implementation](https://github.com/aemi-dev/aemijs/blob/es-module/src/functional.js#L25), accompanied by a [pipe](https://github.com/aemi-dev/aemijs/blob/es-module/src/functional.js#L7) and [compose](https://github.com/aemi-dev/aemijs/blob/es-module/src/functional.js#L18) function ;
- a [shorthand to wait for common page events or create custom delayed callbacks](https://github.com/aemi-dev/aemijs/blob/es-module/src/loading.js#L7).

[aemijs]: https://github.com/aemi-dev/aemijs/
[aemijs-esm]: https://github.com/aemi-dev/aemijs/tree/es-module
[eworker]: https://github.com/aemi-dev/aemijs/blob/es-module/src/multithread.js#L5
[dataset]: https://github.com/aemi-dev/aemijs/blob/es-module/src/dataset.js#L296

