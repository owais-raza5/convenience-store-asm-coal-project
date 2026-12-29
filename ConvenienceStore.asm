show MACRO mText
    LEA DX,mText
    CALL printStr
ENDM

showLn MACRO mText
    LEA DX,mText
    CALL printStr
    CALL newLine
ENDM

showNum MACRO mText, mValue
    LEA DX,mText
    CALL printStr
    MOV AX,mValue
    MOV CX,6
    CALL printNum
    CALL newLine
ENDM

.MODEL SMALL
.STACK 100H

.DATA
maxItems  EQU 10
nameLen   EQU 11
storeSize EQU 170
recSize   EQU 50

itemCount  DW 5
transCount DW 0
revenue     DW 0
discounts   DW 0
unitsSold  DW 0
names       DB 110 DUP('$')
prices      DW 10 DUP(0)
stock       DB 10 DUP(0)
sold        DW 10 DUP(0)

defaultStore DW 5,0,0,0,0
              DB 'Bread$$$$$$','Milk$$$$$$$','Eggs$$$$$$$','Rice$$$$$$$','Soap$$$$$$$'
              DB 55 DUP('$')
              DW 100,150,250,200,120,0,0,0,0,0
              DB 20,15,12,18,25,0,0,0,0,0
              DW 10 DUP(0)

custName  DB 21 DUP('$')
custPhone DB 13 DUP('$')
subtotal   DW 0
discount   DW 0
total      DW 0
cart       DB 10 DUP(0)

storeFile DB 'STORE.DAT',0
salesFile DB 'SALES.DAT',0

nl    DB 13,10,'$'
gap   DB '  $'
backMsg DB 8,' ',8,'$'

welcome DB '=======================================',13,10
        DB '  CONVENIENCE STORE MANAGEMENT SYSTEM',13,10
        DB '=======================================',13,10,'$'
menu    DB 13,10,'1. Cashier and Billing',13,10
        DB '2. Inventory Management',13,10
        DB '3. Add New Product',13,10
        DB '4. Sales Report',13,10
        DB '5. Transaction History',13,10
        DB '6. Exit',13,10
        DB 'Choice: $'
invalid DB 'Invalid choice.',13,10,'$'

productsMsg DB 13,10,'----- PRODUCT LIST -----',13,10
             DB 'ID  Name        Price Rs  Stock',13,10
             DB '--  ----------  --------  -----',13,10,'$'
lowMsg DB '  LOW STOCK!$'

cashierMsg DB 13,10,'----- CASHIER -----',13,10,'$'
nameMsg    DB 'Customer name : $'
phoneMsg   DB 'Customer phone: $'
selectMsg  DB 'Product ID (0 to finish): $'
qtyMsg     DB 'Quantity (1-99)         : $'
badId      DB 'Invalid product ID.',13,10,'$'
badQty     DB 'Invalid quantity (1-99).',13,10,'$'
noStock    DB 'Not enough stock.',13,10,'$'
tooBig     DB 'Order total too large.',13,10,'$'
emptyCart  DB 'No items selected.',13,10,'$'

receipt     DB 13,10,'----- RECEIPT -----',13,10,'$'
custLabel  DB 'Customer     : $'
phoneLabel DB 'Phone        : $'
subMsg     DB 'Subtotal Rs  : $'
discMsg    DB 'Discount Rs  : $'
totalMsg   DB 'TOTAL Rs     : $'
payMsg     DB 'Cash received Rs (0 to cancel): $'
payBad     DB 'Insufficient cash. Try again.',13,10,'$'
changeMsg  DB 'Change Rs    : $'
paidMsg    DB 'Payment successful; sale recorded.',13,10,'$'
cancelMsg  DB 'Sale cancelled.',13,10,'$'

invMsg         DB 13,10,'----- INVENTORY -----',13,10,'$'
restockMsg     DB 'Product ID (0 to return): $'
restockQtyMsg DB 'Quantity to add (1-99)  : $'
restockOk      DB 'Stock updated.',13,10,'$'
restockLimit   DB 'Stock cannot exceed 99.',13,10,'$'

addMsg        DB 13,10,'----- ADD NEW PRODUCT -----',13,10,'$'
itemNameMsg  DB 'Product name (max 10) : $'
itemPriceMsg DB 'Price Rs (1-999)      : $'
itemStockMsg DB 'Starting stock (1-99) : $'
itemOk        DB 'Product added and saved.',13,10,'$'
itemLimit     DB 'Maximum 10 products reached.',13,10,'$'
emptyName     DB 'Name cannot be empty.',13,10,'$'
badPrice      DB 'Invalid price (1-999).',13,10,'$'
badStock      DB 'Invalid stock (1-99).',13,10,'$'

