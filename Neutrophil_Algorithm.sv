module Neutrophil_Algorithm(input logic _rst,
input  logic clk,
input logic StartSur,
output logic[4:0] YTailDown,
output logic [3:0] XTailDown,
output logic[4:0] YTailUp,
output logic [3:0] XTailUp,  
output logic [5-1:0] data_out,
input logic [9-1:0] ReadRegTestAddr,
input logic TestBact
);

integer count; //Счётчик для специальной задержки
logic we; // флаг разрешения записи в регистор
logic  [9-1:0] addr_r;//Общий адресс чтения в регистре (в моделе мультиплексора в зависимости от режима присваивается AddrBact1 или AddrBact2)
logic [9-1:0] addr_w;//адресс записи в регистре
logic [5-1:0] data_in; //данные для записи в регистор
logic StartFindDown;//Флаг запуска нахождения нижнего хвоста заражения
logic StartFindUp;//Флаг запуска нахождения верхнего хвоста заражения
logic Fu; //Флаг для фиксации запуска  нахождения верхнего хвоста заражения
logic Fd; //Флаг для фиксации запуска нахождения нижнего хвоста заражения
logic [9-1:0] AddrBact1; //Адресс чтения  подающийся для модуля FindTail(нахождения хвостов)
logic  [9-1:0]AddrBact2;//Адресс чтения  подающийся для основного модуля Cursovai
logic UpSurFlag;//Флаг показывающий окончание обводки хвоста верхнего (если 1 то закончилось)
logic DownSurFlag;//Флаг показывающий окончание обводки хвоста нижнего (если 1 то закончилось)
logic[3:0] UpXTailLeft ; //Промежуточная память хранящая кординату XTailUp-1, нужная для алгоритма обводки хвоста.
logic[3:0] UpXTailRight ;//Промежуточная память хранящая кординату XTailUp+1, нужная для алгоритма обводки хвоста.
logic[4:0] UpYTail; //Промежуточная память хранящая кординату YTailUp, нужная для алгоритма обводки хвоста.
logic[3:0] DownXTailLeft ;  //Промежуточная память хранящая кординату XTailDown-1, нужная для алгоритма обводки хвоста.
logic[3:0] DownXTailRight ; //Промежуточная память хранящая кординату XTailDown+1, нужная для алгоритма обводки хвоста.
logic[4:0] DownYTail; //Промежуточная память хранящая кординату YTailDown, нужная для алгоритма обводки хвоста.
logic FlagUpGrab; //Флаг показывающий захват точки заражения верхнего хвоста 
logic FlagDownGrab; //Флаг показывающий захват точки заражения нижнего хвоста
logic FlagLeftUp; //Флаг показывающий окончание обводки верхнего хвоста слева
logic FlagRightUp;//Флаг показывающий окончание обводки верхнего хвоста справа
logic FlagLeftDown;//Флаг показывающий окончание обводки нижнего хвоста слева
logic FlagRightDown;//Флаг показывающий окончание обводки нижнего хвоста справа
logic EndSub; //Флаг показывающий дно заражения, нужен  для алгоритма обводки хвоста.
logic FlagDownRead; //Флаг фиксации чтения дна,  нужен  для алгоритма обводки хвоста.
logic FlagLeftRead;//Флаг фиксации чтения слева,  нужен  для алгоритма обводки хвоста.
logic FlagRightRead;//Флаг фиксации чтения справа,  нужен  для алгоритма обводки хвоста.





//Модуль регистра
Registors Reg(.clk(clk), ._rst(_rst), .we(we), .addr_w(addr_w), .addr_r(addr_r), .data_in(data_in), .data_out(data_out));
//Модуль алгоритма нахождения координат заражения хвостов нижнего и верхнего
FindTail Find( .StartFindUp(StartFindUp),.StartFindDown(StartFindDown), .bacter(data_out), ._rst(_rst), .YTailUp(YTailUp), .XTailUp(XTailUp), .adress(AddrBact1), .StopFindFlagUp(StopFindFlagUp), .StopFindFlagDown(StopFindFlagDown), .YTailDown(YTailDown), .XTailDown(XTailDown), .clk(clk));





