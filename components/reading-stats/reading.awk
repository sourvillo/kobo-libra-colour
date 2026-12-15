# Each line describes one local QLabel. No title or user-provided passage is interpreted as formatting.
function cell(x,y,w,h,px,style,alignment,text) {
    printf "%d|%d|%d|%d|%d|%d|%d|%s\n",x,y,w,h,px,style,alignment,text
}
function rule(x,y,w,h,tint) {cell(x,y,w,h,0,tint,0,"")}
function dmy(day) {return substr(day,9,2) "." substr(day,6,2) "." substr(day,1,4)}
function clocktime(sec,mins) {mins=int(sec/60);return sprintf("%d ч %02d мин",int(mins/60),mins%60)}
function books(n) {return n%100>=11&&n%100<=14?"книг":(n%10==1?"книга":(n%10>=2&&n%10<=4?"книги":"книг"))}
function duo(y,label,v1,v2) {
    cell(0,y,420,66,35,0,0,label)
    cell(425,y,350,66,38,1,1,v1)
    cell(778,y,350,66,38,1,1,v2)
}
$1=="date"{hasDate=1;today=$2;yy=$3;mm=substr(today,6,2)+0}
$1=="library"{hasLibrary=1;lib=$2;seconds=$3;present=$4;reading=$5}
$1=="total"{hasTotal=1;all=$2;auth=$3;tt=$4;start=$5;dated=$6}
$1=="yr"{hasYear=1;year=$2;authy=$3;ty=$4}
$1=="quotes"{hasQuotes=1;hl=$2;hy=$3}
$1=="month"{m[$2]=$3;sum+=$3}
END {
    if (!hasDate || !hasLibrary || !hasTotal || !hasYear || !hasQuotes || mm<1 || mm>12 || year>all || year!=sum+0 || hl<hy) exit 4
    print "KOBO1"
    cell(0,10,730,80,54,1,0,"Итоги чтения")
    cell(744,16,384,76,32,2,2,dmy(today))
    rule(0,107,1128,4,7)
    cell(0,155,397,64,32,2,0,"ДОЧИТАНО")
    if (start!="") cell(0,223,408,64,31,2,0,"с " dmy(start))
    rule(440,142,318,7,5);rule(796,142,318,7,6)
    cell(425,158,350,52,35,3,1,yy " год")
    cell(778,158,350,52,35,4,1,"Всё время")
    cell(425,211,350,129,105,3,1,year)
    cell(778,211,350,129,105,4,1,all)
    rule(0,353,1128,2,8)
    duo(362,"Авторов",authy,auth)
    duo(438,"Выделений",hy,hl)
    duo(514,"На дочитанные",clocktime(ty),clocktime(tt))
    rule(0,598,1128,3,7)
    cell(0,618,840,73,42,1,0,"Книги по месяцам")
    cell(844,620,284,69,37,3,2,yy)
    split("янв фев мар апр май июн июл авг сен окт ноя дек",months," ")
    peak=1
    for(i=1;i<=12;i++) if(m[i]+0>peak)peak=m[i]
    for(i=1;i<=12;i++){
        x=(i-1)*94; n=m[i]+0; h=int(n*171/peak)
        if(i<=mm || n>0)cell(x,884-h,94,46,32,n>0?1:2,1,n)
        if(h>0)rule(x+19,931-h,56,h,n==peak?6:5)
        cell(x,940,94,52,30,0,1,months[i])
    }
    rule(0,931,1128,3,7)
    cell(0,1007,1128,62,36,1,0,"В библиотеке   " lib " " books(lib) "    ·    " clocktime(seconds))
    if (all>present) cell(0,1076,1128,51,30,2,0,"Дочитано на Kobo     " present "     +     " (all-present) " из архива")
    else cell(0,1076,1128,51,30,2,0,"Дочитано на Kobo     " present)
    cell(0,1130,1128,51,30,2,0,"Время на книгу учтено целиком в год её завершения.")
    cell(0,1210,1128,101,33,11,1,"Текущая книга и показатели Kobo   →")
    print "END"
}
