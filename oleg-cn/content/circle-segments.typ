#import "../common.typ": *

= 判定地球上两块区域是否相交 <oleg-circle-segments>

#note[原文：#link("https://okmij.org/ftp/Algorithms/circle-segments-intersect-p.html")[Finding out if two areas on the globe intersect]，作者最后更新于 2020 年 4 月 1 日。]

我们给出一个只有一行的算法，判定圆上的两段弧是否相交，并把它推广到判定地球上的两块矩形区域是否相交。这个问题牵扯一大堆微妙的边界情形，算法却简单得令人难以置信。作为应用，我们展示一个用 SQL 存储过程写的实现和一个 GIS 的 SQL 查询示例。这个算法是在格林尼治时间 1998 年 8 月 28 日（星期五）01:21:34 推导出来的。

- 引言
- 问题的例子
- 算法
- 算法的证明：正方向
- 算法的证明：反方向
- 一个应用示例：GIS 数据库查询

== 引言

判定地球上两块“矩形”区域是否相交，比看上去要复杂得多。难处在于经度会绕回：越过国际日期变更线时，经度从 180 度（即 `180E`）一下子跳到 -180 度。纬度不会绕回。因此，本文的正文集中讨论一维的问题：判定圆上的两段弧是否相交。最后一节再推广到经纬度矩形和地理信息系统。

为了标识圆上的点，我们选一个点作原点，其他点用它们（到原点）的角距离来指称：即“经度”。经度以度为单位，从原点起按逆时针方向量。必要时加上或减去 360，把经度保持在 `[-180,180)` 范围内。

圆上的弧 `X` 由它的左端 `Lx` 和右端 `Rx` 确定。换句话说，弧 `[Lx, Rx]` 从点 `Lx` 开始，按逆时针方向一直延伸到点 `Rx`。点 `Lx` 的坐标——经度——可以小于、等于或者#emph[大于]点 `Rx` 的坐标。我们假定所有的弧都不退化（即两个端点不同），而且比整个圆短。如果一段弧包含另一段弧的某个#emph[内]点，我们就说这两段弧相交。

== 问题的例子

下面的例子说明，判定相交一点也不显然。

```
Segment A      Segment B     Intersect?
 [1, 10]        [15, 20]        NO
 [10,1]         [15, 20]        YES
 [5, 6]         [4, 7]          YES
 [6, 5]         [4, 7]        still YES
 [178, -178]    [179, -179]     YES
 [-178, 178]    [179, -179]     NO
 [178, -178]    [-170, -100]    NO
 [-178, 178]    [-170, -100]    YES
```

（表头的意思是：弧 A、弧 B、是否相交；YES 为相交，NO 为不相交，still YES 为仍然相交。）

要设计出一个只涉及 `La`、`Lb`、`Ra` 和 `Rb` 的不等式，使它恰好在两段弧相交时成立，相当困难。

== 算法

设给定两段弧：弧 A `[La, Ra]` 和弧 B `[Lb, Rb]`。我们假定经度 `La`、`Ra`、`Lb` 和 `Rb` 都是 `[-180,180)` 内的数。

那么

```
diff(Ra-La) + diff(Lb-Ra) + diff(Rb-Lb) + diff(La-Rb) = 360
```

当且仅当弧 `A` 和 `B` 不相交。

这里 `diff x` 就是 `x mod 360`。它把 `x` 规范到 `[0,360)` 之内。也就是说，

```
diff x  = x       if x >= 0
          360+x   otherwise
```

算法就是这么简单：只要算出四个差，加上 360 使它们都为正。如果这四个数加起来等于 360，所讨论的两段弧就#emph[不]相交。

== 算法的证明：正方向

现在我们来证明：如果弧 `A` 和 `B` 不相交，上面四个 `diff` 项之和就等于 360。

设 `[La, Ra]` 和 `[Lb, Rb]` 不相交。从点 `La` 出发沿逆时针方向走，依次遇到的点是：`La`、`Ra`、`Lb`、`Rb`，然后回到 `La`。这意味着弧 `[La, Ra]`、`[Ra, Lb]`、`[Lb, Rb]` 和 `[Rb, La]` 两两不相交，合起来正好是整个圆。函数 `diff x` 的设计，使得 `diff (Rx-Lx)` 就是弧 `[Lx, Rx]` 的长度。这个（角）长度是 \[0,360) 内的一个数。于是 `diff(Ra-La)`、`diff(Lb-Ra)`、`diff(Rb-Lb)` 与 `diff(La-Rb)` 之和就是整个圆的长度。

== 算法的证明：反方向

反过来，如果四个 `diff` 项之和等于 360，那么两段弧不相交。我们用反证法来证明。

设这个和等于 360，而两段弧相交。要考虑的主要情形有三种：(i) 弧 `B` 整个在弧 `A` 之内（或者反过来）；(ii) 弧 `A` 包含 `Lb`，但不包含 `Rb`；(iii) 弧 `A` 包含两个端点 `Lb` 和 `Rb`，但不包含整个 `[Lb, Rb]`。

情形 1：弧 `B` 整个在弧 `A` 之内。从 `La` 出发沿逆时针方向走，会依次经过点 `Lb`、`Rb`、`Ra`，再回到 `La`。注意到对 `x > 0` 有 `diff(-x) + diff x = 360`，我们可以写出：

```
diff (Lb-Ra)
   = 360 - diff(Ra-Lb)
   = 360 - diff(Rb-Lb) - diff(Ra-Rb)
diff (La-Rb)
   = 360 - diff(Rb-La)
   = 360 - diff(Rb-Lb) - diff(Lb-La)
diff (Ra-La)
   = diff(Lb-La) + diff(Rb-Lb) + diff(Ra-Rb)
```