reportMsg   DB 13,10,'----- SALES REPORT -----',13,10,'$'
transMsg    DB 'Transactions : $'
revMsg      DB 'Revenue Rs   : $'
discountMsg DB 'Discounts Rs : $'
unitsMsg    DB 'Units sold   : $'
byProdMsg   DB 13,10,'Units sold per product',13,10
             DB 'Product     Units',13,10
             DB '----------  -----',13,10,'$'

historyMsg   DB 13,10,'----- TRANSACTION HISTORY -----',13,10
              DB ' No  Customer              Phone         Total Rs',13,10
              DB '---  --------------------  ------------  --------',13,10,'$'
historyEmpty DB 'No saved transactions.',13,10,'$'
histEnd      DB 'End of history.',13,10,'$'

fileError DB 'File operation failed.',13,10,'$'
exitMsg   DB 13,10,'Data saved. Goodbye.',13,10,'$'

.CODE
main PROC
    MOV AX,@DATA
    MOV DS,AX
    MOV ES,AX
    CLD
    CALL loadStore
    show welcome
mainMenu:
    show menu
    CALL readNum
    CMP AX,1
    JE doCashier
    CMP AX,2
    JE doInventory
    CMP AX,3
    JE doAdd
    CMP AX,4
    JE doReport
    CMP AX,5
    JE doHistory
    CMP AX,6
    JE doExit
    show invalid
    JMP mainMenu
doCashier:   CALL cashier
    JMP mainMenu
doInventory: CALL inventory
    JMP mainMenu
doAdd:       CALL addProduct
    JMP mainMenu
doReport:    CALL salesReport
    JMP mainMenu
doHistory:   CALL transactionHistory
    JMP mainMenu
doExit:
    CALL saveStore
    show exitMsg
    MOV AX,4C00H
    INT 21H
main ENDP

printStr PROC
    PUSH AX
    MOV AH,09H
    INT 21H
    POP AX
    RET
printStr ENDP

newLine PROC
    PUSH DX
    show nl
    POP DX
    RET
newLine ENDP

printNum PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV BX,10
    XOR SI,SI
pnDiv:
    XOR DX,DX
    DIV BX
    PUSH DX
    INC SI
    OR AX,AX
    JNZ pnDiv
    SUB CX,SI
    JBE pnDigits
pnPad:
    MOV DL,' '
    MOV AH,02H
    INT 21H
    LOOP pnPad
pnDigits:
    MOV CX,SI
pnOut:
    POP DX
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    LOOP pnOut
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
printNum ENDP

printField PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI,DX
pfChar:
    MOV DL,[SI]
    CMP DL,'$'
    JE pfPad
    MOV AH,02H
    INT 21H
    INC SI
    LOOP pfChar
    JMP pfEnd
pfPad:
    MOV DL,' '
    MOV AH,02H
    INT 21H
    LOOP pfPad
pfEnd:
    POP SI
    POP DX
    POP CX
    POP AX
    RET
printField ENDP

readNum PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    XOR BX,BX
    XOR CX,CX
rnKey:
    MOV AH,08H
    INT 21H
    CMP AL,13
    JE rnDone
    CMP AL,8
    JE rnBack
    SUB AL,'0'
    CMP AL,9
    JA rnKey
    XOR AH,AH
    MOV DI,AX
    MOV AX,BX
    MOV DX,10
    MUL DX
    JC rnKey
    ADD AX,DI
    JC rnKey
    MOV BX,AX
    INC CX
    MOV DX,DI
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    JMP rnKey
rnBack:
    OR CX,CX
    JZ rnKey
    MOV AX,BX
    XOR DX,DX
    MOV DI,10
    DIV DI
    MOV BX,AX
    DEC CX
    show backMsg
    JMP rnKey
rnDone:
    CALL newLine
    MOV AX,BX
    POP DI
    POP DX
    POP CX
    POP BX
    RET
readNum ENDP

readRange PROC
rrAsk:
    CALL printStr
    CALL readNum
    CMP AX,1
    JB rrBad
    CMP AX,CX
    JBE rrOk
rrBad:
    PUSH DX
    MOV DX,BX
    CALL printStr
    POP DX
    JMP rrAsk
rrOk:
    RET
readRange ENDP

getLine PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    MOV BX,DI
    MOV DX,CX
    MOV AL,'$'
    REP STOSB
    MOV DI,BX
    MOV CX,DX
    DEC CX
glKey:
    MOV AH,08H
    INT 21H
    CMP AL,13
    JE glDone
    CMP AL,8
    JE glBack
    CMP AL,' '
    JB glKey
    CMP AL,'$'
    JE glKey
    MOV DX,DI
    SUB DX,BX
    CMP DX,CX
    JAE glKey
    STOSB
    MOV DL,AL
    MOV AH,02H
    INT 21H
    JMP glKey
