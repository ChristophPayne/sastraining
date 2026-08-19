/* Seed sastrain.simple_salesdata inline (originally produced upstream by
   PROC IMPORT of a local CSV) so this bundle is self-contained. Only the
   columns Purchase_Warranty_corr.sas actually touches are needed. */
DATA sastrain.simple_salesdata;
	infile datalines dsd dlm=',' truncover;
	length Purchase_Warranty $14;
	input id Sale_Price_1 Sale_Price_2 Sale_Price_3 Purchase_Warranty $;
	datalines;
1001,8,1,10,No
1002,8,5,9,Yes - 1 Year
1003,7,6,8,No
1004,2,4,2,Yes - 1 Year
1005,4,3,9,Yes - 2 Year
1006,1,2,4,No
1007,1,4,7,Yes - 1 Year
1008,8,8,8,No
1009,8,7,5,Yes - 3 Year
1010,8,3,5,Yes - 1 Year
1011,6,1,8,No
1012,2,2,5,Yes - 1 Year
1013,3,1,5,No
1014,10,1,9,No
1015,5,10,3,Yes - 2 Year
1016,1,6,7,No
1017,2,2,4,No
1018,7,0,7,No
1019,8,1,5,Yes - 1 Year
1020,4,9,0,No
;
RUN;

/* Run PROC CONTENTS to verify var data types after each conv. step */

PROC CONTENTS data=sastrain.simple_salesdata;
RUN;


/* Convert var 'Purchase_Warranty' to numeric values then run corr. analysis */
/* IMPORTANT: Purchase_Warranty contains a special hyphen:
    Unicode U+2013 is the special hyphen and is in dataset and code
    Unicode U+002d is the "regular" hyphen from a standard U.S. QWERTY keyboard
*/

DATA sastrain.simple_salesdata_warranty;
set sastrain.simple_salesdata;
RUN;


PROC SQL;
	UPDATE sastrain.simple_salesdata_warranty
	SET Purchase_Warranty = '0' WHERE Purchase_Warranty = 'No';
	UPDATE sastrain.simple_salesdata_warranty
	SET Purchase_Warranty = '1' WHERE Purchase_Warranty = 'Yes - 1 Year';
	UPDATE sastrain.simple_salesdata_warranty
	SET Purchase_Warranty = '2' WHERE Purchase_Warranty = 'Yes - 2 Year';
	UPDATE sastrain.simple_salesdata_warranty
	SET Purchase_Warranty = '3' WHERE Purchase_Warranty = 'Yes - 3 Year';
	;
QUIT;


/* Create new var as numeric - drop "old" character var */

DATA sastrain.simple_salesdata_warranty;
set sastrain.simple_salesdata_warranty;
purchase_wty = input(Purchase_Warranty, best1.);
drop Purchase_Warranty;
RUN;


/* Correlation analysis - sales price and warranty have small positive correlation */

PROC CORR data=sastrain.simple_salesdata_warranty plots=matrix;
	var Sale_Price_1 Sale_Price_2 Sale_Price_3 ;
	with purchase_wty;
RUN;
