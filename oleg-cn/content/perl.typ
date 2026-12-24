#import "../common.typ": *

= Perl 杂篇 <oleg-perl>

#note[原文：#link("https://okmij.org/ftp/Perl/")[Perl Miscellanea]（页面标题 Perl Programming），作者最后更新于 2001 年 12 月 7 日。]

#link("https://okmij.org/ftp/Perl/do-sh.pl-txt")[`do-sh.pl`] \
#link("https://okmij.org/ftp/Rem-http-sh.html")[通过 HTTP 使用远程“命令提示符”（#emph[rsh]、伪 telnet）]（已收入本文集的《基于 HTTP 的远程“命令提示符”（伪 telnet）》）

#link("https://okmij.org/ftp/Perl/MCHFS-server.pl-txt")[`MCHFS-server.pl`] \
#link("https://okmij.org/ftp/USENIX99/")[HTTPFS 网络文件系统]（已收入本文集的《基于 HTTP 的网络文件系统：远程访问和修改文件与“文件”》）的一个服务器，把所在计算机的整个文件系统“导出”给远程客户。

#link("https://okmij.org/ftp/Perl/HFS822-server.pl-txt")[`HFS822-server.pl`] \
另一个 HTTPFS 服务器，提供对结构化文档（一封电子邮件）的只读访问，就像它是文件系统里的一个#emph[目录]一样。

#link("https://okmij.org/ftp/Perl/browser-editor.pl-txt")[`browser-editor.pl`] \
一个极简单的 CGI 脚本，用来在网页浏览器里编辑远程文件。

#link("https://okmij.org/ftp/Perl/Update-w-Taker.pl-txt")[`Update-w-Taker.pl`]（服务器） \
#link("https://okmij.org/ftp/Perl/uptow.pl-txt")[`uptow.pl`]（客户） \
一个简单的 HTTP #emph[上传]工具。它有点让人想起 Microsoft FrontPage 的服务器扩展。用这个工具，可以把网页、图像、二进制文件等内容从一台计算机推送到另一台。假如源平台是 Winxx/WinNT，可以写一个只有一行的 `.bat` 文件，只要把文件拖放到图标上就能上传。这个工具可以通过 Web 代理和网关工作。因此，能下载网页，照理也就能上传网页。

这个工具在下面这篇文章中有详细介绍，并放在更广的背景下作了讨论：#link("http://www.usenix.org/publications/login/2000-4/features/speaking.html")[Speaking HTTP: A File-Uploader Tool]，USENIX \;login:，第 25 卷第 2 期，2000 年 4 月，第 6–14 页。

== Perl 中的 Scheme，或者说，把 Perl 当作 Scheme

说来出人意料，Perl 和 Scheme 确实有几分相像。本文将演示嵌套表、非真表和循环表，共享的数据结构，不动点组合子和其他组合子，高阶函数和闭包——全用 Perl。就连括号的位置，有时也和 Scheme 记法中的差不多。

=== 版本

当前版本为 1.1，2000 年 4 月 3 日。

=== 参考文献

#link("https://okmij.org/ftp/Perl/Scheme-in-Perl.txt")[一篇 USENET 文章]（已收入本文集的《Perl 中的 Scheme，或把 Perl 当作 Scheme》）（纯文本文件）

=== 其他存档

comp.lang.scheme、comp.lang.perl.misc 新闻组 \
文章 Scheme in Perl, or Perl as Scheme，贴出于 2000 年 4 月 3 日（星期一）12:21:42 PDT。
