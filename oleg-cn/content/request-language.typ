#import "../common.typ": *

= 请求气象产品的一门委托语言及其解释方案 <oleg-request-language>

#note[原文：#link("https://okmij.org/ftp/Scheme/Request-Language.html")[A delegation language to request weather products and a scheme of its interpretation]，作者最后更新于 1998 年 10 月 9 日。]

1998 年#link("http://www.wins.uva.nl/research/func/icfp.html")[函数式程序设计国际会议]（ICFP'98）上的一份展板报告 \
马里兰州巴尔的摩，Mt. Washington 会议中心，1998 年 9 月 27–29 日

== 什么是 #emph[Metcast]

- 一个分发气象信息的请求—应答兼订阅（#emph[频道]）系统
- MIME 和 HTTP 在气象领域中的#emph[投影] \
  Metcast 把气象产品打包成 MIME 消息，依靠 http/smtp 来分发、散发、发布和广播这些消息

Metcast 提供：

- 气象观测报告、预报和警示（METAR、SPECI、SIGMET、TAF）
- 热带气旋及其他警报
- 卫星图像
- 当前及预报的气压、温度、风速和风向……#emph[网格]

== Metcast 的请求语言

Metcast 客户端用这门#emph[语言]在 POST 出去的请求中向服务器表达意愿。这门语言：

- 隐含一个特定的关注区域 \
  这个区域也可以是整个地球
- 在#emph[上下文]中解释每个短语 \
  关注区域是最顶层的上下文 \
  其下可以有子（嵌套的）上下文
- 顾及产品的不同#emph[方面]：地理配准、层、类型、时间
- 顾及产品的不同#emph[类型]： \
  网格、三维数据、点数据、区域（多边形）数据、卫星图像 \
  每种产品 ⇒ 各有其请求规格
- 免得用户把所有参数都写出来 \
  ⇒
- 从各种配置（profile）和默认值中#emph[推断]出缺失参数的值； \
  这些配置和默认值适用于某一产品类别、某些用户、当前事务中请求的所有产品，等等

== 例子

三个请求语言#emph[短语]：

```scheme
     (some-area
        (bounding-box  90.0 178W -90.0 179E)
        (source FNMOC)
        (model NOGAPS)(resolution 1.0)
        (products
          ((geopotential-height)
            (layer isobar 500)(tau 6))
          ((geopotential-height)
            (layer msl)(tau 6))
          ((temperature)
            (layer isobar 1000)(tau 6)
            (model NORAPS))
          (METAR) (SIGMET)))
```

```scheme
     (Area51
       (use special-area-51))
```

```scheme
     (Area51
       (use special-area-51) (user 007)
       (products (TAF)))
```

== 实现

+ “编译”
  - 把头部应用到体上，从而把对象反序列化
  - 对请求作栈式编译
+ “解释”
  - 把产品请求转换为产品 promise
  - 推导出#emph[完整的]查询参数集，查询数据库
+ 执行
  - 调用这些 promise，组装一个多部分的 MIME 应答 \
    （如果有多个 promise 的话）

== 走一遍示例事务

=== 初始请求

```scheme
     (some-area
       (bounding-box  90.0 178W -90.0 179E)
       (model NOGAPS)(resolution 1.0)
       (products
         (geopotential-height
            (layer isobar 500)(tau 12))
         (temperature
            (source NOAA)
            (model NOGAPS) (layer msl))))
```

请注意，请求中的每个句子都是 `(object-name argument...)` 的格式。服务器内化（也就是编译）一个句子时，在当前环境中查找名为 `OBJ-LOADER:object-name` 的构造器，并把这个构造器应用到 `argument...` 上。换句话说，服务器把请求中提到的每个对象#emph[反序列化]。

=== 初始的栈

这是服务器的初始环境，它为每个请求规定了#emph[全局默认值]。

```scheme
     (OBJ-LOADER:products . #<procedure #x1006ECB3>)
     (OBJ-LOADER:bounding-box . #<procedure #x1006ECA8>)
     (OBJ-LOADER:model . #<procedure #x1006EC00>)
     (OBJ-LOADER:source . #<procedure #x1006EBF5>)
     (executor . #<procedure serve-grids>)
     (center-id . 58)
     (process-id . 58)
     (resolution . 1.)
     (grid-id . 240)
     (pressure (product-GRIB-code . 1))
     (geopotential-height (product-GRIB-code . 7))
     (temperature (product-GRIB-code . 11))
     (GlobalWarnings
       (executor . #<procedure serve-global-warnings>))
     (SIGMET
       (executor . #<procedure perform-SIGMET-request>)
              (mime-type . "text/x-omf-advisories"))
     (|Env Name Key!| . "*** initial env ***"))
```

=== 栈式编译之后

示例请求经过预编译、其中的对象都载入之后，#emph[当前环境]如下。

