declare @r nvarchar(max) = N'#######
#######
#######
#######
#######
#######
#######';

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
horiz_lines AS
(
    SELECT
        v_left.x AS left_x, v_left.y AS left_y,
        v_right.x - v_left.x AS len,
        v_right.y - v_left.y AS slope
    FROM @vals AS v_left
    INNER JOIN @vals AS v_right ON
        v_right.x > v_left.x
        AND v_right.y >= v_left.y
)
SELECT
    COUNT(*)
FROM horiz_lines AS line_top
INNER JOIN horiz_lines AS line_bottom ON
    line_bottom.len = line_top.len
    AND line_bottom.slope = line_top.slope
    AND line_bottom.left_y > line_top.left_y
    AND line_bottom.left_x = line_top.left_x - line_top.slope
    AND line_bottom.left_y = line_top.left_y + line_top.len;
