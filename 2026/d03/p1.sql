declare @r nvarchar(max) = N'#####
#####
#####
#####
#####';

DECLARE @vals TABLE (y INT, x INT, PRIMARY KEY (x, y));

INSERT INTO @vals (y, x)
SELECT
    s.ordinal AS y,
    v.x
FROM STRING_SPLIT(REPLACE(@r, CHAR(13), ''), CHAR(10), 1) AS s
CROSS APPLY
(
    SELECT
        g.value AS x,
        SUBSTRING(s.value, g.value, 1) AS val
    FROM GENERATE_SERIES(1, CONVERT(INT, LEN(s.value))) AS g
) AS v
WHERE
    v.val = '#';

WITH
tops AS 
(
    SELECT
        v_top.x AS top_x, v_top.y AS top_y,
        v_bottom.y AS bottom_y,
        v_bottom.y - v_top.y AS line_len
    FROM @vals AS v_top
    INNER JOIN @vals AS v_bottom ON
        v_bottom.x = v_top.x
        AND v_bottom.y > v_top.y
)
SELECT
    COUNT(*)
FROM tops AS t_left
WHERE
    EXISTS
    (
        SELECT
            *
        FROM tops AS t_right
        WHERE
            t_right.top_x = (t_left.top_x + t_left.line_len)
            AND t_right.top_y = t_left.top_y
            AND t_right.bottom_y = t_left.bottom_y
    );
