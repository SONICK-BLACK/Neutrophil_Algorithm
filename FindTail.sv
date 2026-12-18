module FindTail( input logic StartFindUp,
input logic StartFindDown,
input  logic [4:0] bacter, 
input  logic _rst,
output logic [4:0] YTailUp,
output logic [3:0] XTailUp,
output logic [8:0] adress,
output logic StopFindFlagUp,
output logic StopFindFlagDown,
output logic [4:0] YTailDown,
output logic [3:0] XTailDown,   
input clk
);

logic Flag;
always_ff @(posedge clk) begin

if(_rst) begin

YTailUp<=0;//Координата верхнего хвоста заражения по Y
XTailUp<=0; //Координата верхнего хвоста заражения по X
adress<=0; //адресс для чтения данных с регистров
StopFindFlagUp<=0; //Флаг для завершения нахождения верхнего хвоста 
StopFindFlagDown<=0; //Флаг для завершения нахождения нижнего хвоста 
YTailDown<=31;//Координата нижнего хвоста заражения по Y
XTailDown<=15;//Координата нижнего хвоста заражения по X
Flag <=1;//Специальный флаг для фиксации чтения
end
//Нахождение верхнего хвоста
else if(StartFindUp&&!StopFindFlagUp) begin


//реализация двойного for
// for(int y=0; y<31; y++){
// for(int x=0; x<15; x++){
//}
//} 

if(XTailUp==15&&Flag) begin

YTailUp=YTailUp+1;
XTailUp=0;
end
else  begin
if(bacter!=21&&Flag) begin
XTailUp=1+XTailUp;
end
else if(bacter==21&&Flag) begin
StopFindFlagUp =1;



end
end
//После каждой инцилизации читаем значения

adress = YTailUp*16 +XTailUp;
Flag=!Flag;
end




//Нахождение верхнего хвоста Алгоритм индентичный 
else if(StartFindDown&&!StopFindFlagDown) begin


if(XTailDown==0&&Flag) begin

YTailDown=YTailDown-1;
XTailDown=15;
end
else  begin
if(bacter!=21&&Flag) begin
XTailDown=XTailDown-1;
end
else if(bacter==21&&Flag) begin
StopFindFlagDown =1;


end
end



adress = YTailDown*16 +XTailDown;
Flag=!Flag;
end





else begin
adress=0;
Flag=1;
end
end
endmodule