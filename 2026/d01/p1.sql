declare @r nvarchar(max) = N'57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76';

declare @t table (num int);
insert into @t (num)
select
    convert(int, replace(value, char(13), ''))
from string_split(@r, char(10));

select
    exp(sum(log(num)))
from
(
    select top(3)
        num, count(*) as c
    from @t
    group by
        num
    order by c desc
) as x;
