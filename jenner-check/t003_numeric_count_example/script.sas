/* Load numbers.csv inline (originally a sibling CSV file referenced by
   the plain-SQL script below) so the bundle is self-contained. */
DATA work.numbers;
	infile datalines dsd dlm=',' truncover;
	input Year_1 Year_2 Year_3 Year_4 Year_5 Year_6;
	datalines;
54,14,45,47,75,41
74,10,55,35,78,58
96,41,220,25,54,99
25,49,47,85,66,105
152,84,88,44,32,45
21,74,9,11,28,63
;
RUN;

/* --numbers.csv
   --Sum all columns and produce a total column */

PROC SQL;
SELECT DISTINCT
	(SELECT SUM(Year_1) FROM numbers) AS C1,
	(SELECT SUM(Year_2) FROM numbers) AS C2,
	(SELECT SUM(Year_3) FROM numbers) AS C3,
	(SELECT SUM(Year_4) FROM numbers) AS C4,
	(SELECT SUM(Year_5) FROM numbers) AS C5,
	(SELECT SUM(Year_6) FROM numbers) AS C6,
	SUM(Year_1 + Year_2 + Year_3 + Year_4 + Year_5 + Year_6) AS Total
FROM numbers;
QUIT;
