module tb_Neutrophil_Algorithm;

logic _rstT;
logic clkT;
logic StartSurT;
logic[4:0] YTailDownT;
logic [3:0] XTailDownT;
logic[4:0] YTailUpT;
logic [3:0] XTailUpT;
logic [5-1:0] data_outT;
logic [9-1:0] ReadRegTestAddrT;
logic TestBactT;



Neutrophil_Algorithm Neutrophil( ._rst(_rstT), .clk(clkT), .StartSur(StartSurT), .YTailDown(YTailDownT), . XTailDown( XTailDownT), .YTailUp(YTailUpT), .XTailUp(XTailUpT),.data_out(data_outT),.ReadRegTestAddr(ReadRegTestAddrT),.TestBact(TestBactT));
initial clkT =0;
always #10 clkT = ~clkT;


initial begin
integer fd = $fopen("virus2.txt", "w");
_rstT=1;
TestBactT=0;
#20 _rstT =0;
StartSurT=1;



#60000
TestBactT=1;
for (int i = 0; i < 32; i++) begin
for (int j = 0; j < 16; j++) begin
 #10 ReadRegTestAddrT =i*16+j;
#10 $fwrite(fd, "%h ", data_outT);
end
#10 $fwrite(fd, "\n");
end



end
initial begin

#71000 $stop;
end


initial begin
$display("Start Test");

$monitor($time, " YTailDown = %d  XTailDown = %d YTailUp = %d XTailUp = %d",YTailDownT,XTailDownT, YTailUpT, XTailUpT);

end
endmodule
