/* Load sample of simple_salesdata.csv inline (originally PROC IMPORT from a
   local CSV path) so the bundle is self-contained for the Jenner API. */
DATA sastrain.simple_salesdata;
	infile datalines dsd dlm=',' truncover;
	length Item_1 $10 Item_2 $10 Item_3 $10 Purchase_Date $8 Purchase_Warranty $14 Payment_Method $6;
	input id Item_1 $ Sale_Price_1 Item_2 $ Sale_Price_2 Item_3 $ Sale_Price_3
		Purchase_Date $ Purchase_Warranty $ Payment_Method $;
	datalines;
1001,Bike,8,Chair,1,Chair,10,09/26/24,No,Cash
1002,Chair,8,Desk,5,Toaster,9,12/06/24,Yes - 1 Year,Cash
1003,Piano,7,Chair,6,Desk,8,05/31/24,No,Cash
1004,Shelf,2,Lamp,4,Toaster,2,02/16/24,Yes - 1 Year,Cash
1005,Toaster,4,Lamp,3,Toaster,9,10/08/24,Yes - 2 Year,Check
1006,Lamp,1,Bike,2,Lamp,4,10/01/24,No,Card
1007,Chair,1,Bike,4,Chair,7,11/03/24,Yes - 1 Year,Card
1008,Lamp,8,Desk,8,Toaster,8,01/29/24,No,Card
1009,Chair,8,Chair,7,Table,5,02/13/24,Yes - 3 Year,Cash
1010,Shelf,8,Chair,3,Toaster,5,01/07/24,Yes - 1 Year,Card
1011,Heater,6,Desk,1,Desk,8,02/25/24,No,Card
1012,Shelf,2,Bike,2,Chair,5,01/10/24,Yes - 1 Year,Card
1013,Bike,3,Desk,1,Chair,5,11/30/24,No,Card
1014,Table,10,Toaster,1,Lamp,9,08/17/24,No,Card
1015,Mailbox,5,Toaster,10,Lamp,3,05/20/24,Yes - 2 Year,Card
1016,Desk,1,Toaster,6,Desk,7,08/17/24,No,Cash
1017,Bike,2,Table,2,Toaster,4,04/20/24,No,Card
1018,Shelf,7,Table,0,Toaster,7,12/06/24,No,Card
1019,Desk,8,Mailbox,1,Mailbox,5,06/01/24,Yes - 1 Year,Card
1020,Bike,4,Mailbox,9,Shelf,0,12/13/24,No,Card
1021,Desk,3,Table,5,Desk,1,10/28/24,No,Cash
1022,Mailbox,2,Bike,7,Bike,7,11/07/24,No,Cash
1023,Mailbox,2,Toaster,6,Mailbox,4,07/17/24,Yes - 1 Year,Cash
1024,Chair,1,Toaster,4,Lamp,5,03/23/24,No,Cash
1025,Chair,9,Toaster,7,Toaster,2,04/28/24,No,Card
1026,Chair,4,Toaster,5,Toaster,2,08/14/24,Yes - 2 Year,Card
1027,Desk,5,Chair,2,Bike,3,09/03/24,No,Check
1028,Piano,2,Heater,2,Lamp,5,07/23/24,No,Card
1029,Shelf,4,Toaster,5,Bike,3,07/14/24,Yes - 3 Year,Card
1030,Heater,5,Mailbox,1,Desk,2,02/26/24,No,Card
;
RUN;

/* Review whole item population */
PROC FREQ data=sastrain.simple_salesdata;
	table Item_: / norow nocol nopercent;
RUN;


/* ----- array examples ----- */

/* Initialize DATA step - creating columns from array */
/* Initialize DATA step - creating columns from array */
DATA sastrain.sales_variables;
set sastrain.simple_salesdata;

/* total_items_sold = 150; */


/* Setting all variables in all arrays to 0 */
array dummy $
bikecash furniturecash applicancecash mailboxcash pianocash

toasternowar toasterwar pianonowar pianowar;
do over dummy;
	dummy = 0;
end;

/* Capturing specific item groups where paymethod = cash */
array items $ Item_1-Item_3;

do over items;
	if items eq "Bike" and Payment_Method eq "Cash" then bikecash=1;
	if items in ("Chair", "Desk", "Table", "Shelf") and Payment_Method eq "Cash" then furniturecash=1;
	if items in ("Toaster", "Heater", "Lamp") and Payment_Method eq "Cash" then applicancecash=1;
	if items eq "Mailbox" and Payment_Method eq "Cash" then mailboxcash=1;
	if items eq "Piano" and Payment_Method eq "Cash" then pianocash=1;
end;

do over items;
	if items eq "Toaster" and Purchase_Warranty eq "No" then toasternowar=1;
	if items eq "Toaster" and Purchase_Warranty in ("Yes - 1 Year", "Yes - 2 Year", "Yes - 3 Year") then toasterwar=1;
	if items eq "Piano" and Purchase_Warranty eq "No" then pianonowar=1;
	if items eq "Piano" and Purchase_Warranty in ("Yes - 1 Year", "Yes - 2 Year", "Yes - 3 Year") then pianowar=1;
end;


label
	bikecash="Bike - Paid Cash"
	furniturecash="Furniture - Paid Cash"
	applicancecash="Applicances - Paid Cash"
	mailboxcash="Mailbox - Paid Cash"
	pianocash="Piano - Paid Cash"

	toasternowar="Purchased Toaster - No Warranty"
	toasterwar="Purchased Toaster - Warranty"
	pianonowar="Purchased Piano - No Warranty"
	pianowar="Purchased Piano - Warranty"
;

RUN;


/* Running PROC CONTENTS and PROC MEANS to quickly review output */

PROC CONTENTS data=sastrain.sales_variables;
RUN;

PROC MEANS data=sastrain.sales_variables n mean min max median range stddev var;
	var Sale_Price_1 Sale_Price_2 Sale_Price_3;
RUN;