```scheme
     (products
       (geopotential-height (layer isobar 500) (tau 12))
       (temperature (source NOAA) (model NOGAPS)
         (layer msl)))

        ;  顶层的请求上下文
      (resolution . 1.) ; 请求的默认值

      (process-id . 58) ; 模式的默认值

      (resolution . 2.5)
      (grid-id . 223)

        ; 注意 bounding-box 的内部格式
      (bounding-box . #(90. -178. -90. 179.))
      (area-id . some-area)

        ;  从标准前奏继承而来
      (OBJ-LOADER:products . #<procedure #x1006ECB3>)
      (center-id . 58)
      (process-id . 58)
      (resolution . 1.)
      (grid-id . 240)
    ; 等等，见上
```

=== 处理第一个请求

提交的请求编译好之后，服务器转而处理其中的产品请求子句，对它们递归地作栈式编译。下面是第一个产品请求完全载入之后栈的样子：

```scheme
     ((tau . 12)            ; 产品规格
      (layer isobar 500)
      (product-GRIB-code . 7)       ; ……即位势高度
       (g3)     ; 标记！

      (products
        (geopotential-height (layer isobar 500) (tau 12))
        (temperature (source NOAA) (model NOGAPS)
         (layer msl)))

        ; 从顶层的请求上下文继承而来
      (resolution . 1.)        ; 请求的默认值
      (process-id . 58)     ; 模式的默认值
      (resolution . 2.5)
      (grid-id . 223)

      (bounding-box . #(90. -178. -90. 179.))
      (area-id . some-area)
        ...
      (center-id . 58)      ; 全局默认值
      (process-id . 58)
      (resolution . 1.)
      (grid-id . 240)

     (geopotential-height (product-GRIB-code . 7))
     (temperature (product-GRIB-code . 11))
     (|Env Name Key!| . "*** initial env ***"))
```

用这个环境发出如下的数据库查询：

```
     AREA_ID=some-area
     MODIFIED_SINCE=0
     BOUNDING_BOX=90. -178. -90. 179.
     OUTPUT_FILE=/var/tmp/baaa12089
     PARAMETER=7
     CENTER=58 0 58
     LAYER=100 500
     GRID_ID=223
     TAU=12
     RESOLUTION=1. 1.
```

有些数据库键（原文以粗体标出，这里是 `GRID_ID` 和 `RESOLUTION`）在环境中出现了好几次，分属不同#emph[深度]的默认值。查询选用其中最具体的，也就是默认程度最低的那个值。

=== 解释 `temperature` 请求

第二个产品请求的处理方式类似。服务器编译它，并把它载入环境：

```scheme
     ((layer . msl)         ; 产品规格
      (process-id . 58)
      (resolution . 2.5)
      (grid-id . 223)          ; 模式的默认值

      (center-id . 59)
      (subcenter-id . 0)
      (product-GRIB-code . 11)  ; ……即温度

      (g4)  ; 标记！
      ...
      (resolution . 1.)           ; 请求的默认值

      (process-id . 58)         ; 模式的默认值

      (resolution . 2.5)
      (grid-id . 223)
      (bounding-box . #(90. -178. -90. 179.))
      (area-id . some-area)
      ...
      (center-id . 58)         ; 全局默认值

      (process-id . 58)
      (resolution . 1.)
      (grid-id . 240)
       ...
      (|Env Name Key!| . "*** initial env ***"))
```

然后用这个环境查找查询所需的全部键：

```
     AREA_ID=some-area
     MODIFIED_SINCE=0
     BOUNDING_BOX=90. -178. -90. 179.
     OUTPUT_FILE=/var/tmp/daaa12089
     PARAMETER=11
     CENTER=59 0 58
     LAYER=102
     GRID_ID=223
     TAU=0
     RESOLUTION=2.5 2.5
```

（原文以粗体标出了 `CENTER` 及其值 `59`、`GRID_ID` 和 `RESOLUTION`。）

请注意，环境中不仅有简单的值，还有过程；这些过程可以往环境里添加新的绑定，或者遮蔽旧的绑定。

== 参考文献

本报告的#link("https://okmij.org/ftp/papers/RequestLang.ps.gz")[一页摘要]（`.ps.gz`，5K）

Metcast 主页 \
#link("http://www.metnet.navy.mil/Metcast/")

请求语言规范 \
#link("http://www.metnet.navy.mil/Metcast/Request-Lang.html")

#link("https://okmij.org/ftp/Communications.html#cpp.advio")[Vocabulary 包]（已收入本文集的《通信》），带动态“继承”路径的（多态／同质）字典

#link("https://okmij.org/ftp/Scheme/util.html#env")[Scheme 中的层次式存储库]（已收入本文集的《Scheme 实用函数》） \
它实现了请求语言的“栈”

Metcast 服务器的 URL \
#link("http://www.metnet.navy.mil/cgi-bin/oleg/server")
