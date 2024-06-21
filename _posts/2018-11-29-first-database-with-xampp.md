---
layout: post
title:  "First Database with XAMPP"
date:   2018-11-29 10:10:10 +0200
categories: development
thumbnail: 18/11/29/first-database-with-xampp.svg
image:
    path: /assets/images/thumbnails/18/11/29/first-database-with-xampp.opengraph.jpg
    width: 1440
    height: 754
    alt: "First Database with XAMPP"
description: "A simple tutorial to set up a MySQL database with XAMPP on macOS."
author: "Guillaume Coquard"
---


> _This article provides a tutorial to set up a first database and create a new user on a new macOS XAMPP installation._
>
> _If you didn’t set up your XAMPP host yet, you can follow previous tutorial to edit [XAMPP Virtual Hosts](https://www.originecode.fr/developpement/virtual-hosts-xampp/)._

## 1. Meet `phpmyadmin`


_NB: Best browsers to code are Chrome-like browsers:_ [_Google Chrome_](https://www.google.com/chrome/)_,_ [_Microsoft Edge_](https://www.microsoftedgeinsider.com/)_._

- Go to [`http://localhost/phpmyadmin`](http://localhost/phpmyadmin) in your favorite browser.
- Go to User Accounts tab.
- Create a new user with all-privileges and grant him access to `%` hosts and `localhost`. Don’t create associated database. It’s mostly useless.

## 2. Create your database

- Create a database with a `utf8-general-cli` encoding format.

## 3. Modify `config.inc.php` file


- Edit `/Applications/XAMPP/xamppfiles/phpmyadmin/config.inc.php`.
- Change user and add your password.
- Switch `AllowNonPassword` to false.
- Switch `compress` to true.

## 4. Restart Apache Servers

## 5. Get Back to `phpmyadmin`

- Remove all other users privileges.