always_ff @(negedge clk) begin
if(_rst) begin


count<=0;
we<=0;
addr_w<=0;
data_in<=0;
StartFindDown<=0;
StartFindUp<=1;
Fu<=0 ;
Fd<=0;
AddrBact2<=0;
UpSurFlag<=0;
DownSurFlag<=0;
UpXTailLeft<=0 ;
UpXTailRight<=0 ;
UpYTail<=0;
DownXTailLeft<=0 ;
DownXTailRight<=0 ;
DownYTail<=0;

FlagUpGrab<=0;
FlagDownGrab<=0;

FlagLeftUp<=0;
FlagRightUp<=0;
FlagLeftDown<=0;


FlagRightDown<=0;

FlagDownRead<=0;
FlagLeftRead<=0;
FlagRightRead<=0;

EndSub<=0;







end
else if(StartSur && !StopFindFlagUp && !Fu) begin
StartFindUp<=1; //Запуск нахождения координаты верхнего хвоста
Fu<=1; //фиксация 


end
else if(StartSur && StopFindFlagUp && !StopFindFlagDown && !Fd) begin
//Тут алгоритм с специальной задержкой, "костыль"
if(count==2) begin
StartFindDown<=1;//Запуск нахождения координаты нижнего хвоста
Fd<=1;//фиксация 
end
else begin
count= count+1;
end

end






else if(StopFindFlagUp && StopFindFlagDown) begin

///Захват хвоста верхнего

if(!FlagUpGrab&&!UpSurFlag) begin


if(we)begin
FlagUpGrab=1;
we=0;
UpXTailLeft=XTailUp-1;//Левая часть
UpXTailRight=XTailUp+1;//Правая часть
UpYTail=YTailUp;
end
if(!we) begin
we=1;
addr_w=(YTailUp-1)*16 + XTailUp;
data_in=1;
end

end




//Начало окружения верхнего хвоста
if(FlagUpGrab&&!UpSurFlag)  begin

//окружаем слева
if(data_out!=21&&!we&&!FlagLeftUp) begin

//читаем cначало низ
if(!FlagDownRead) begin
AddrBact2=(UpYTail)*16+UpXTailLeft;
FlagDownRead=1;
end
//Потом читаем лево если X!=0
else if(!FlagLeftRead)begin
if(UpXTailLeft!=0) begin
AddrBact2=(UpYTail)*16+(UpXTailLeft-1);
end
FlagLeftRead=1;

end
//Потом читаем право
else if(!FlagRightRead)begin
AddrBact2=(UpYTail)*16+(UpXTailLeft+1);
FlagRightRead=1;

end
//Если слева, справа и снизу нет ничего отнимаем UpYTail
else if(FlagRightRead && FlagDownRead && FlagLeftRead) begin
FlagDownRead=0;
FlagLeftRead=0;
FlagRightRead=0;
//Проверяем если мы не дошли до конца по Y
if(UpYTail!=31&&!EndSub) begin
UpYTail=UpYTail+1;
end
//Если уперлись в дно заражения
else if(EndSub) begin
UpYTail=YTailUp;//обновляем значение
EndSub=0;
if(UpXTailLeft!=0)begin
UpXTailLeft=UpXTailLeft-1;
end
//Если X==0, то завершаем обводку
else begin

FlagLeftUp =1;
AddrBact2=0;

end


end


//Если мы дошли до конца по Y
else begin

UpYTail=YTailUp;//обновляем значение
EndSub=0;
if(UpXTailLeft!=0)begin
UpXTailLeft=UpXTailLeft-1;
end
//Если X==0, то завершаем обводку
else begin

FlagLeftUp =1;
AddrBact2=0;

end

end

end

end





//Если нашли вирус, записываем рядом с ним наш Нейтрофил
else if(!FlagLeftUp) begin

if(!we)begin
//Если вирус нашёлся на дне
if(FlagDownRead&&!FlagLeftRead&&!FlagRightRead)begin
FlagDownRead=1;
FlagLeftRead=1;
FlagRightRead=1;
EndSub=1;

we=1;
addr_w=(UpYTail-1)*16 + UpXTailLeft;
data_in=1;

