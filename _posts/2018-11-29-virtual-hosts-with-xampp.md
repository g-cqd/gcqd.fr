---
layout: post
title:  "Virtual Hosts with XAMPP"
date:   2018-11-29 09:09:09 +0200
categories: development
thumbnail: 18/11/29/virtual-hosts-with-xampp.svg
image:
    path: /assets/images/thumbnails/18/11/29/virtual-hosts-with-xampp.opengraph.jpg
    width: 1440
    height: 754
    alt: "Virtual Hosts with XAMPP"
description: "A simple tutorial to set virtual hosts with XAMPP on macOS."
author: "Guillaume Coquard"
---


**This article provides some help to those who needs to set up virtual hosts with XAMPP on macOS.**

## Edit `/etc/hosts` macOS system file

First, you need to edit `/etc/hosts` file.  
To do, let’s follow these instructions :

- Go to : Go > Go to folder : in finder
- Then type `/etc`
- Find `hosts` file
- Open file with text editor like [Atom](https://atom.io/), [Sublime](https://www.sublimetext.com), [Visual Studio Code](https://code.visualstudio.com) or even TextEdit

Add to the end of file : KEEP LOCALHOST LINES

```
127.0.0.1	domainNameofYourFirstSite
127.0.0.1	domainNameofYourSecondSite

... Repeat it as long as you want
```

## Edit `httpd-vhosts.conf` XAMPP file

Second, you need to edit `/Applications/XAMPP/xamppfiles/etc/extra/httpd-vhosts.conf`  
You should see something like this :

```apache
<VirtualHost *:80>
	ServerAdmin webmaster@dummy-host.example.com
	DocumentRoot "/Applications/XAMPP/xamppfiles/docs/dummy-host.example.com"
	ServerName dummy-host.example.com
	ServerAlias www.dummy-host.example.com
	ErrorLog "logs/dummy-host.example.com-error_log"
	CustomLog "logs/dummy-host.example.com-access_log" common
</VirtualHost>
```

```apache
<VirtualHost *:80>
	ServerAdmin webmaster@dummy-host2.example.com
	DocumentRoot "/Applications/XAMPP/xamppfiles/docs/dummy-host2.example.com"
	ServerName dummy-host2.example.com
	ErrorLog "logs/dummy-host2.example.com-error_log"
	CustomLog "logs/dummy-host2.example.com-access_log" common
</VirtualHost>
```

We have to save original way of working, so change the first on to get :

```apache
<VirtualHost *:80>
	ServerName localhost
	DocumentRoot "/Applications/XAMPP/xamppfiles/htdocs"
	<Directory "/Applications/XAMPP/xamppfiles/htdocs">
		Options Indexes FollowSymLinks Includes execCGI
		AllowOverride All
		Require all granted
	</Directory>
	ServerAlias localhost
</VirtualHost>
```

Then you can add any different hosts by this way :

```apache
<VirtualHost *:80>
	ServerName DomainNameofYourSite
	DocumentRoot "PathToYourSiteFiles"
	<Directory "PathToYourSiteFiles">
		AllowOverride All
		Require all granted
	</Directory>
	ServerAlias DomainNameofYourSite
</VirtualHost>
```

## Edit `httpd.conf` XAMPP file

Thirdly, edit `/Applications/XAMPP/xamppfiles/etc/httpd.conf` and uncomment (remove `#` character at beginning) of `#Include etc/extra/httpd-vhosts.conf`

Then, you have to change User which run server at :

```apache
User deamon
Group deamon
```

to

```apache
User yourSessionUsername
Group deamon
```

#### Then you can restart Apache Server of XAMPP and if you have an index.\[html/php\] file at paths of your sites, you can access them with browser by reaching your defined domain names.