于是

```
diff(Ra-La) + diff(Lb-Ra) + diff(Rb-Lb) + diff(La-Rb) = 720
```

这与我们假设这个和为 360 相矛盾。

情形 2：弧 A 包含 `Lb`，但不包含 `Rb`。这意味着 `Rb` 必定不同于 `La`，`Lb` 必定不同于 `Ra`。像情形 1 那样走一圈，得到的点序列是：`La`、`Lb`、`Ra`、`Rb`、`La`。因此

```
diff (Ra-La)
   = diff(Lb-La) + diff(Ra-Lb)
diff (Lb-Ra)
   = 360 - diff(Ra-Lb)
diff (Rb-Lb)
   = diff(Ra-Lb) + diff(Rb-Ra)
diff (La-Rb)
   = 360 - diff(Rb-La)
   = 360 - diff(Lb-La) - diff(Ra-Lb) - diff(Rb-Ra)
```

这意味着和

```
diff(Ra-La) + diff(Lb-Ra) + diff(Rb-Lb) + diff(La-Rb) = 720
```

而不是我们起初假设的 360。

情形 3：弧 A 包含 `Lb` 和 `Rb` 两点，但不包含两点之间的所有点；例如：`[6, 5]` 和 `[4, 7]`。从 `La` 出发沿逆时针方向走，依次经过点 `La`、`Rb`、`Lb`、`Ra`，再回到 `La`。考虑等式

```
diff(Rb-La) + diff(Lb-Rb) + diff(Ra-Lb) + diff(La-Ra) = 360
```

它的右边看上去和我们要求的和几乎一样：#footnote[译注　原文如此。按上下文，与所求之和几乎一样的应是这个等式的左边。]

```
diff(Ra-La) + diff(Lb-Ra) + diff(Rb-Lb) + diff(La-Rb)
```

不过，所有的差都是“反”的：是 `diff (Ra-La)` 而不是 `diff (La-Ra)`，等等。记住对 `x > 0` 有 `diff x = 360 - diff(-x)`，就得到

```
diff(Ra-La) + diff(Lb-Ra) + diff(Rb-Lb) + diff(La-Rb) = 1080
```

这是四个端点互不相同的情况。如果 `La` 和 `Rb` 相同，这个和等于 720。`Lb` 和 `Ra` 相同时也一样。无论哪种情况，结果都与我们最初的假设相矛盾。既然我们假设了弧 `A` 和 `B` 相交，一段弧就必定包含另一段弧的某个内点。由此可知，`Lb` 和 `Ra` 相同时，`La` 和 `Rb` 不可能也相同。

证毕。

== 一个应用示例：GIS 数据库查询

这个相交算法用在了一个投入生产的地理信息系统中。其中一个数据库存放卫星图像。描述卫星图像的属性中，有一项是它的经纬度矩形包围盒。用户可以选定一块感兴趣的区域（同样是一个经纬度矩形），查出相关的卫星图像，即包围盒与感兴趣的区域相交的那些图像。如果感兴趣的区域是一个圆或复杂的多边形，可以把它内接于一个经纬度矩形，再用上面的算法。这时检测可能误报相交，但绝不会漏报。因此，经纬度矩形相交的方法，可以用作检测地球上复杂区域是否相交的第一道筛选。

下面是从生产代码中摘出的一个查询模板。这个查询返回与用户给定的经纬度矩形相交的所有卫星图像的包围盒和描述。用户给定的矩形由两个角点确定：`(NLAT, WLON)` 和 `(SLAT,ELON)`。

```sql
SELECT lat_n, lat_s, lon_w, lon_e, descr
FROM ImageDescr
WHERE
  (SELECT image_descr FROM Timestamps) >= '2002-06-07 16:47'
  AND lat_s <= 'NLAT' AND lat_n >= 'SLAT'
  AND q_lon_intersect(lon_w,lon_e,WLON,ELON) <> 360
ORDER BY lat_n, lat_s, lon_w, lon_e
FOR READ ONLY;
```

这个查询依靠下面的存储过程 `q_lon_intersect()`，它原原本本地实现了弧的相交算法：

```sql
-- 存储过程 q_lon_intersect(lon_w,lon_e,Query_WLON,Query_ELON)
-- 判定两段圆弧 [lon_w, lon_e] 与 [Query_WLON, Query_ELON] 是否相交。
-- lon_w < lon_e 与 lon_w >= lon_e 两种情况它都能正确处理
-- （Query_WLON 与 Query_ELON 也一样）。
-- 本过程的结果不等于 360 时，两段圆弧相交。

CREATE PROCEDURE q_lon_intersect
        (La SMALLFLOAT, Ra SMALLFLOAT, Lb SMALLFLOAT, Rb SMALLFLOAT)
        returning SMALLFLOAT;
DEFINE d1, d2, d3, d4 SMALLFLOAT;
LET d1, d2, d3, d4 = Ra-La, Lb-Ra, Rb-Lb, La-Rb;
RETURN  CASE WHEN d1 < 0 THEN 360 + d1 ELSE d1 END +
        CASE WHEN d2 < 0 THEN 360 + d2 ELSE d2 END +
        CASE WHEN d3 < 0 THEN 360 + d3 ELSE d3 END +
        CASE WHEN d4 < 0 THEN 360 + d4 ELSE d4 END;
END PROCEDURE
DOCUMENT 'Compute a SMALLFLOAT that can tell if two circle segments',
         'intersect. If they do, the result of this procedure is',
         'NOT equal to 360.'
WITH LISTING IN '/tmp/sql.complile.log';
```