AddrBact2=0;



end
else begin
we=1;
addr_w=(UpYTail)*16 + UpXTailLeft;
data_in=1;
AddrBact2=0;

end


end






else begin
we=0;
AddrBact2=0;
end

end





//окружаем слева

 if(data_out!=21&&!we&&FlagLeftUp&&!FlagRightUp) begin

//читаем cначало низ
if(!FlagDownRead) begin
AddrBact2=(UpYTail)*16+UpXTailRight;
FlagDownRead=1;
end
//Потом читаем право если X!=15
else if(!FlagRightRead)begin
if(UpXTailRight!=15) begin
AddrBact2=(UpYTail)*16+(UpXTailRight+1);
end
FlagRightRead=1;
end
//Потом читаем лево
else if(!FlagLeftRead)begin
AddrBact2=(UpYTail)*16+(UpXTailRight-1);
FlagLeftRead=1;

end
//Если влево справа и снизу нет ничего отнимаем UpYTail
else if(FlagRightRead && FlagDownRead && FlagLeftRead) begin
FlagDownRead=0;
FlagLeftRead=0;
FlagRightRead=0;
//Проверяем если мы не дошли до конца по Y
if(UpYTail!=31&&!EndSub) begin
UpYTail=UpYTail+1;
end
//Если уперлись в дно заражения
else if(EndSub) begin
UpYTail=YTailUp;//обновляем значение
EndSub=0;
if(UpXTailRight!=15)begin
UpXTailRight=UpXTailRight+1;
end
//Если X==15, то завершаем обводку
else begin

FlagRightUp =1;
UpSurFlag=1;
AddrBact2=0;
end


end


//Если мы дошли до конца по Y
else begin

UpYTail=YTailUp;//обновляем значение
EndSub=0;
if(UpXTailRight!=15)begin
UpXTailRight=UpXTailRight+1;
end
//Если X==15, то завершаем обводку
else begin

FlagRightUp =1;
UpSurFlag=1;
AddrBact2=0;
end

end

end

end



//Если нашли вирус, записываем рядом с ним наш Нейтрофил
else if(FlagLeftUp&&!FlagRightUp) begin
//Если вирус нашёлся на дне
if(!we)begin
if(FlagDownRead&&!FlagLeftRead&&!FlagRightRead)begin
FlagDownRead=1;
FlagLeftRead=1;
FlagRightRead=1;
EndSub=1;

we=1;
addr_w=(UpYTail-1)*16 + UpXTailRight;
data_in=1;
AddrBact2=0;

end
else begin
we=1;
addr_w=(UpYTail)*16 + UpXTailRight;
data_in=1;
AddrBact2=0;

end


end


else begin
we=0;
AddrBact2=0;
end

end


end


///////////////


///Захват хвоста нижнего

if(!FlagDownGrab&&UpSurFlag&&!DownSurFlag) begin


if(we)begin
FlagDownGrab=1;
we=0;
DownXTailLeft=XTailDown-1;//Левая часть
DownXTailRight=XTailDown+1;//Правая часть
DownYTail=YTailDown;
end
if(!we) begin
we=1;
addr_w=(YTailDown+1)*16 + XTailDown;
data_in=1;
end

end





//Начало окружения нижнего хвоста





if(FlagDownGrab&&!DownSurFlag)  begin

//слева
if(data_out!=21&&!we&&!FlagLeftDown) begin

//читаем cначало верх
if(!FlagDownRead) begin
AddrBact2=(DownYTail)*16+DownXTailLeft;
FlagDownRead=1;
end
//Потом читаем лево если X!=0
else if(!FlagLeftRead)begin
if(DownXTailLeft!=0) begin
AddrBact2=(DownYTail)*16+(DownXTailLeft-1);
end
FlagLeftRead=1;

end
//Потом читаем право
else if(!FlagRightRead)begin
AddrBact2=(DownYTail)*16+(DownXTailLeft+1);
FlagRightRead=1;