glBack:
    CMP DI,BX
    JE glKey
    DEC DI
    MOV BYTE PTR [DI],'$'
    show backMsg
    JMP glKey
glDone:
    CALL newLine
    POP DI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
getLine ENDP

printName PROC
    PUSH AX
    PUSH DX
    MOV AX,SI
    MOV DL,nameLen
    MUL DL
    LEA DX,names
    ADD DX,AX
    CALL printField
    POP DX
    POP AX
    RET
printName ENDP

printProducts PROC
    show productsMsg
    XOR SI,SI
    XOR BX,BX
pplLoop:
    MOV AX,SI
    INC AX
    MOV CX,2
    CALL printNum
    show gap
    MOV CX,12
    CALL printName
    MOV AX,prices[BX]
    MOV CX,8
    CALL printNum
    MOV AL,stock[SI]
    XOR AH,AH
    MOV CX,7
    CALL printNum
    CMP AL,3
    JA pplOk
    show lowMsg
pplOk:
    CALL newLine
    INC SI
    ADD BX,2
    CMP SI,itemCount
    JB pplLoop
    RET
printProducts ENDP

pickProduct PROC
ppAsk:
    CALL printStr
    CALL readNum
    CMP AX,1
    JB ppDone
    CMP AX,itemCount
    JBE ppOk
    PUSH DX
    show badId
    POP DX
    JMP ppAsk
ppOk:
    MOV SI,AX
    DEC SI
    CLC
ppDone:
    RET
pickProduct ENDP

loadStore PROC
    MOV AX,3D00H
    LEA DX,storeFile
    INT 21H
    JC lsNew
    MOV BX,AX
    MOV AH,3FH
    MOV CX,storeSize
    LEA DX,itemCount
    INT 21H
    MOV SI,AX
    MOV AH,3EH
    INT 21H
    CMP SI,storeSize
    JNE lsNew
    CMP itemCount,1
    JB lsNew
    CMP itemCount,maxItems
    JBE lsOk
lsNew:
    LEA SI,defaultStore
    LEA DI,itemCount
    MOV CX,storeSize
    REP MOVSB
    CALL saveStore
lsOk:
    RET
loadStore ENDP

saveStore PROC
    MOV AH,3CH
    XOR CX,CX
    LEA DX,storeFile
    INT 21H
    JC ssFail
    MOV BX,AX
    MOV CX,storeSize
    LEA DX,itemCount
    CALL writeClose
    RET
ssFail:
    show fileError
    RET
saveStore ENDP

saveSale PROC
    MOV AX,3D01H
    LEA DX,salesFile
    INT 21H
    JNC svOpen
    MOV AH,3CH
    XOR CX,CX
    LEA DX,salesFile
    INT 21H
    JC svFail
svOpen:
    MOV BX,AX
    MOV AX,4202H
    XOR CX,CX
    XOR DX,DX
    INT 21H
    JC svClose
    MOV CX,recSize
    LEA DX,custName
    CALL writeClose
    RET
svClose:
    MOV AH,3EH
    INT 21H
svFail:
    show fileError
    RET
saveSale ENDP

writeClose PROC
    PUSH CX
    MOV AH,40H
    INT 21H
    POP CX
    JC wcFail
    CMP AX,CX
    JE wcClose
wcFail:
    show fileError
wcClose:
    MOV AH,3EH
    INT 21H
    RET
writeClose ENDP

cashier PROC
    LEA DI,cart
    MOV CX,10
    XOR AL,AL
    REP STOSB
    MOV subtotal,0
    MOV discount,0
    show cashierMsg
    show nameMsg
    LEA DI,custName
    MOV CX,21
    CALL getLine
    show phoneMsg
    LEA DI,custPhone
    MOV CX,13
    CALL getLine
    CALL printProducts
    CALL fillCart
    CMP subtotal,0
    JE ccEmpty
    CALL showReceipt
    CALL takePayment
    JC ccCancel
    CALL finishSale
    RET
ccCancel:
    show cancelMsg
    RET
ccEmpty:
    show emptyCart
    RET
cashier ENDP

fillCart PROC
fcNext:
    LEA DX,selectMsg
    CALL pickProduct
    JC fcDone
    LEA DX,qtyMsg
    LEA BX,badQty
    MOV CX,99
    CALL readRange
    MOV BX,AX
    MOV AL,cart[SI]
    ADD AL,BL
    CMP AL,stock[SI]
    JA fcNoStock
    MOV DI,SI
    SHL DI,1
    MOV AX,prices[DI]
    MUL BX
    OR DX,DX
    JNZ fcTooBig
    ADD AX,subtotal
    JC fcTooBig
    MOV subtotal,AX
    ADD cart[SI],BL
    JMP fcNext
