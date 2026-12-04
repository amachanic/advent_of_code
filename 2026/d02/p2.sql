--Always start on an r
declare @r nvarchar(max) = N'r' + 
    N'groovyyoyo';

declare @pos table (curr char(1), nxt char(1), p tinyint, primary key (curr, nxt));

with
pos (letter, p) as
(
    select 'r', 1
    union all
    select 'o', 2
    union all
    select 'y', 3
    union all
    select 'g', 4
    union all
    select 'b', 5
    union all
    select 'v', 6
)
insert into @pos
select 
    st.letter as curr,
    ed.letter as nxt,
    case
        when ed.p - st.p > 0 then ed.p - st.p
        else ed.p - st.p + 6
    end as p
from pos as st, pos as ed;

select
    sum(p.p) as moves
from
(
    select
        y.curr,
        lead(y.curr) over (order by y.pos) as nxt
    from
    (
        select
            substring(@r, g.value, 1) as curr,
            row_number() over
            (
                order by
                    case substring(@r, g.value, 1)
                        when 'r' then 0
                        when 'v' then 1
                        when 'b' then 2
                        when 'g' then 3
                        when 'y' then 4
                        when 'o' then 5
                    end
            ) as pos
        from generate_series(convert(int, 1), convert(int, len(@r)), 1) as g
    ) as y
) as x
inner join @pos as p on
    p.curr = x.curr
    and p.nxt = x.nxt
where
    x.nxt is not null;