end
//Если влево справа и снизу нет ничего отнимаем UpYTail
else if(FlagRightRead && FlagDownRead && FlagLeftRead) begin
FlagDownRead=0;
FlagLeftRead=0;
FlagRightRead=0;
//Проверяем если мы не дошли до конца по Y
if(DownYTail!=0&&!EndSub) begin
DownYTail=DownYTail-1;
end
else if(EndSub) begin
DownYTail=YTailDown;//обновляем значение
EndSub=0;
if(DownXTailLeft!=0)begin
DownXTailLeft=DownXTailLeft-1;
end
else begin

FlagLeftDown =1;
AddrBact2=0;
end


end


else begin

DownYTail=YTailDown;//обновляем значение
EndSub=0;
if(DownXTailLeft!=0)begin
DownXTailLeft=DownXTailLeft-1;
end
else begin

FlagLeftDown =1;
AddrBact2=0;
end


end


end


end






else if(!FlagLeftDown) begin
if(!we)begin
if(FlagDownRead&&!FlagLeftRead&&!FlagRightRead)begin
FlagDownRead=1;
FlagLeftRead=1;
FlagRightRead=1;
EndSub=1;

we=1;
addr_w=(DownYTail+1)*16 + DownXTailLeft;
data_in=1;
AddrBact2=0;



end
else begin
we=1;
addr_w=(DownYTail)*16 + DownXTailLeft;
data_in=1;
AddrBact2=0;

end


end



else begin
we=0;
AddrBact2=0;
end

end





//справа

 if(data_out!=21&&!we&&FlagLeftDown&&!FlagRightDown) begin

//читаем cначало низ
if(!FlagDownRead) begin
AddrBact2=(DownYTail)*16+DownXTailRight;
FlagDownRead=1;
end
//Потом читаем право если X!=15
else if(!FlagRightRead)begin
if(DownXTailRight!=15) begin
AddrBact2=(DownYTail)*16+(DownXTailRight+1);
end
//FlagLeftRead=1;
FlagRightRead=1;

end
//Потом читаем лево
else if(!FlagLeftRead)begin
AddrBact2=(DownYTail)*16+(DownXTailRight-1);
//FlagRightRead=1;
FlagLeftRead=1;

end
//Если влево справа и снизу нет ничего отнимаем UpYTail
else if(FlagRightRead && FlagDownRead && FlagLeftRead) begin
FlagDownRead=0;
FlagLeftRead=0;
FlagRightRead=0;
//Проверяем если мы не дошли до конца по Y
if(DownYTail!=0&&!EndSub) begin
DownYTail=DownYTail-1;
end
else if(EndSub) begin
DownYTail=YTailDown;//обновляем значение
EndSub=0;
if(DownXTailRight!=15)begin
DownXTailRight=DownXTailRight+1;
end
else begin

FlagRightDown =1;
DownSurFlag=1;
AddrBact2=0;
end


end


else begin

DownYTail=YTailDown;//обновляем значение
EndSub=0;
if(DownXTailRight!=15)begin
DownXTailRight=DownXTailRight+1;
end
else begin

FlagRightDown =1;
DownSurFlag=1;
AddrBact2=0;
end


end


end


end






else if(FlagLeftDown&&!FlagRightDown) begin
if(!we)begin
if(FlagDownRead&&!FlagLeftRead&&!FlagRightRead)begin
FlagDownRead=1;
FlagLeftRead=1;
FlagRightRead=1;
EndSub=1;

we=1;
addr_w=(DownYTail+1)*16 + DownXTailRight;
data_in=1;

AddrBact2=0;



end
else begin
we=1;
addr_w=(DownYTail)*16 + DownXTailRight;
data_in=1;
AddrBact2=0;

end

end


else begin
we=0;
AddrBact2=0;
end

end


end


end



end
//Мультиплексор для передачи адресса чтения по разным блокам
always_comb begin
//Для основного блока
if(StopFindFlagUp && StopFindFlagDown && !TestBact) begin
addr_r=AddrBact2;
end
//Для блока тестбенча, чтобы читать значения полученной обводки с нашего регистра
else if(TestBact && StopFindFlagUp && StopFindFlagDown) begin
 addr_r=ReadRegTestAddr;
end
//Для блока FindTail
else  begin
addr_r=AddrBact1;
end

end


endmodule