fcNoStock:
    show noStock
    JMP fcNext
fcTooBig:
    show tooBig
    JMP fcNext
fcDone:
    RET
fillCart ENDP

showReceipt PROC
    MOV AX,subtotal
    CMP AX,1000
    JB srTotal
    XOR DX,DX
    MOV BX,20
    DIV BX
    MOV discount,AX
srTotal:
    MOV AX,subtotal
    SUB AX,discount
    MOV total,AX
    show receipt
    show custLabel
    showLn custName
    show phoneLabel
    showLn custPhone
    showNum subMsg,subtotal
    showNum discMsg,discount
    showNum totalMsg,total
    RET
showReceipt ENDP

takePayment PROC
tpAsk:
    show payMsg
    CALL readNum
    CMP AX,1
    JB tpDone
    CMP AX,total
    JAE tpOk
    show payBad
    JMP tpAsk
tpOk:
    SUB AX,total
    showNum changeMsg,AX
    CLC
tpDone:
    RET
takePayment ENDP

finishSale PROC
    XOR SI,SI
    XOR DI,DI
fsLoop:
    MOV AL,cart[SI]
    XOR AH,AH
    SUB stock[SI],AL
    ADD sold[DI],AX
    ADD unitsSold,AX
    INC SI
    ADD DI,2
    CMP SI,itemCount
    JB fsLoop
    MOV AX,total
    ADD revenue,AX
    MOV AX,discount
    ADD discounts,AX
    INC transCount
    CALL saveSale
    CALL saveStore
    show paidMsg
    RET
finishSale ENDP

inventory PROC
    show invMsg
    CALL printProducts
imLoop:
    LEA DX,restockMsg
    CALL pickProduct
    JC imExit
    LEA DX,restockQtyMsg
    LEA BX,badQty
    MOV CX,99
    CALL readRange
    ADD AL,stock[SI]
    CMP AL,99
    JA imLimit
    MOV stock[SI],AL
    CALL saveStore
    show restockOk
    CALL printProducts
    JMP imLoop
imLimit:
    show restockLimit
    JMP imLoop
imExit:
    RET
inventory ENDP

addProduct PROC
    show addMsg
    CMP itemCount,maxItems
    JAE apLimit
    MOV AX,itemCount
    MOV BL,nameLen
    MUL BL
    LEA DI,names
    ADD DI,AX
    show itemNameMsg
    MOV CX,nameLen
    CALL getLine
    CMP BYTE PTR [DI],'$'
    JE apEmpty
    LEA DX,itemPriceMsg
    LEA BX,badPrice
    MOV CX,999
    CALL readRange
    MOV SI,itemCount
    MOV BX,SI
    SHL BX,1
    MOV prices[BX],AX
    MOV sold[BX],0
    LEA DX,itemStockMsg
    LEA BX,badStock
    MOV CX,99
    CALL readRange
    MOV stock[SI],AL
    INC itemCount
    CALL saveStore
    show itemOk
    RET
apLimit:
    show itemLimit
    RET
apEmpty:
    show emptyName
    RET
addProduct ENDP

salesReport PROC
    show reportMsg
    showNum transMsg,transCount
    showNum revMsg,revenue
    showNum discountMsg,discounts
    showNum unitsMsg,unitsSold
    show byProdMsg
    XOR SI,SI
    XOR DI,DI
rpLoop:
    MOV CX,12
    CALL printName
    MOV AX,sold[DI]
    MOV CX,5
    CALL printNum
    CALL newLine
    INC SI
    ADD DI,2
    CMP SI,itemCount
    JB rpLoop
    RET
salesReport ENDP

transactionHistory PROC
    show historyMsg
    XOR SI,SI
    MOV AX,3D00H
    LEA DX,salesFile
    INT 21H
    JC thEmpty
    MOV BX,AX
thNext:
    MOV AH,3FH
    MOV CX,recSize
    LEA DX,custName
    INT 21H
    CMP AX,recSize
    JNE thClose
    INC SI
    MOV AX,SI
    MOV CX,3
    CALL printNum
    show gap
    LEA DX,custName
    MOV CX,22
    CALL printField
    LEA DX,custPhone
    MOV CX,14
    CALL printField
    MOV AX,total
    MOV CX,8
    CALL printNum
    CALL newLine
    JMP thNext
thClose:
    MOV AH,3EH
    INT 21H
    OR SI,SI
    JNZ thEnd
thEmpty:
    show historyEmpty
thEnd:
    show histEnd
    RET
transactionHistory ENDP

END main
