module Registors (
input logic clk,
input _rst,
// синхронный, активный высокий
input logic we,
// write enable
input logic [9-1:0] addr_w, // адрес записи
input logic [9-1:0] addr_r, // адрес чтения
input logic [5-1:0] data_in,
output logic [5-1:0] data_out

);

logic [5-1:0] mem [0:511];
initial begin

$readmemh("virus.txt", mem);
end

always_ff @(posedge clk) begin
if(_rst) begin

end
else if(we) begin

mem[addr_w]<=data_in;

end


end 


always_ff @(posedge clk) begin
data_out <= mem[addr_r];

end


endmodule